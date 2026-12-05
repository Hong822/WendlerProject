import 'package:flutter/material.dart';

import '../core/wendler.dart';
import '../data/app_settings.dart';
import '../data/workout_db.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'training_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  bool _starting = false;
  SessionRecord? _active;

  late Progress _progress;
  late List<Lift> _order;
  late Lift _lift;
  late double _tm;
  late List<PlannedSet> _plan;
  SetRecord? _lastPr; // 지난 사이클 같은 주차 PR
  double? _bestE1rm;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final active = await WorkoutDb.getActiveSession();
    _progress = AppSettings.progress;
    _order = AppSettings.liftOrder;
    _lift = _order[_progress.slot];
    _tm = AppSettings.tm(_lift);
    _plan = WendlerProgram.buildSession(
      tm: _tm,
      week: _progress.week,
      supplemental: AppSettings.supplementalFor(_lift),
      step: AppSettings.roundStep,
    );
    final lastPr = await WorkoutDb.lastPr(_lift, _progress.week,
        beforeCycle: _progress.cycle);
    final best = await WorkoutDb.bestE1rm(_lift);
    if (!mounted) return;
    setState(() {
      _active = active;
      _lastPr = lastPr;
      _bestE1rm = best;
      _loading = false;
    });
  }

  Future<void> _selectLift(Lift lift) async {
    await AppSettings.setProgress(Progress(
      cycle: _progress.cycle,
      week: _progress.week,
      slot: _order.indexOf(lift),
    ));
    await _reload();
  }

  Future<void> _pickLift() async {
    if (_active != null) return;
    final v = await showChoiceDialog<Lift>(
      context,
      title: '오늘 할 종목',
      current: _lift,
      options: [
        for (var i = 0; i < _order.length; i++)
          (_order[i], '${_order[i].koName}${i < _progress.slot ? '  ✓' : ''}'),
      ],
    );
    if (v != null && v != _lift) await _selectLift(v);
  }

  Future<void> _startNew() async {
    // 빠른 연속 탭으로 세션이 중복 생성되지 않도록
    if (_starting || _active != null) return;
    if (_tm <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_lift.koName}의 1RM/TM을 먼저 설정해 주세요'),
          action: SnackBarAction(
            label: '설정',
            onPressed: () => _push(const SettingsScreen()),
          ),
        ),
      );
      return;
    }
    _starting = true;
    try {
      final session = await WorkoutDb.createSession(
        lift: _lift,
        cycle: _progress.cycle,
        week: _progress.week,
        tm: _tm,
        supplemental: AppSettings.supplementalFor(_lift),
        bodyweight: AppSettings.bodyweight,
        planned: _plan,
      );
      await _openTraining(session.id!);
    } finally {
      _starting = false;
    }
  }

  Future<void> _openTraining(int sessionId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TrainingScreen(sessionId: sessionId)),
    );
    await _reload();
  }

  Future<void> _restartActive() async {
    final ok = await showConfirmDialog(
      context,
      title: '처음부터 다시',
      message: '진행 중인 세트 기록을 모두 지우고 처음부터 시작할까요?',
      confirmLabel: '다시 시작',
    );
    if (!ok) return;
    await AppSettings.clearRest();
    await WorkoutDb.restartSession(_active!);
    await _openTraining(_active!.id!);
  }

  Future<void> _discardActive() async {
    final ok = await showConfirmDialog(
      context,
      title: '진행 중인 운동 삭제',
      message: '이 운동 기록을 삭제합니다. 진행 상황(주차)은 바뀌지 않습니다.',
      confirmLabel: '삭제',
      destructive: true,
    );
    if (!ok) return;
    await AppSettings.clearRest();
    await WorkoutDb.deleteSession(_active!.id!);
    await _reload();
  }

  Future<void> _push(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    await _reload();
  }

  String? get _recordHint {
    final last = _lastPr;
    final pr = _plan.where((s) => s.kind == SetKind.pr).firstOrNull;
    final parts = <String>[];
    if (last != null) {
      parts.add('지난 사이클 PR · ${formatKg(last.weight)}kg × ${last.actualReps}');
    }
    final best = _bestE1rm;
    if (pr != null && best != null) {
      final r = WendlerProgram.repsToBeat(pr.weight, best);
      if (r != null) parts.add('$r회면 신기록');
    }
    return parts.isEmpty ? null : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final theme = Theme.of(context);
    final hint = _recordHint;
    return Scaffold(
      appBar: AppBar(
        title: Text('5/3/1',
            style: theme.appBarTheme.titleTextStyle?.copyWith(
                color: theme.colorScheme.primary, letterSpacing: -0.5)),
        actions: [
          IconButton(
            tooltip: '운동 기록',
            icon: const Icon(Icons.history),
            onPressed: () => _push(const HistoryScreen()),
          ),
          IconButton(
            tooltip: '설정',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _push(const SettingsScreen()),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _TodayCard(
              progress: _progress,
              lift: _lift,
              liftsPerWeek: _order.length,
              onChangeLift: _active == null ? _pickLift : null,
            ),
            const SizedBox(height: 12),
            if (_active != null) ...[
              _ActiveSessionCard(
                session: _active!,
                onResume: () => _openTraining(_active!.id!),
                onRestart: _restartActive,
                onDiscard: _discardActive,
              ),
              const SizedBox(height: 12),
            ],
            _PlanSummaryCard(
              plan: _plan,
              tm: _tm,
              supplemental: AppSettings.supplementalFor(_lift),
            ),
            if (hint != null) ...[
              const SizedBox(height: 12),
              Text(hint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _active != null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton.icon(
                onPressed: _startNew,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('시작'),
              ),
            ),
    );
  }
}

/// 이번 주 진행 링 + 오늘 종목
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.progress,
    required this.lift,
    required this.liftsPerWeek,
    required this.onChangeLift,
  });

  final Progress progress;
  final Lift lift;
  final int liftsPerWeek;
  final VoidCallback? onChangeLift;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final done = progress.slot;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onChangeLift,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: done / liftsPerWeek,
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                        backgroundColor: cs.outlineVariant,
                      ),
                    ),
                    Text('$done/$liftsPerWeek',
                        style: theme.textTheme.labelMedium.num
                            ?.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(
                        '사이클 ${progress.cycle} · ${WendlerProgram.weekNames[progress.week]}'),
                    const SizedBox(height: 2),
                    Text('오늘은 ${lift.koName}',
                        style: theme.textTheme.titleLarge),
                  ],
                ),
              ),
              if (onChangeLift != null)
                Icon(Icons.swap_horiz, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveSessionCard extends StatelessWidget {
  const _ActiveSessionCard({
    required this.session,
    required this.onResume,
    required this.onRestart,
    required this.onDiscard,
  });

  final SessionRecord session;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: cs.primary, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('${session.lift.koName} 진행 중',
                      style: theme.textTheme.titleMedium),
                ),
                Text('${session.doneCount}/${session.sets.length}',
                    style: theme.textTheme.titleMedium.num
                        ?.copyWith(color: cs.primary)),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: session.doneCount / session.sets.length,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onResume,
                    child: const Text('이어하기'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: onRestart,
                  child: const Text('처음부터'),
                ),
                IconButton(
                  tooltip: '삭제',
                  onPressed: onDiscard,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 세트 구성을 그룹별 한 줄로 요약
class _PlanSummaryCard extends StatelessWidget {
  const _PlanSummaryCard({
    required this.plan,
    required this.tm,
    required this.supplemental,
  });

  final List<PlannedSet> plan;
  final double tm;
  final Supplemental supplemental;

  /// 같은 그룹 세트들을 짧은 문장으로: "50 → 75kg · 3세트", "80 · 92.5kg × 5"
  static String summarize(List<PlannedSet> sets) {
    if (sets.length == 1) {
      final s = sets.first;
      return '${formatKg(s.weight)}kg × ${s.reps}${s.amrap ? '+' : ''}';
    }
    final sameWeight = sets.every((s) => s.weight == sets.first.weight);
    final sameReps = sets.every((s) => s.reps == sets.first.reps);
    if (sameWeight) {
      return '${formatKg(sets.first.weight)}kg  ${sets.length}×${sets.first.reps}';
    }
    if (sets.length > 2) {
      return '${formatKg(sets.first.weight)} → ${formatKg(sets.last.weight)}kg'
          '${sameReps ? ' × ${sets.first.reps}' : ''} · ${sets.length}세트';
    }
    if (sameReps) {
      return '${sets.map((s) => formatKg(s.weight)).join(' · ')}kg × ${sets.first.reps}';
    }
    return sets.map((s) => '${formatKg(s.weight)}×${s.reps}').join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (tm <= 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('1RM이 입력되지 않았어요. 설정에서 입력해 주세요.',
              style: TextStyle(color: cs.error)),
        ),
      );
    }
    final groups = <SetKind, List<PlannedSet>>{};
    for (final s in plan) {
      groups.putIfAbsent(s.kind, () => []).add(s);
    }
    final rows = <Widget>[];
    groups.forEach((kind, sets) {
      final isPr = kind == SetKind.pr;
      final isJoker = kind == SetKind.joker;
      final label = switch (kind) {
        SetKind.supplemental => supplemental.id,
        SetKind.joker => '조커',
        _ => kind.koName,
      };
      rows.add(Opacity(
        opacity: isJoker ? 0.6 : 1,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: isPr ? 14 : 12),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                child: Text(label,
                    style: isPr
                        ? theme.textTheme.titleSmall?.copyWith(
                            color: cs.primary, fontWeight: FontWeight.w900)
                        : theme.textTheme.bodyMedium
                            ?.copyWith(color: cs.onSurfaceVariant)),
              ),
              Expanded(
                child: Text(
                  isJoker ? '선택' : summarize(sets),
                  textAlign: TextAlign.end,
                  style: isPr
                      ? theme.textTheme.titleLarge.num?.copyWith(
                          color: cs.primary, fontWeight: FontWeight.w800)
                      : theme.textTheme.bodyLarge.num,
                ),
              ),
            ],
          ),
        ),
      ));
    });
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}
