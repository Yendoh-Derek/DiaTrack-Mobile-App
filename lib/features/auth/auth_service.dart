import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../../core/api_client.dart';
import '../../core/constants.dart';
import '../../core/secure_storage.dart';

class AuthService {
  Future<String?> login(String username, String password) async {
    final url = Uri.parse('${AppConstants.apiBaseUrl}/token');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'username': username,
        'password': password,
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['access_token'] as String?;
      if (token != null) {
        await SecureStorage.writeToken(token);
        return null;
      }
      developer.log('Invalid server response: ${response.body}');
      return 'Invalid response from server.';
    } else if (response.statusCode == 401) {
      developer.log('Authentication failed: ${response.body}');
      return 'Invalid credentials.';
    } else {
      developer.log('Login failed with status ${response.statusCode}: ${response.body}');
      return 'Login failed. Please try again.';
    }
  }

  Future<String?> signup(String username, String email, String password) async {
    developer.log('Attempting signup with username: $username, email: $email');
    final response = await ApiClient.post('/register', {
      'username': username,
      'email': email,
      'password': password,
    });
    if (response.statusCode == 200 || response.statusCode == 201) {
      return null;
    } else if (response.statusCode == 409) {
      developer.log('User exists: ${response.body}');
      return 'User already exists.';
    } else {
      developer.log('Signup failed with status ${response.statusCode}: ${response.body}');
      try {
        final errorData = jsonDecode(response.body);
        return errorData['detail'] ?? 'Sign up failed. Please try again.';
      } catch (e) {
        return 'Sign up failed. Please try again.';
      }
    }
  }
} 