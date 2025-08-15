import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/api_client.dart';
import 'dart:convert';

class UserInfo {
  final String username;
  final String email;
  UserInfo({required this.username, required this.email});
}

class UserController extends StateNotifier<AsyncValue<UserInfo?>> {
  UserController() : super(const AsyncValue.loading()) {
    fetchUser();
  }

  Future<void> fetchUser() async {
    try {
      final response = await ApiClient.get('/me', auth: true);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        state = AsyncValue.data(UserInfo(
          username: data['username'] ?? '',
          email: data['email'] ?? '',
        ));
      } else {
        state = AsyncValue.error('Failed to fetch user info', StackTrace.current);
      }
    } catch (e) {
      state = AsyncValue.error('Error: $e', StackTrace.current);
    }
  }
}

final userControllerProvider = StateNotifierProvider<UserController, AsyncValue<UserInfo?>>((ref) {
  return UserController();
});

class SettingsController extends StateNotifier<ThemeMode> {
  static const _themeKey = 'theme_mode';
  SettingsController() : super(ThemeMode.dark) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = prefs.getString(_themeKey);
    if (mode == 'light') {
      state = ThemeMode.light;
    } else {
      state = ThemeMode.dark;
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, isDark ? 'dark' : 'light');
  }
}

final settingsControllerProvider = StateNotifierProvider<SettingsController, ThemeMode>((ref) {
  return SettingsController();
}); 