import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'base_provider.dart';
import 'auth.dart';

class WatchExercisesProvider with ChangeNotifier {
  final AuthProvider auth;
  late BaseProvider base;
  final Map<int, String> _nameCache = HashMap();

  WatchExercisesProvider(this.auth) {
    base = BaseProvider(auth);
  }

  Future<String> getName(int exerciseId) async {
    if (_nameCache.containsKey(exerciseId)) return _nameCache[exerciseId]!;
    try {
      final data = await base.get(base.makeUrl('exerciseinfo', id: exerciseId));
      String? name;
      if (data is Map && data['translations'] is List && (data['translations'] as List).isNotEmpty) {
        final t = (data['translations'] as List).first;
        name = t['name']?.toString();
      }
      name ??= 'Exercise #$exerciseId';
      _nameCache[exerciseId] = name;
      return name;
    } catch (_) {
      final fallback = 'Exercise #$exerciseId';
      _nameCache[exerciseId] = fallback;
      return fallback;
    }
  }
}

