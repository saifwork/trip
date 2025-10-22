import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../services/trip_api_service.dart';

class TripProvider extends ChangeNotifier {
  final TripApiService _service = TripApiService();

  List<Trip> _trips = [];
  bool _loading = false;
  String? _error;

  List<Trip> get trips => List.unmodifiable(_trips);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchTrips() async {
    _setLoading(true);
    try {
      print("inside try");
      final data = await _service.fetchTrips();

      print("data ${data.toString()}");
      _trips = data.isNotEmpty ? data : []; // ensure list is never null
      _error = null;
    } catch (e) {
      _trips = [];
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<Trip?> getTripById(String id) async {
    try {
      final t = await _service.fetchTrip(id);
      // Optionally update local store
      final idx = _trips.indexWhere((x) => x.id == id);
      if (idx >= 0) {
        _trips[idx] = t;
      } else {
        _trips.add(t);
      }
      notifyListeners();
      return t;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> addTrip(Trip trip) async {
    _setLoading(true);
    try {
      final created = await _service.createTrip(trip);
      _trips.add(created);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateTrip(Trip trip) async {
    if (trip.id == null) return false;
    _setLoading(true);
    try {
      final updated = await _service.updateTrip(trip);
      final idx = _trips.indexWhere((t) => t.id == updated.id);
      if (idx >= 0) {
        _trips[idx] = updated;
      } else {
        _trips.add(updated);
      }
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteTrip(String id) async {
    _setLoading(true);
    try {
      await _service.deleteTrip(id);
      _trips.removeWhere((t) => t.id == id);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}
