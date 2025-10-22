import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/trip.dart';

class TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback? onTap;
  const TripCard({super.key, required this.trip, this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat.yMMMd();
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(trip.title, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text(trip.destination, style: Theme.of(context).textTheme.bodyMedium),
                SizedBox(height: 8),
                Row(children: [Icon(Icons.calendar_today, size: 14), SizedBox(width: 6), Text('${dateFmt.format(trip.startDate)} — ${dateFmt.format(trip.endDate)}')]),
              ]),
            ),
            SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('₹${trip.price.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 8),
              Icon(Icons.chevron_right)
            ])
          ]),
        ),
      ),
    );
  }
}