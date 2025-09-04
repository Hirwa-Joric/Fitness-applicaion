import 'dart:async';

import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';

import '../models/exercise_plan.dart';

class WorkoutNowScreen extends StatefulWidget {
  final int routineId;
  final int dayId;
  final String title;
  final List<ExercisePlanItem> plan;
  const WorkoutNowScreen({
    super.key,
    required this.routineId,
    required this.dayId,
    required this.title,
    required this.plan,
  });

  @override
  State<WorkoutNowScreen> createState() => _WorkoutNowScreenState();
}

class _WorkoutNowScreenState extends State<WorkoutNowScreen> {
  int _index = 0;
  int? _restLeft;
  Timer? _timer;
  bool _resting = false;

  ExercisePlanItem get current => widget.plan[_index];

  void _advance() {
    _stopTimer();
    if (_index < widget.plan.length - 1) {
      setState(() { _index++; _resting = false; });
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _startRest({int? override}) {
    _stopTimer();
    final secs = override ?? (current.restSeconds.firstWhere((e) => e != null, orElse: () => 60) ?? 60);
    setState(() { _restLeft = secs; _resting = true; });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_restLeft == null) { t.cancel(); return; }
      if (_restLeft! <= 1) {
        t.cancel();
        setState(() { _restLeft = null; _resting = false; });
        _advance();
      } else {
        setState(() { _restLeft = _restLeft! - 1; });
      }
    });
  }

  void _stopTimer() { _timer?.cancel(); _timer = null; _restLeft = null; }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i18n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Text('${_index + 1}/${widget.plan.length}', textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              current.name,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              current.setTexts.isNotEmpty ? current.setTexts.join(' | ') : '—',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            if (_restLeft != null) ...[
              Text(
                _formatRest(_restLeft!),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
            ],
            FilledButton(
              onPressed: _resting
                  ? null
                  : () {
                      _startRest();
                    },
              child: Text(_resting ? '…' : i18n.doneRest),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _resting ? _advance : () => _startRest(),
                    child: Text(_resting ? i18n.skip : i18n.rest),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _advance,
                    child: Text(i18n.next),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatRest(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    final i18n = AppLocalizations.of(context)!;
    return i18n.restTimer('$m:$s');
  }
}
