import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import '../../core/api_client.dart';
import '../../core/error_handler.dart';

class RiskResult {
  final double riskScore;
  final List<Map<String, dynamic>> shapValues;
  final String recommendation;
  RiskResult({required this.riskScore, required this.shapValues, required this.recommendation});
}

class RiskFormState {
  final bool isLoading;
  final String? error;
  final RiskResult? result;
  RiskFormState({this.isLoading = false, this.error, this.result});
  RiskFormState copyWith({bool? isLoading, String? error, RiskResult? result}) => RiskFormState(
    isLoading: isLoading ?? this.isLoading,
    error: error,
    result: result,
  );
}

class RiskFormController extends StateNotifier<RiskFormState> {
  RiskFormController() : super(RiskFormState());

  Future<bool> submit(BuildContext context, Map<String, dynamic> input) async {
    state = state.copyWith(isLoading: true, error: null, result: null);
    final response = await ApiClient.post('/predict', input, auth: true);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final riskScore = (data['risk_score'] as num?)?.toDouble() ?? 0.0;
      final shap = (data['shap_values'] as Map<String, dynamic>?) ?? {};
      final shapList = shap.entries.map((e) => {'feature': e.key, 'contribution': e.value.toString()}).toList();
      final recommendation = data['recommendation'] as String? ?? '';
      state = state.copyWith(
        isLoading: false,
        result: RiskResult(riskScore: riskScore, shapValues: shapList, recommendation: recommendation),
      );
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: 'Prediction failed.');
      handleHttpError(context, response.statusCode, message: 'Prediction failed.');
      return false;
    }
  }
}

final riskFormControllerProvider = StateNotifierProvider<RiskFormController, RiskFormState>((ref) {
  return RiskFormController();
}); 