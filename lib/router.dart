import 'package:flutter/material.dart';
import 'screens/trip_list_screen.dart';
import 'screens/trip_detail_screen.dart';
import 'screens/trip_form_screen.dart';

class AppRouter {
  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const TripListScreen());
      case TripDetailScreen.routeName:
        final id = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => TripDetailScreen(tripId: id));
      case TripFormScreen.routeName:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => TripFormScreen(existingTrip: args?['trip']),
        );
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Page not found'))),
        );
    }
  }
}
