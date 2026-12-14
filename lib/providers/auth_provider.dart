import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider._(
    this._secure,
    this._storage,
    this._email,
    this._password,
    this._name,
    this._phone,
  );

  static const demoEmail = 'naya@narxoz.kz';
  static const _initialPassword = '1234';
  static const _sessionKey = 'session_email';
  static const _passwordKey = 'password';
  static const _profileKey = 'profile';

  final FlutterSecureStorage _secure;
  final StorageService _storage;
  String? _email;
  String _password;
  String _name;
  String _phone;

  static Future<AuthProvider> create(StorageService storage) async {
    final secure = FlutterSecureStorage();

    String? savedEmail;
    String? savedPassword;
    try {
      savedEmail = await secure.read(key: _sessionKey);
      savedPassword = await secure.read(key: _passwordKey);
    } catch (_) {
    }

    var name = '';
    var phone = '';
    try {
      final raw = storage.readJson(_profileKey);
      if (raw is Map) {
        name = raw['name'] as String? ?? '';
        phone = raw['phone'] as String? ?? '';
      }
    } catch (_) {
    }

    return AuthProvider._(
      secure,
      storage,
      savedEmail,
      savedPassword ?? _initialPassword,
      name,
      phone,
    );
  }

  bool get isLoggedIn => _email != null;
  String? get email => _email;
  String get phone => _phone;

  String get displayName {
    if (_name.trim().isNotEmpty) return _name.trim();
    final email = _email;
    if (email == null) return 'Guest';
    final fromEmail = email.split('@').first;
    if (fromEmail.isEmpty) return 'Reader';
    return fromEmail[0].toUpperCase() + fromEmail.substring(1);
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

  static String? validateName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your name';
    if (text.length < 2) return 'Name is too short';
    return null;
  }

  static String? validatePhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\+?[0-9 ()-]{7,16}$').hasMatch(text)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? validateNewPassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter a new password';
    if (value.length < 6) return 'Use at least 6 characters';
    return null;
  }

  Future<String?> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    final normalized = email.trim().toLowerCase();
    if (normalized != demoEmail) {
      return 'No account found with this email.';
    }
    if (password != _password) {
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

  void updateProfile({required String name, required String phone}) {
    _name = name.trim();
    _phone = phone.trim();
    notifyListeners();
    _storage.writeJson(_profileKey, {'name': _name, 'phone': _phone});
  }

  Future<String?> changePassword(String current, String next) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (current != _password) return 'Current password is incorrect.';
    if (next == current) {
      return 'New password must be different from the current one.';
    }

    _password = next;
    try {
      await _secure.write(key: _passwordKey, value: next);
    } catch (_) {
    }
    return null;
  }
}