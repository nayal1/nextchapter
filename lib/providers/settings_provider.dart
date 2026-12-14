import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage) {
    _load();
  }

  static const _key = 'settings';

  final StorageService _storage;
  bool _personalized = true;

  bool get personalized => _personalized;

  void setPersonalized(bool value) {
    _personalized = value;
    notifyListeners();
    _storage.writeJson(_key, {'personalized': value});
  }

  void _load() {
    try {
      final raw = _storage.readJson(_key);
      if (raw is Map && raw['personalized'] is bool) {
        _personalized = raw['personalized'] as bool;
      }
    } catch (_) {
      _personalized = true;
    }
  }
}