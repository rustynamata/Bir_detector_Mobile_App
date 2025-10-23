import 'dart:convert';
import 'package:http/http.dart' as http;

class Esp32ApiService {
  Esp32ApiService({String? baseUrl})
    : baseUrl = baseUrl ?? 'http://birdector.local/';

  final String baseUrl;

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    return Uri.parse(
      '$baseUrl$path',
    ).replace(queryParameters: query?.map((k, v) => MapEntry(k, v.toString())));
  }

  Future<Map<String, dynamic>> getStatus() async {
    final res = await http.get(_uri('/api/status'));
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> scanWifi() async {
    final res = await http.get(_uri('/api/wifi/scan'));
    _ensureOk(res);
    final decoded = jsonDecode(res.body);
    if (decoded is List) {
      return decoded.cast<Map<String, dynamic>>();
    }
    if (decoded is Map && decoded['networks'] is List) {
      return (decoded['networks'] as List).cast<Map<String, dynamic>>();
    }
    return <Map<String, dynamic>>[];
  }

  Future<Map<String, dynamic>> wifiConnect({
    required String ssid,
    String? password,
  }) async {
    final res = await http.post(
      _uri('/api/wifi/connect', {
        'ssid': ssid,
        if (password != null && password.isNotEmpty) 'password': password,
      }),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> wifiSaved() async {
    final res = await http.get(_uri('/api/wifi/saved'));
    _ensureOk(res);
    final decoded = jsonDecode(res.body);
    if (decoded is List) return decoded.cast<Map<String, dynamic>>();
    if (decoded is Map && decoded['saved'] is List) {
      return (decoded['saved'] as List).cast<Map<String, dynamic>>();
    }
    return <Map<String, dynamic>>[];
  }

  Future<Map<String, dynamic>> mqttStatus() async {
    final res = await http.get(_uri('/api/mqtt/status'));
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> mqttConnect({
    required String host,
    required int port,
  }) async {
    final res = await http.post(
      _uri('/api/mqtt/connect', {'host': host, 'port': port}),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> mqttSaved() async {
    final res = await http.get(_uri('/api/mqtt/saved'));
    _ensureOk(res);
    final decoded = jsonDecode(res.body);
    if (decoded is List) return decoded.cast<Map<String, dynamic>>();
    if (decoded is Map && decoded['saved'] is List) {
      return (decoded['saved'] as List).cast<Map<String, dynamic>>();
    }
    return <Map<String, dynamic>>[];
  }

  void _ensureOk(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}
