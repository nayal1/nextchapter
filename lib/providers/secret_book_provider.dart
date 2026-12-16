import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/secret_picks.dart';
import '../models/secret_pick.dart';

class SecretBookProvider extends ChangeNotifier {
  SecretBookProvider() {
    _current = _pick();
  }

  static final _random = Random();

  Set<String> _purchased = {};
  SecretPick? _current;

  SecretPick? get current => _current;

  void updatePurchased(Set<String> ids) {
    if (setEquals(ids, _purchased)) return;
    _purchased = ids;

    final current = _current;
    if (current != null && ids.contains(current.id)) {
      _current = _pick(avoid: current);
    }
    Future<void>.microtask(notifyListeners);
  }

  void shuffle() {
    final next = _pick(avoid: _current);
    if (next == null) return;
    _current = next;
    notifyListeners();
  }

  SecretPick? _pick({SecretPick? avoid}) {
    final available =
        secretPicks.where((pick) => !_purchased.contains(pick.id)).toList();
    if (available.isEmpty) return null;

    var options = available
        .where((pick) => avoid == null || pick.genre != avoid.genre)
        .toList();
    if (options.isEmpty) {
      options = available
          .where((pick) => avoid == null || pick.id != avoid.id)
          .toList();
    }
    if (options.isEmpty) options = available;

    return options[_random.nextInt(options.length)];
  }
}