import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../../core/api_client.dart';

class UserInfo {
  final String username;
  final String email;
  UserInfo({required this.username, required this.email});
}

class PredictionSummary {
  final double riskScore;
  final String timestamp;
  PredictionSummary({required this.riskScore, required this.timestamp});
}

class HomeState {
  final bool isLoading;
  final String? error;
  final UserInfo? user;
  final PredictionSummary? recentPrediction;
  HomeState({this.isLoading = false, this.error, this.user, this.recentPrediction});
  HomeState copyWith({bool? isLoading, String? error, UserInfo? user, PredictionSummary? recentPrediction}) => HomeState(
    isLoading: isLoading ?? this.isLoading,
    error: error,
    user: user ?? this.user,
    recentPrediction: recentPrediction ?? this.recentPrediction,
  );
}

class HomeController extends StateNotifier<HomeState> {
  HomeController() : super(HomeState()) {
    fetchData();
  }

  Future<void> fetchData() async {
    if (!mounted) return;
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // Clear cache before fetching to ensure fresh data
      ApiClient.clearCache();
      
      // Fetch user info and predictions in parallel
      final futures = await Future.wait([
        _fetchUserInfo(),
        _fetchPredictions(),
      ], eagerError: false);

      if (!mounted) return;

      final userInfo = futures[0] as UserInfo?;
      final prediction = futures[1] as PredictionSummary?;

      state = state.copyWith(
        isLoading: false,
        user: userInfo,
        recentPrediction: prediction,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: 'Error: $e');
    }
  }

  Future<UserInfo?> _fetchUserInfo() async {
    try {
      final response = await ApiClient.get('/me', auth: true, useCache: true);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserInfo(
          username: data['username'] ?? '',
          email: data['email'] ?? '',
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<PredictionSummary?> _fetchPredictions() async {
    try {
      final response = await ApiClient.get('/predictions', auth: true, useCache: false);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List && data.isNotEmpty) {
          final latest = data.last;
          return PredictionSummary(
            riskScore: (latest['risk_score'] as num?)?.toDouble() ?? 0.0,
            timestamp: latest['prediction_time'] ?? '',
          );
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

final homeControllerProvider = StateNotifierProvider<HomeController, HomeState>((ref) {
  return HomeController();
}); 