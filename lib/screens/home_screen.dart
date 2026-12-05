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
      supplemental: AppSettings.supplemental,
      step: AppSettings.roundStep,
    );
    if (!mounted) return;
    setState(() {
      _active = active;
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
        supplemental: AppSettings.supplemental,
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
    await WorkoutDb.deleteSession(_active!.id!);
    await _reload();
  }

  Future<void> _push(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final theme = Theme.of(context);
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
            _ProgressCard(progress: _progress, order: _order),
            const SizedBox(height: 16),
            if (_active != null) ...[
              _ActiveSessionCard(
                session: _active!,
                onResume: () => _openTraining(_active!.id!),
                onRestart: _restartActive,
                onDiscard: _discardActive,
              ),
              const SizedBox(height: 16),
            ],
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final l in _order) ...[
                    ChoiceChip(
                      label: Text(l.koName),
                      selected: l == _lift,
                      onSelected:
                          _active != null ? null : (_) => _selectLift(l),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            _PlanCard(
              lift: _lift,
              tm: _tm,
              plan: _plan,
              supplemental: AppSettings.supplemental,
            ),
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
                label: Text('${_lift.koName} 시작'),
              ),
            ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress, required this.order});

  final Progress progress;
  final List<Lift> order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionLabel('사이클 ${progress.cycle}'),
            const SizedBox(height: 2),
            Text(WendlerProgram.weekNames[progress.week],
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            SegmentBar(
              count: WendlerProgram.weeksPerCycle,
              done: progress.week,
              currentFraction: (progress.slot + 0.5) / order.length,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                for (var i = 0; i < order.length; i++)
                  Text(
                    '${i < progress.slot ? '✓' : '○'} ${order[i].koName}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          i < progress.slot ? cs.primary : cs.onSurfaceVariant,
                      fontWeight: i < progress.slot ? FontWeight.w700 : null,
                    ),
                  ),
              ],
            ),
          ],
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
            SectionLabel('진행 중', color: cs.primary),
            const SizedBox(height: 2),
            Text(session.lift.koName, style: theme.textTheme.titleLarge),
            Text(
              '${WendlerProgram.weekNames[session.week]} · '
              '${session.doneCount}/${session.sets.length} 세트 완료',
              style: theme.textTheme.bodyMedium.num
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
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

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.lift,
    required this.tm,
    required this.plan,
    required this.supplemental,
  });

  final Lift lift;
  final double tm;
  final List<PlannedSet> plan;
  final Supplemental supplemental;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final groups = <SetKind, List<PlannedSet>>{};
    for (final s in plan) {
      groups.putIfAbsent(s.kind, () => []).add(s);
    }
    final supp = groups[SetKind.supplemental];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(lift.koName, style: theme.textTheme.titleLarge),
                ),
                Text('TM ${formatKg(tm)}kg',
                    style: theme.textTheme.labelLarge.num?.copyWith(
                        color: cs.primary, fontWeight: FontWeight.w800)),
              ],
            ),
            if (tm <= 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('1RM이 입력되지 않았어요. 설정에서 입력해 주세요.',
                    style: TextStyle(color: cs.error)),
              ),
            for (final entry in groups.entries)
              if (entry.key != SetKind.supplemental) ...[
                const SizedBox(height: 14),
                SectionLabel(
                    entry.key == SetKind.joker ? '조커 (선택)' : entry.key.koName),
                const SizedBox(height: 2),
                for (var i = 0; i < entry.value.length; i++)
                  _SetRow(
                    set: entry.value[i],
                    last: i == entry.value.length - 1,
                  ),
              ],
            if (supp != null) ...[
              const SizedBox(height: 14),
              SectionLabel('보조 · ${supplemental.id}'),
              const SizedBox(height: 2),
              _SetRow(set: supp.first, last: true, setCount: supp.length),
            ],
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({required this.set, required this.last, this.setCount});

  final PlannedSet set;
  final bool last;
  final int? setCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hi = set.amrap;
    final color = hi ? cs.primary : null;
    final style = theme.textTheme.bodyLarge.num?.copyWith(
      color: color,
      fontWeight: hi ? FontWeight.w800 : null,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(
                bottom: BorderSide(
                    color: cs.outlineVariant.withValues(alpha: 0.6))),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text('${(set.percent * 100).round()}%',
                style: theme.textTheme.bodySmall.num
                    ?.copyWith(color: color ?? cs.onSurfaceVariant)),
          ),
          Expanded(child: Text('${formatKg(set.weight)} kg', style: style)),
          Text(
            setCount != null
                ? '$setCount × ${set.reps}'
                : (hi ? '× ${set.reps}+' : '× ${set.reps}'),
            style: style,
          ),
        ],
      ),
    );
  }
}
