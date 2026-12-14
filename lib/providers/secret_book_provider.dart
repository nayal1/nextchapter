import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/secret_picks.dart';
import '../models/secret_pick.dart';

class SecretBookProvider extends ChangeNotifier {
  SecretBookProvider()
      : _current = secretPicks[_random.nextInt(secretPicks.length)];

  static final _random = Random();

  SecretPick _current;

  SecretPick get current => _current;

  void shuffle() {
    SecretPick next;
    do {
      next = secretPicks[_random.nextInt(secretPicks.length)];
    } while (next.genre == _current.genre);

    _current = next;
    notifyListeners();
  }
}