import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/exercise_plan.dart';
import '../providers/routines.dart';
import '../providers/exercises.dart';
import '../providers/session.dart';
import '../l10n/generated/app_localizations.dart';
import 'workout_now_screen.dart';

class DayDetailScreen extends StatefulWidget {
  final int routineId;
  final int dayId;
  final String routineName;
  final String dayName;
  const DayDetailScreen({
    super.key,
    required this.routineId,
    required this.dayId,
    required this.routineName,
    required this.dayName,
  });

  @override
  State<DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends State<DayDetailScreen> {
  bool _loading = true;
  String? _error;
  List<ExercisePlanItem> _plan = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    final rp = context.read<WatchRoutinesProvider>();
    final xp = context.read<WatchExercisesProvider>();
    try {
      final items = await rp.fetchDayPlan(
        routineId: widget.routineId,
        dayId: widget.dayId,
        exercises: xp,
      );
      setState(() { _plan = items; _loading = false; });
    } catch (e) {
      setState(() { _error = 'Failed to load plan'; _loading = false; });
    }
  }

  Future<void> _startSessionAndGo() async {
    final session = context.read<SessionProvider>();
    try {
      await session.startSession(routineId: widget.routineId);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WorkoutNowScreen(
            routineId: widget.routineId,
            dayId: widget.dayId,
            title: widget.dayName,
            plan: _plan,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start session: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final i18n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.dayName, maxLines: 1, overflow: TextOverflow.ellipsis),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          children: [
            if (_loading) const Center(child: CircularProgressIndicator()),
            if (_error != null) Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
            if (!_loading && _error == null) ...[
              FilledButton(
                onPressed: _plan.isEmpty ? null : _startSessionAndGo,
                child: Text(i18n.startWorkout),
              ),
              const SizedBox(height: 10),
              for (final e in _plan)
                Card(
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.fitness_center),
                    title: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      e.setTexts.isNotEmpty ? e.setTexts.join(' | ') : '—',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: _plan.isEmpty ? null : _startSessionAndGo,
                  ),
                ),
              if (_plan.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(i18n.noExercisesForDay, textAlign: TextAlign.center),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
