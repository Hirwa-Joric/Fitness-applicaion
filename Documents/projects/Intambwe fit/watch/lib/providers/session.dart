import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

import 'auth.dart';
import 'base_provider.dart';

class SessionProvider with ChangeNotifier {
  final _logger = Logger('WatchSession');
  final AuthProvider auth;
  late BaseProvider base;

  SessionProvider(this.auth) {
    base = BaseProvider(auth);
  }

  int? activeRoutineId;
  int? activeSessionId;

  Future<void> fetchLatestRoutine() async {
    final data = await base.get(base.makeUrl('routine', query: {
      'ordering': '-creation_date',
      'limit': '1',
      'is_template': 'false',
    }));
    if (data['results'] is List && data['results'].isNotEmpty) {
      activeRoutineId = data['results'][0]['id'] as int;
      notifyListeners();
    }
  }

  Future<void> fetchOngoingSession() async {
    final list = await base.get(base.makeUrl('workoutsession', query: {
      'ordering': '-date',
      'limit': '1',
    }));
    if (list is Map && list['results'] is List && list['results'].isNotEmpty) {
      final s = list['results'][0];
      if (s['time_end'] == null) {
        activeSessionId = s['id'] as int;
      } else {
        activeSessionId = null;
      }
      notifyListeners();
    }
  }

  Future<void> startSession({int? routineId}) async {
    final rid = routineId ?? activeRoutineId;
    if (rid == null) return;
    final now = DateTime.now();
    final body = {
      'routine': rid,
      'date': now.toIso8601String().split('T')[0],
      'impression': 2,
      'notes': '',
      'time_start': _hhmmss(now),
      'time_end': null,
    };
    try {
      final resp = await base.post(base.makeUrl('workoutsession'), body);
      activeSessionId = (resp['id'] is int) ? resp['id'] as int : null;
      if (activeSessionId == null) {
        // Some servers return no body; fetch latest to get ID
        await fetchOngoingSession();
      }
      _logger.info('Started session $activeSessionId for routine $rid');
      notifyListeners();
    } catch (e) {
      _logger.severe('Failed to start session: $e');
      rethrow;
    }
  }

  Future<void> endSession() async {
    if (activeSessionId == null) return;
    final now = DateTime.now();
    final body = {
      'time_end': _hhmmss(now),
    };
    try {
      await base.patch(base.makeUrl('workoutsession', id: activeSessionId), body);
      _logger.info('Ended session $activeSessionId');
      activeSessionId = null;
      notifyListeners();
    } catch (e) {
      _logger.warning('Failed to end session cleanly: $e');
      activeSessionId = null;
      notifyListeners();
    }
  }

  String _hhmmss(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';
}
