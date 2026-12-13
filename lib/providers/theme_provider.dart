import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage) {
    _isDark = _storage.getBool(_key);
  }

  static const _key = 'is_dark_theme';

  final StorageService _storage;
  bool _isDark = false;

  bool get isDark => _isDark;
  ThemeMode get mode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDark(bool value) async {
    if (_isDark == value) return;
    _isDark = value;
    notifyListeners(); 
    await _storage.setBool(_key, value);
  }

  Future<void> toggle() => setDark(!_isDark);
}