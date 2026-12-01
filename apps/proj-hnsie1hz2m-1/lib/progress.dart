import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'levels.dart';

class Progress extends ChangeNotifier {
  static const String _key = 'pixel_jumper_progress_v1';

  int unlocked = 1;
  List<int> bestCoins = List<int>.filled(kLevels.length, 0);
  bool loaded = false;

  int get totalCoins => bestCoins.fold(0, (a, b) => a + b);
  int get completedCount =>
      bestCoins.where((c) => c > 0).length;

  bool isUnlocked(int index) => index < unlocked;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        final u = data['u'];
        if (u is int) {
          unlocked = u.clamp(1, kLevels.length);
        }
        final c = data['c'];
        if (c is List) {
          for (var i = 0; i < c.length && i < bestCoins.length; i++) {
            if (c[i] is int) bestCoins[i] = c[i] as int;
          }
        }
      }
    } catch (_) {
      // Persistence is unavailable (e.g. tests); fall back to defaults.
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> completeLevel(int index, int coins) async {
    unlocked = math.max(unlocked, math.min(index + 2, kLevels.length));
    bestCoins[index] = math.max(bestCoins[index], coins);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _key, jsonEncode({'u': unlocked, 'c': bestCoins}));
    } catch (_) {
      // Ignore write failures; progress still counts for this session.
    }
  }
}
