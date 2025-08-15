import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shows a generic error snackbar anywhere in the app.
void showErrorSnackbar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: Colors.red),
  );
}

/// Handles HTTP/network errors globally. Redirects to login on 401, shows snackbar for others.
void handleHttpError(BuildContext context, int statusCode, {String? message}) {
  if (statusCode == 401) {
    // Unauthorized: redirect to login
    context.go('/login');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Session expired. Please log in again.')),
    );
  } else {
    showErrorSnackbar(context, message ?? 'An error occurred.');
  }
} 