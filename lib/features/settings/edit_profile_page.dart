import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'settings_controller.dart';
import '../../core/api_client.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);
  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  bool _loading = false;
  String? _initialUsername;
  String? _initialEmail;

  @override
  void initState() {
    super.initState();
    final user = ref.read(userControllerProvider).value;
    _initialUsername = user?.username ?? '';
    _initialEmail = user?.email ?? '';
    _usernameController = TextEditingController(text: _initialUsername);
    _emailController = TextEditingController(text: _initialEmail);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final Map<String, dynamic> body = {
      'current_password': _currentPasswordController.text.trim(),
    };
    if (_usernameController.text.trim() != _initialUsername) {
      body['username'] = _usernameController.text.trim();
    }
    if (_emailController.text.trim() != _initialEmail) {
      body['email'] = _emailController.text.trim();
    }
    if (_newPasswordController.text.trim().isNotEmpty) {
      body['password'] = _newPasswordController.text.trim();
    }
    setState(() => _loading = true);
    try {
      final response = await ApiClient.patch(
        '/me',
        body,
        auth: true,
      );
      if (response.statusCode == 200) {
        if (mounted) {
          ref.read(userControllerProvider.notifier).fetchUser();
          context.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated!')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                key: const Key('edit-profile-username'),
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
                autofillHints: const [AutofillHints.username],
                validator: (v) => v == null || v.isEmpty ? 'Enter username' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('edit-profile-email'),
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                autofillHints: const [AutofillHints.email],
                validator: (v) => v == null || v.isEmpty ? 'Enter email' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _newPasswordController,
                decoration: const InputDecoration(labelText: 'New Password (optional)'),
                obscureText: true,
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _currentPasswordController,
                decoration: const InputDecoration(labelText: 'Current Password (required)'),
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                validator: (v) => v == null || v.isEmpty ? 'Enter your current password' : null,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _saveProfile,
                  child: _loading
                      ? const CircularProgressIndicator.adaptive()
                      : const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 