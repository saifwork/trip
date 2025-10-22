import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/trip.dart';

final tokens = [
  "c2cfcfd1b6604683ac78921e1b302e29",
  "3617750ab25c401dbd53aec277458ebd",
  "f97c9b4437a0417db4799e835af6c08d",
  "29ae31afcf7444d99d0c04c1cc86050f",
  "cfe013350e7c45aa9493865291e89a72",
  "59d3f1c32aba402b84b88a5c68d9faad",
];

class TripApiService {
  final http.Client _client;
  int _currentTokenIndex = 0;

  TripApiService({http.Client? client}) : _client = client ?? http.Client();

  String get _baseUrl =>
      'https://crudcrud.com/api/${tokens[_currentTokenIndex]}/trips';

  Future<http.Response> _get(String url) async {
    final resp = await _client.get(Uri.parse(url));
    return _handleRateLimit(resp, () => _client.get(Uri.parse(url)));
  }

  Future<http.Response> _post(String url, {required Map body}) async {
    final resp = await _client.post(
      Uri.parse(url),
      body: json.encode(body),
      headers: {'Content-Type': 'application/json'},
    );
    return _handleRateLimit(
      resp,
      () => _client.post(
        Uri.parse(url),
        body: json.encode(body),
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  Future<http.Response> _put(String url, {required Map body}) async {
    final resp = await _client.put(
      Uri.parse(url),
      body: json.encode(body),
      headers: {'Content-Type': 'application/json'},
    );
    return _handleRateLimit(
      resp,
      () => _client.put(
        Uri.parse(url),
        body: json.encode(body),
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  Future<http.Response> _delete(String url) async {
    final resp = await _client.delete(Uri.parse(url));
    return _handleRateLimit(resp, () => _client.delete(Uri.parse(url)));
  }

  // Handle 100-request limit by switching token
  Future<http.Response> _handleRateLimit(
    http.Response resp,
    Future<http.Response> Function() retry,
  ) async {
    if (resp.statusCode == 400 &&
        resp.body.contains(
          'Endpoint has exceeded allowed number of requests',
        )) {
      // Move to next token if available
      if (_currentTokenIndex < tokens.length - 1) {
        _currentTokenIndex++;
        print('Switching to next API key: ${tokens[_currentTokenIndex]}');
        return retry();
      } else {
        throw Exception('All API keys have exceeded the request limit.');
      }
    }
    return resp;
  }

  Future<List<Trip>> fetchTrips() async {
    final resp = await _get(_baseUrl);
    if (resp.statusCode == 200) {
      final List data = json.decode(resp.body) as List;
      return data.map((e) => Trip.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to fetch trips: ${resp.statusCode} ${resp.body}');
    }
  }

  Future<Trip> fetchTrip(String id) async {
    final resp = await _get('$_baseUrl/$id');
    if (resp.statusCode == 200) {
      return Trip.fromJson(json.decode(resp.body) as Map<String, dynamic>);
    } else {
      throw Exception('Failed to fetch trip: ${resp.statusCode} ${resp.body}');
    }
  }

  Future<Trip> createTrip(Trip trip) async {
    final resp = await _post(_baseUrl, body: trip.toJson());
    if (resp.statusCode == 201 || resp.statusCode == 200) {
      return Trip.fromJson(json.decode(resp.body) as Map<String, dynamic>);
    } else {
      throw Exception('Failed to create trip: ${resp.statusCode} ${resp.body}');
    }
  }

  Future<Trip> updateTrip(Trip trip) async {
    if (trip.id == null) throw Exception('Trip id required for update');
    final resp = await _put('$_baseUrl/${trip.id}', body: trip.toJson());
    if (resp.statusCode == 200) {
      return fetchTrip(trip.id!);
    } else {
      throw Exception('Failed to update trip: ${resp.statusCode} ${resp.body}');
    }
  }

  Future<void> deleteTrip(String id) async {
    final resp = await _delete('$_baseUrl/$id');
    if (resp.statusCode == 200 || resp.statusCode == 204) return;
    throw Exception('Failed to delete trip: ${resp.statusCode} ${resp.body}');
  }
}
