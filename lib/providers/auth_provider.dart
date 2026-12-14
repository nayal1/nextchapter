import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider._(this._secure, this._email);

  static const demoEmail = 'naya@narxoz.kz';
  static const _demoPassword = '1234';
  static const _sessionKey = 'session_email';

  final FlutterSecureStorage _secure;
  String? _email;

  static Future<AuthProvider> create() async {
    final secure = FlutterSecureStorage();
    String? savedEmail;
    try {
      savedEmail = await secure.read(key: _sessionKey);
    } catch (_) {
      savedEmail = null;
    }
    return AuthProvider._(secure, savedEmail);
  }

  bool get isLoggedIn => _email != null;
  String? get email => _email;

  String get displayName {
    final email = _email;
    if (email == null) return 'Guest';
    final name = email.split('@').first;
    if (name.isEmpty) return 'Reader';
    return name[0].toUpperCase() + name.substring(1);
  }

  String get initial => displayName[0].toUpperCase();

  static String? validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your email';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password';
    return null;
  }

  Future<String?> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    final normalized = email.trim().toLowerCase();
    if (normalized != demoEmail) {
      return 'No account found with this email.';
    }
    if (password != _demoPassword) {
      return 'Incorrect password. Please try again.';
    }

    _email = normalized;
    notifyListeners();
    try {
      await _secure.write(key: _sessionKey, value: normalized);
    } catch (_) {
    }
    return null;
  }

  Future<void> logout() async {
    _email = null;
    notifyListeners();
    try {
      await _secure.delete(key: _sessionKey);
    } catch (_) {
    }
  }
}