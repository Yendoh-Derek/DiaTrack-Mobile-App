import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import '../../core/api_client.dart';
import '../../core/error_handler.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;
  ChatState({this.messages = const [], this.isLoading = false, this.error});
  ChatState copyWith({List<ChatMessage>? messages, bool? isLoading, String? error}) => ChatState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );
}

class ChatController extends StateNotifier<ChatState> {
  ChatController() : super(ChatState());

  Future<void> sendMessage(BuildContext context, String text) async {
    final newMessages = List<ChatMessage>.from(state.messages)
      ..add(ChatMessage(text: text, isUser: true));
    state = state.copyWith(messages: newMessages, isLoading: true, error: null);
    try {
      final response = await ApiClient.post('/chat', {'message': text}, auth: true);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final reply = data['reply'] ?? 'No response.';
        state = state.copyWith(
          messages: [...state.messages, ChatMessage(text: reply, isUser: false)],
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false, error: 'Failed to get response.');
        handleHttpError(context, response.statusCode, message: 'Failed to get response.');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error: $e');
      showErrorSnackbar(context, 'Error: $e');
    }
  }
}

final chatControllerProvider = StateNotifierProvider<ChatController, ChatState>((ref) {
  return ChatController();
}); 