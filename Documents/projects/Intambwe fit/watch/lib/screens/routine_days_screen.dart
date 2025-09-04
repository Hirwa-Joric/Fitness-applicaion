import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/routines.dart';
import '../providers/session.dart';
import 'day_detail_screen.dart';
import '../l10n/generated/app_localizations.dart';

class RoutineDaysScreen extends StatefulWidget {
  final int routineId;
  final String routineName;
  const RoutineDaysScreen({super.key, required this.routineId, required this.routineName});

  @override
  State<RoutineDaysScreen> createState() => _RoutineDaysScreenState();
}

class _RoutineDaysScreenState extends State<RoutineDaysScreen> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      await context.read<WatchRoutinesProvider>().fetchDays(widget.routineId);
      setState(() { _loading = false; });
    } catch (e) {
      setState(() { _loading = false; _error = 'Failed to load days'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WatchRoutinesProvider>();
    final days = provider.daysFor(widget.routineId);
    final session = context.watch<SessionProvider>();
    final hasSession = session.activeSessionId != null;
    final i18n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routineName, maxLines: 1, overflow: TextOverflow.ellipsis),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          children: [
            if (hasSession) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.timer, size: 18),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${i18n.activeSession} #${session.activeSessionId}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () async => session.endSession(),
                        child: Text(i18n.end),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            FilledButton(
              onPressed: () async {
                try {
                  await session.startSession(routineId: widget.routineId);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(i18n.sessionStarted)),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${i18n.couldNotStartSession}: $e')),
                  );
                }
              },
              child: Text(i18n.startSession),
            ),
            const SizedBox(height: 12),
            Text(i18n.days, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            if (_loading) const Center(child: CircularProgressIndicator()),
            if (_error != null) Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
            if (!_loading && _error == null) ...[
              for (final d in days)
                Card(
                  child: ListTile(
                    dense: true,
                    leading: d.isRest ? const Icon(Icons.bedtime) : const Icon(Icons.fitness_center),
                    title: Text(i18n.dayN((d.order.toInt() + 1).toString()), maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(d.isRest ? '${i18n.restDay} • ${d.name}' : d.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () async {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DayDetailScreen(
                            routineId: widget.routineId,
                            dayId: d.id,
                            routineName: widget.routineName,
                            dayName: d.name,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              if (days.isEmpty)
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
