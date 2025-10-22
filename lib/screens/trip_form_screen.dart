// FILE: lib/screens/trip_form_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:trip/l10n/app_localizations.dart';

import '../models/trip.dart';
import '../providers/trip_provider.dart';

class TripFormScreen extends StatefulWidget {
  static const String routeName = '/trip-form';
  final Trip? existingTrip;
  const TripFormScreen({super.key, this.existingTrip});

  @override
  _TripFormScreenState createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _destinationCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _descriptionCtrl;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTrip;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _destinationCtrl = TextEditingController(text: t?.destination ?? '');
    _priceCtrl = TextEditingController(text: t?.price.toString() ?? '');
    _descriptionCtrl = TextEditingController(text: t?.description ?? '');
    _startDate = t?.startDate ?? DateTime.now().add(const Duration(days: 7));
    _endDate = t?.endDate ?? DateTime.now().add(const Duration(days: 9));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _destinationCtrl.dispose();
    _priceCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final initial =
        isStart ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now().add(const Duration(days: 2)));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => isStart ? _startDate = picked : _endDate = picked);
  }

  Future<void> _save() async {
    final localizations = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(localizations.selectStartEndDate)));
      return;
    }
    setState(() => _saving = true);

    final trip = Trip(
      id: widget.existingTrip?.id,
      title: _titleCtrl.text.trim(),
      destination: _destinationCtrl.text.trim(),
      startDate: _startDate!,
      endDate: _endDate!,
      price: double.tryParse(_priceCtrl.text) ?? 0,
      description: _descriptionCtrl.text.trim(),
    );

    final provider = context.read<TripProvider>();
    bool ok;
    if (widget.existingTrip == null) {
      ok = await provider.addTrip(trip);
      if (ok) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(localizations.tripCreated)));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${localizations.createFailed}: ${provider.error}')));
      }
    } else {
      ok = await provider.updateTrip(trip);
      if (ok) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(localizations.tripUpdated)));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${localizations.updateFailed}: ${provider.error}')));
      }
    }

    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingTrip != null;
    final dateFmt = DateFormat.yMMMd();
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? localizations.editTrip : localizations.addTrip)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                  labelText: localizations.title, border: const OutlineInputBorder()),
              validator: (v) => v == null || v.trim().isEmpty ? localizations.enterTitle : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _destinationCtrl,
              decoration: InputDecoration(
                  labelText: localizations.destination, border: const OutlineInputBorder()),
              validator: (v) => v == null || v.trim().isEmpty ? localizations.enterDestination : null,
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(context, true),
                  child: InputDecorator(
                    decoration: InputDecoration(
                        labelText: localizations.startDate, border: const OutlineInputBorder()),
                    child: Text(_startDate == null ? localizations.select : dateFmt.format(_startDate!)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(context, false),
                  child: InputDecorator(
                    decoration: InputDecoration(
                        labelText: localizations.endDate, border: const OutlineInputBorder()),
                    child: Text(_endDate == null ? localizations.select : dateFmt.format(_endDate!)),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                  labelText: localizations.price, border: const OutlineInputBorder()),
              validator: (v) => (v == null || double.tryParse(v) == null) ? localizations.enterValidPrice : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                  labelText: localizations.description, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEdit ? localizations.updateTrip : localizations.createTrip),
            )
          ]),
        ),
      ),
    );
  }
}