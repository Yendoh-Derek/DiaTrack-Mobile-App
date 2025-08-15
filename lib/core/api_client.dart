import 'dart:convert';
import 'dart:async';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'constants.dart';
import 'secure_storage.dart';

class ApiClient {
  static const _timeout = Duration(seconds: 10);
  static final _cache = <String, dynamic>{};
  static const _cacheDuration = Duration(minutes: 5);

  static Future<http.Response> post(String path, Map<String, dynamic> body, {bool auth = false}) async {
    try {
      final headers = await _getHeaders(auth);
      final url = Uri.parse('${AppConstants.apiBaseUrl}$path');
      developer.log('Making POST request to $url');
      final response = await http.post(
        url, 
        headers: headers, 
        body: jsonEncode(body)
      ).timeout(_timeout);
      developer.log('Response status: ${response.statusCode}, body: ${response.body}');
      return response;
    } catch (e) {
      developer.log('API error: $e');
      if (e is TimeoutException) {
        return http.Response('{"error": "Request timed out"}', 408);
      }
      return http.Response('{"error": "Network error: $e"}', 503);
    }
  }

  static Future<http.Response> get(String path, {bool auth = false, bool useCache = true}) async {
    try {
      if (useCache && _cache.containsKey(path)) {
        final cachedData = _cache[path];
        if (cachedData['timestamp'].add(_cacheDuration).isAfter(DateTime.now())) {
          return http.Response(jsonEncode(cachedData['data']), 200);
        }
      }

      final headers = await _getHeaders(auth);
      final url = Uri.parse('${AppConstants.apiBaseUrl}$path');
      developer.log('Making GET request to $url');
      final response = await http.get(
        url, 
        headers: headers
      ).timeout(_timeout);
      
      if (response.statusCode == 200 && useCache) {
        _cache[path] = {
          'data': jsonDecode(response.body),
          'timestamp': DateTime.now(),
        };
      }
      
      developer.log('Response status: ${response.statusCode}, body: ${response.body}');
      return response;
    } catch (e) {
      developer.log('API error: $e');
      if (e is TimeoutException) {
        return http.Response('{"error": "Request timed out"}', 408);
      }
      return http.Response('{"error": "Network error: $e"}', 503);
    }
  }

  static Future<http.Response> patch(String path, Map<String, dynamic> body, {bool auth = false}) async {
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };
      if (auth) {
        final token = await SecureStorage.readToken();
        if (token != null) headers['Authorization'] = 'Bearer $token';
      }
      final url = Uri.parse('${AppConstants.apiBaseUrl}$path');
      developer.log('Making PATCH request to $url');
      final response = await http.patch(
        url, 
        headers: headers, 
        body: jsonEncode(body)
      ).timeout(_timeout);
      developer.log('Response status: ${response.statusCode}, body: ${response.body}');
      return response;
    } catch (e) {
      developer.log('API error: $e');
      if (e is TimeoutException) {
        return http.Response('{"error": "Request timed out"}', 408);
      }
      return http.Response('{"error": "Network error: $e"}', 503);
    }
  }

  static Future<Map<String, String>> _getHeaders(bool auth) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (auth) {
      final token = await SecureStorage.readToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static void clearCache() {
    _cache.clear();
  }
} 