import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/routines.dart';
import '../providers/auth.dart';
import '../providers/session.dart';
import 'routine_days_screen.dart';
import 'auth_screen.dart';
import '../l10n/generated/app_localizations.dart';

class RoutineListScreen extends StatefulWidget {
  const RoutineListScreen({super.key});

  @override
  State<RoutineListScreen> createState() => _RoutineListScreenState();
}

class _RoutineListScreenState extends State<RoutineListScreen> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = context.read<WatchRoutinesProvider>();
    try {
      await r.fetchRoutines();
      setState(() {
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Failed to load routines';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final routines = context.watch<WatchRoutinesProvider>().routines;
    final i18n = AppLocalizations.of(context)!;
    final session = context.watch<SessionProvider>();
    final hasSession = session.activeSessionId != null;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          if (hasSession) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(i18n.activeSession, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.timer, size: 18),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '#${session.activeSessionId}',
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
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Text(i18n.yourRoutines, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (_error != null) Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
          if (!_loading && _error == null) ...[
            for (final item in routines)
              Card(
                child: ListTile(
                  dense: true,
                  title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RoutineDaysScreen(routineId: item.id, routineName: item.name),
                      ),
                    );
                  },
                ),
              ),
            if (routines.isEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(i18n.noRoutines, textAlign: TextAlign.center),
              ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.logout),
                title: Text(i18n.logout),
                onTap: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const AuthScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
