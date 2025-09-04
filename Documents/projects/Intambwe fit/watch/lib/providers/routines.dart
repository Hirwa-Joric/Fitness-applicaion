import 'package:flutter/foundation.dart';

import '../models/routine.dart';
import '../models/day.dart';
import '../models/exercise_plan.dart';
import 'exercises.dart';
import 'base_provider.dart';
import 'auth.dart';

class WatchRoutinesProvider with ChangeNotifier {
  final AuthProvider auth;
  late BaseProvider base;

  WatchRoutinesProvider(this.auth) {
    base = BaseProvider(auth);
  }

  List<RoutineItem> _routines = [];
  final Map<int, List<DayItem>> _daysByRoutine = {};

  List<RoutineItem> get routines => List.unmodifiable(_routines);
  List<DayItem> daysFor(int routineId) => List.unmodifiable(_daysByRoutine[routineId] ?? const []);

  Future<void> fetchRoutines() async {
    final data = await base.get(base.makeUrl('routine', query: {
      'ordering': '-creation_date',
      'limit': '100',
      'is_template': 'false',
    }));
    final List<dynamic> results = (data is Map && data['results'] is List) ? data['results'] : [];
    _routines = results.map((e) => RoutineItem.fromJson(e as Map<String, dynamic>)).toList();
    notifyListeners();
  }

  Future<void> fetchDays(int routineId) async {
    final data = await base.get(base.makeUrl('day', query: {
      'routine': '$routineId',
      'limit': '100',
      'ordering': 'order',
    }));
    final List<dynamic> results = (data is Map && data['results'] is List) ? data['results'] : [];
    final mapped = results.map((e) => DayItem.fromJson(e as Map<String, dynamic>)).toList();
    // Deduplicate by order to avoid repeated labels like multiple "Monday" entries
    mapped.sort((a, b) => a.order.compareTo(b.order));
    final Map<num, DayItem> uniqueByOrder = {};
    for (final d in mapped) {
      uniqueByOrder.putIfAbsent(d.order, () => d);
    }
    _daysByRoutine[routineId] = uniqueByOrder.values.toList();
    notifyListeners();
  }

  Future<List<ExercisePlanItem>> fetchDayPlan({
    required int routineId,
    required int dayId,
    required WatchExercisesProvider exercises,
  }) async {
    final results = await Future.wait([
      base.get(base.makeUrl('routine', id: routineId, objectMethod: 'date-sequence-display')),
      base.get(base.makeUrl('routine', id: routineId, objectMethod: 'structure')),
    ]);

    final List<dynamic> dayDataList = (results[0] as List).cast<dynamic>();
    Map<String, dynamic>? structure = results[1] as Map<String, dynamic>?;

    // Find a DayData entry matching our day id
    Map<String, dynamic>? dayData;
    for (final entry in dayDataList) {
      final e = (entry as Map<String, dynamic>);
      if (e['day'] is Map && (e['day']['id'] == dayId)) {
        dayData = e;
        break;
      }
    }
    // Fallback: first element if not found
    dayData ??= (dayDataList.isNotEmpty) ? dayDataList.first as Map<String, dynamic> : null;

    final List<dynamic> slots = (dayData?['slots'] as List<dynamic>? ?? []);

    // Collect set configs grouped by exerciseId
    final Map<int, List<Map<String, dynamic>>> byExercise = {};
    for (final slot in slots) {
      final sets = (slot as Map<String, dynamic>)['sets'] as List<dynamic>? ?? [];
      for (final set in sets) {
        final s = set as Map<String, dynamic>;
        final exId = s['exercise'] as int;
        byExercise.putIfAbsent(exId, () => []);
        byExercise[exId]!.add(s);
      }
    }

    // Resolve names and build items
    final List<ExercisePlanItem> items = [];
    for (final entry in byExercise.entries) {
      final id = entry.key;
      final name = await exercises.getName(id);
      final setTexts = entry.value
          .map((s) => (s['text_repr']?.toString() ?? ''))
          .where((t) => t.isNotEmpty)
          .toList();
      final restSeconds = entry.value
          .map((s) => s['rest'] is num ? (s['rest'] as num).toInt() : null)
          .toList();
      items.add(ExercisePlanItem(exerciseId: id, name: name, setTexts: setTexts, restSeconds: restSeconds));
    }

    return items;
  }
}
