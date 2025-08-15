import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import '../../core/api_client.dart';
import '../../core/error_handler.dart';

class PredictionItem {
  final String id;
  final double riskScore;
  final String timestamp;
  PredictionItem({required this.id, required this.riskScore, required this.timestamp});
}

class HistoryState {
  final bool isLoading;
  final String? error;
  final List<PredictionItem> predictions;
  HistoryState({this.isLoading = false, this.error, this.predictions = const []});
  HistoryState copyWith({bool? isLoading, String? error, List<PredictionItem>? predictions}) => HistoryState(
    isLoading: isLoading ?? this.isLoading,
    error: error,
    predictions: predictions ?? this.predictions,
  );
}

class HistoryController extends StateNotifier<HistoryState> {
  HistoryController() : super(HistoryState());

  Future<void> fetchPredictions(BuildContext context) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await ApiClient.get('/predictions', auth: true);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          final predictions = data.map<PredictionItem>((item) => PredictionItem(
            id: item['prediction_id'] ?? '',
            riskScore: (item['risk_score'] as num?)?.toDouble() ?? 0.0,
            timestamp: item['prediction_time'] ?? '',
          )).toList();
          state = state.copyWith(isLoading: false, predictions: predictions);
        } else {
          state = state.copyWith(isLoading: false, predictions: []);
        }
      } else {
        state = state.copyWith(isLoading: false, error: 'Failed to fetch predictions');
        handleHttpError(context, response.statusCode, message: 'Failed to fetch predictions');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error: $e');
      showErrorSnackbar(context, 'Error: $e');
    }
  }

  Future<bool> deletePrediction(BuildContext context, String id) async {
    try {
      final response = await ApiClient.post('/predictions/delete', {'prediction_id': id}, auth: true);
      if (response.statusCode == 200 || response.statusCode == 204) {
        // Clear the cache to ensure fresh data
        ApiClient.clearCache();
        state = state.copyWith(
          predictions: state.predictions.where((p) => p.id != id).toList(),
        );
        return true;
      }
      final errorData = jsonDecode(response.body);
      final errorMessage = errorData['error'] ?? 'Failed to delete prediction';
      handleHttpError(context, response.statusCode, message: errorMessage);
      return false;
    } catch (e) {
      showErrorSnackbar(context, 'Error deleting prediction: $e');
      return false;
    }
  }
}

final historyControllerProvider = StateNotifierProvider<HistoryController, HistoryState>((ref) {
  return HistoryController();
}); 