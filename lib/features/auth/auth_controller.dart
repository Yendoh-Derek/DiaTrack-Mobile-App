import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'auth_service.dart';
import '../../core/error_handler.dart';

class AuthState {
  final bool isLoading;
  final String? error;
  AuthState({this.isLoading = false, this.error});
  AuthState copyWith({bool? isLoading, String? error}) => AuthState(
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );
}

class AuthController extends StateNotifier<AuthState> {
  final AuthService _authService;
  AuthController(this._authService) : super(AuthState());

  Future<bool> login(BuildContext context, String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final error = await _authService.login(username, password);
    if (error == null) {
      state = state.copyWith(isLoading: false, error: null);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: error);
      handleHttpError(context, 400, message: error);
      return false;
    }
  }

  Future<bool> signup(BuildContext context, String username, String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final error = await _authService.signup(username, email, password);
    if (error == null) {
      state = state.copyWith(isLoading: false, error: null);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: error);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return false;
    }
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(AuthService());
}); 