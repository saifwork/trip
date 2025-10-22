// FILE: lib/screens/trip_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trip/l10n/app_localizations.dart';

import '../providers/trip_provider.dart';
import '../providers/language_provider.dart';
import '../l10n/l10n.dart';
import '../widgets/trip_card.dart';
import 'trip_form_screen.dart';
import 'trip_detail_screen.dart';

class TripListScreen extends StatefulWidget {
  const TripListScreen({Key? key}) : super(key: key);

  @override
  State<TripListScreen> createState() => _TripListScreenState();
}

class _TripListScreenState extends State<TripListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch trips on first load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TripProvider>().fetchTrips();
    });
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<LanguageProvider>();
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.appTitle),
        actions: [
          // Language selector dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: DropdownButton<Locale>(
              value: langProvider.locale,
              icon: const Icon(Icons.language, color: Colors.white),
              underline: const SizedBox(),
              dropdownColor: Colors.green[50],
              items: L10n.all.map((locale) {
                final isArabic = locale.languageCode == 'ar';
                final country = locale.countryCode ?? '';
                return DropdownMenuItem(
                  value: locale,
                  child: Text('${isArabic ? "العربية" : "English"} ($country)'),
                );
              }).toList(),
              onChanged: (locale) {
                if (locale != null) {
                  langProvider.changeLocale(locale);
                }
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<TripProvider>().fetchTrips(),
          ),
        ],
      ),
      body: Consumer<TripProvider>(
        builder: (context, provider, _) {
          // Loading state
          if (provider.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error state
          if (provider.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      localizations.somethingWentWrong,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(provider.error ?? '', textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => provider.fetchTrips(),
                      child: Text(localizations.retry),
                    ),
                  ],
                ),
              ),
            );
          }

          final trips = provider.trips;

          // Empty state
          if (trips.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.airplanemode_active,
                    size: 72,
                    color: Colors.indigoAccent,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    localizations.noTripsYet,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(localizations.createFirstTrip),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, TripFormScreen.routeName),
                    child: Text(localizations.addTrip),
                  ),
                ],
              ),
            );
          }

          // Responsive layout: grid for wide screens
          final isWide = MediaQuery.of(context).size.width > 700;
          if (isWide) {
            return Padding(
              padding: const EdgeInsets.all(12.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 3,
                ),
                itemCount: trips.length,
                itemBuilder: (context, i) => TripCard(
                  trip: trips[i],
                  onTap: () => Navigator.pushNamed(
                    context,
                    TripDetailScreen.routeName,
                    arguments: trips[i].id,
                  ),
                ),
              ),
            );
          }

          // Default: list view
          return RefreshIndicator(
            onRefresh: () async => context.read<TripProvider>().fetchTrips(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: trips.length,
              itemBuilder: (context, i) => TripCard(
                trip: trips[i],
                onTap: () => Navigator.pushNamed(
                  context,
                  TripDetailScreen.routeName,
                  arguments: trips[i].id,
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(localizations.addTrip),
        onPressed: () => Navigator.pushNamed(context, TripFormScreen.routeName),
      ),
    );
  }
}
