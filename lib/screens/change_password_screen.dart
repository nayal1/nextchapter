import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/form_decoration.dart';
import '../utils/snackbars.dart';
import '../widgets/app_bottom_nav.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscure = true;
  bool _loading = false;
  String? _serverError;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _serverError = null;
    });

    final error = await context.read<AuthProvider>().changePassword(
          _currentController.text,
          _newController.text,
        );
    if (!mounted) return;

    if (error == null) {
      showAppSnackBar(context, 'Password updated');
      Navigator.of(context).pop();
    } else {
      setState(() {
        _loading = false;
        _serverError = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    Widget toggle() => IconButton(
          icon: Icon(
            _obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: c.muted,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            TextFormField(
              controller: _currentController,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              style: text.bodyMedium,
              validator: AuthProvider.validatePassword,
              decoration: appInputDecoration(
                context,
                'Current password',
                Icons.lock_outline,
                suffix: toggle(),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _newController,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              style: text.bodyMedium,
              validator: AuthProvider.validateNewPassword,
              decoration: appInputDecoration(
                context,
                'New password',
                Icons.lock_reset,
                suffix: toggle(),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _confirmController,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              style: text.bodyMedium,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Repeat the new password';
                }
                if (value != _newController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
              decoration: appInputDecoration(
                context,
                'Confirm new password',
                Icons.lock_reset,
                suffix: toggle(),
              ),
            ),
            if (_serverError != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.heart.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.heart),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, size: 18, color: c.heart),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _serverError!,
                        style: text.bodySmall?.copyWith(color: c.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: c.onPrimary,
                      ),
                    )
                  : const Text('Update password'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}