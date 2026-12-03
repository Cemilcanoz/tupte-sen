// Sahibi: Samet. Açılmış en yüksek seviyeyi shared_preferences'ta tutar (yalnız cihazda).
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class LevelProgress {
  static const _prefKey = 'highest_unlocked';

  Future<int> highestUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_prefKey) ?? 1;
    return max(1, saved);
  }

  Future<void> markCompleted(int levelNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final current = max(1, prefs.getInt(_prefKey) ?? 1);
    final updated = max(current, levelNumber + 1);
    if (updated != current || !prefs.containsKey(_prefKey)) {
      await prefs.setInt(_prefKey, updated);
    }
  }
}
