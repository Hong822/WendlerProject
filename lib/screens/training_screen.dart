import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/wendler.dart';
import '../data/app_settings.dart';
import '../data/workout_db.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs.dart';
import '../widgets/plate_view.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key, required this.sessionId});

  final int sessionId;

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

enum _Checkpoint { joker, supplemental, finish }

class _TrainingScreenState extends State<TrainingScreen> {
  SessionRecord? _session;
  int _idx = 0;
  int _reps = 0;

  DateTime? _restEnd;
  int _restTotal = 0;
  Timer? _ticker;
  bool _busy = false;

  List<SetRecord> get _sets => _session!.sets;
  SetRecord get _current => _sets[_idx];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final s = await WorkoutDb.getSession(widget.sessionId);
    if (!mounted) return;
    if (s == null || s.sets.isEmpty) {
      Navigator.pop(context);
      return;
    }
    var idx = s.currentIndex.clamp(0, s.sets.length - 1);
    if (s.sets[idx].done) {
      final next = s.sets.indexWhere((e) => !e.done, idx);
      idx = next == -1 ? s.sets.length - 1 : next;
    }
    setState(() {
      _session = s;
      _setIndex(idx, persist: false);
    });
  }

  void _setIndex(int idx, {bool persist = true}) {
    _idx = idx;
    _reps = _sets[idx].actualReps ?? _sets[idx].targetReps;
    if (persist) {
      _session!.currentIndex = idx;
      WorkoutDb.updateSession(_session!);
    }
  }

  // ---------------------------------------------------------------- rest timer
  int get _restRemaining {
    final end = _restEnd;
    if (end == null) return 0;
    final r = end.difference(DateTime.now()).inMilliseconds;
    return r <= 0 ? 0 : (r / 1000).ceil();
  }

  void _startRest(SetKind kind) {
    final base = AppSettings.restSeconds;
    final sec = kind == SetKind.warmup ? (base ~/ 2).clamp(30, base) : base;
    _restTotal = sec;
    _restEnd = DateTime.now().add(Duration(seconds: sec));
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_restRemaining <= 0) {
        _stopRest();
        HapticFeedback.heavyImpact();
        SystemSound.play(SystemSoundType.alert);
      }
      setState(() {});
    });
  }

  void _stopRest() {
    _ticker?.cancel();
    _ticker = null;
    _restEnd = null;
  }

  void _extendRest(int sec) {
    if (_restEnd == null) return;
    setState(() {
      _restEnd = _restEnd!.add(Duration(seconds: sec));
      _restTotal += sec;
    });
  }

  // ------------------------------------------------------------------ actions
  Future<void> _completeCurrent() async {
    if (_busy) return;
    _busy = true;
    try {
      final s = _current;
      s.done = true;
      s.actualReps = s.amrap ? _reps : s.targetReps;
      s.doneAt = DateTime.now();
      await WorkoutDb.updateSet(s);
      HapticFeedback.mediumImpact();
      final moved = await _moveNext(from: _idx);
      if (moved) {
        setState(() => _startRest(s.kind));
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _skipCurrent() async {
    if (_busy) return;
    _busy = true;
    try {
      await _moveNext(from: _idx);
    } finally {
      _busy = false;
    }
  }

  /// 다음 세트로 이동. 세션이 끝났으면 false.
  Future<bool> _moveNext({required int from}) async {
    final next = from + 1;
    if (next >= _sets.length) {
      await _finish(confirm: false);
      return false;
    }
    final curKind = _sets[from].kind;
    final nextKind = _sets[next].kind;
    final suppIdx = _sets.indexWhere((e) => e.kind == SetKind.supplemental);

    _Checkpoint? choice;
    if (curKind == SetKind.pr && nextKind == SetKind.joker) {
      choice =
          await _askCheckpoint(withJoker: true, hasSupplemental: suppIdx != -1);
    } else if (curKind == SetKind.joker && nextKind == SetKind.supplemental) {
      choice = await _askCheckpoint(withJoker: false, hasSupplemental: true);
    }

    switch (choice) {
      case _Checkpoint.finish:
        await _finish(confirm: false);
        return false;
      case _Checkpoint.supplemental:
        setState(() => _setIndex(suppIdx));
        return true;
      case _Checkpoint.joker:
      case null:
        setState(() => _setIndex(next));
        return true;
    }
  }

  Future<_Checkpoint?> _askCheckpoint({
    required bool withJoker,
    required bool hasSupplemental,
  }) {
    final supp = _session!.supplemental.id;
    return showModalBottomSheet<_Checkpoint>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                withJoker ? '메인 세트 완료! 다음은?' : '조커 세트 완료! 다음은?',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            if (withJoker)
              ListTile(
                leading: const Icon(Icons.bolt),
                title: const Text('조커 세트 진행'),
                subtitle: const Text('컨디션이 좋을 때 TM 이상의 무게로 추가 세트'),
                onTap: () => Navigator.pop(ctx, _Checkpoint.joker),
              ),
            if (hasSupplemental)
              ListTile(
                leading: const Icon(Icons.fitness_center),
                title:
                    Text(withJoker ? '보조 세트($supp)로 건너뛰기' : '보조 세트($supp) 진행'),
                onTap: () => Navigator.pop(ctx, _Checkpoint.supplemental),
              ),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('오늘 운동 종료'),
              onTap: () => Navigator.pop(ctx, _Checkpoint.finish),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _finish({required bool confirm}) async {
    final session = _session!;
    if (confirm) {
      final ok = await showConfirmDialog(
        context,
        title: '운동 종료',
        message: session.doneCount == 0
            ? '완료한 세트가 없어 이 기록은 삭제됩니다.'
            : '남은 세트는 건너뛰고 오늘 운동을 마칠까요?',
        confirmLabel: '종료',
      );
      if (!ok || !mounted) return;
    }
    _stopRest();

    if (session.doneCount == 0) {
      await WorkoutDb.deleteSession(session.id!);
      if (mounted) Navigator.pop(context);
      return;
    }

    session.status = SessionStatus.done;
    session.finishedAt = DateTime.now();
    await WorkoutDb.updateSession(session);
    final tmChanges = await AppSettings.advanceProgress();
    if (!mounted) return;
    await _showSummary(session, tmChanges);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _showSummary(SessionRecord s, List<TmChange>? tmChanges) {
    final pr = s.prSet;
    final e1rm = s.estimated1Rm;
    final next = AppSettings.progress;
    final missed =
        pr != null && pr.done && (pr.actualReps ?? 0) < pr.targetReps;
    double? reducedTo;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final theme = Theme.of(ctx);
          final cs = theme.colorScheme;
          final curTm = AppSettings.tm(s.lift);
          return AlertDialog(
            icon: const Icon(Icons.emoji_events_outlined, size: 40),
            title: const Text('수고하셨습니다!'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${s.lift.koName} · ${s.doneCount}/${s.sets.length} 세트'),
                  Text('총 볼륨 ${formatKg(s.totalVolume)} kg'),
                  if (pr != null && pr.done) ...[
                    const SizedBox(height: 8),
                    Text('PR ${formatKg(pr.weight)}kg × ${pr.actualReps}회',
                        style: theme.textTheme.titleMedium),
                    if (e1rm != null)
                      Text(
                          '추정 1RM ${formatKg(WendlerProgram.roundWeight(e1rm, 0.5))} kg'),
                  ],
                  if (missed) ...[
                    const SizedBox(height: 8),
                    Text(
                      '최소 반복 수(${pr.targetReps}회)에 못 미쳤어요. '
                      '이 종목은 이번 사이클이 끝나도 TM이 오르지 않아요. '
                      '크게 실패했다면 TM을 10% 낮춰 다시 쌓는 것을 권장해요.',
                      style: TextStyle(color: cs.error),
                    ),
                    const SizedBox(height: 8),
                    if (reducedTo == null)
                      OutlinedButton.icon(
                        icon: const Icon(Icons.trending_down),
                        onPressed: () async {
                          final v = await AppSettings.reduceTm(s.lift);
                          setLocal(() => reducedTo = v);
                        },
                        label: Text(
                          'TM 10% 낮추기 (${formatKg(curTm)} → '
                          '${formatKg(WendlerProgram.reducedTm(curTm, AppSettings.roundStep))}kg)',
                        ),
                      )
                    else
                      Text('TM을 ${formatKg(reducedTo!)}kg으로 낮췄어요',
                          style: TextStyle(
                              color: cs.primary, fontWeight: FontWeight.w700)),
                  ],
                  if (tmChanges != null) ...[
                    const SizedBox(height: 12),
                    Text('🎉 사이클 완료! 종목별 TM',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(color: cs.primary)),
                    const SizedBox(height: 4),
                    for (final c in tmChanges)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: Text(c.lift.koName)),
                            Flexible(
                              child: Text(
                                c.decision == TmDecision.increase
                                    ? '${formatKg(c.before)} → ${formatKg(c.after)}kg'
                                    : '${formatKg(c.after)}kg ${c.decision.koLabel}',
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  color: c.decision == TmDecision.increase
                                      ? cs.primary
                                      : cs.onSurfaceVariant,
                                  fontWeight: c.decision == TmDecision.increase
                                      ? FontWeight.w700
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 8),
                  Text('다음 운동: ${AppSettings.liftOrder[next.slot].koName} · '
                      '${WendlerProgram.weekNames[next.week]}'),
                ],
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('확인'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _onBack() async {
    final ok = await showConfirmDialog(
      context,
      title: '잠시 나가기',
      message: '진행 상황은 저장돼요. 홈에서 이어할 수 있습니다.',
      confirmLabel: '나가기',
    );
    if (ok && mounted) Navigator.pop(context);
  }

  // --------------------------------------------------------------------- UI
  @override
  Widget build(BuildContext context) {
    final session = _session;
    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: '나가기',
            icon: const Icon(Icons.close),
            onPressed: _onBack,
          ),
          titleSpacing: 0,
          title: Text(
            '${session.lift.koName} · ${WendlerProgram.weekNames[session.week]}',
            style: theme.textTheme.titleSmall
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
          actions: [
            Center(
              child: Text('${session.doneCount}/${session.sets.length}',
                  style: theme.textTheme.labelLarge.num
                      ?.copyWith(color: cs.onSurfaceVariant)),
            ),
            TextButton(
              onPressed: () => _finish(confirm: true),
              child: const Text('종료'),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LinearProgressIndicator(
                value: session.doneCount / session.sets.length,
                minHeight: 3,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          children: [
            _CurrentSetView(
              set: _current,
              reps: _reps,
              onRepsChanged: (v) => setState(() => _reps = v),
            ),
            if (_restEnd != null) ...[
              const SizedBox(height: 16),
              _RestTimerCard(
                remaining: _restRemaining,
                total: _restTotal,
                onAdd: () => _extendRest(30),
                onSkip: () => setState(_stopRest),
              ),
            ],
            const SizedBox(height: 24),
            const SectionLabel('전체 세트'),
            const SizedBox(height: 6),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < _sets.length; i++)
                    _SetTile(
                      set: _sets[i],
                      current: i == _idx,
                      onTap:
                          i == _idx ? null : () => setState(() => _setIndex(i)),
                    ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              OutlinedButton(
                onPressed: _skipCurrent,
                child: const Text('건너뛰기'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _completeCurrent,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(_current.done ? '다시 기록' : '세트 완료'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrentSetView extends StatelessWidget {
  const _CurrentSetView({
    required this.set,
    required this.reps,
    required this.onRepsChanged,
  });

  final SetRecord set;
  final int reps;
  final ValueChanged<int> onRepsChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      children: [
        SectionLabel(
          set.amrap ? '${set.label} · 최소 ${set.targetReps}회 이상' : set.label,
          color: set.amrap ? cs.primary : null,
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatKg(set.weight),
                style: theme.textTheme.displayLarge.num?.copyWith(
                  fontSize: 76,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2,
                  height: 1.05,
                ),
              ),
              Text(' kg',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(color: cs.onSurfaceVariant)),
            ],
          ),
        ),
        Text.rich(
          TextSpan(children: [
            TextSpan(
                text: '× ${set.repsText}',
                style: theme.textTheme.headlineSmall.num
                    ?.copyWith(fontWeight: FontWeight.w700)),
            TextSpan(
                text: '  ·  TM ${(set.percent * 100).round()}%',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: cs.onSurfaceVariant)),
          ]),
        ),
        const SizedBox(height: 14),
        PlateView(weight: set.weight, bar: AppSettings.barWeight),
        if (set.amrap) ...[
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RoundButton(
                icon: Icons.remove,
                tooltip: '반복 수 줄이기',
                onPressed: reps > 0 ? () => onRepsChanged(reps - 1) : null,
              ),
              SizedBox(
                width: 110,
                child: Column(
                  children: [
                    Text('$reps',
                        style: theme.textTheme.displaySmall.num?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: reps < set.targetReps ? cs.error : null,
                        )),
                    Text(
                      reps > 0
                          ? 'e1RM ${formatKg(WendlerProgram.roundWeight(WendlerProgram.estimated1Rm(set.weight, reps), 0.5))}kg'
                          : '반복 수',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              _RoundButton(
                icon: Icons.add,
                tooltip: '반복 수 늘리기',
                onPressed: reps < 50 ? () => onRepsChanged(reps + 1) : null,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            reps < set.targetReps
                ? '최소 ${set.targetReps}회에 못 미치면 이번 사이클 TM이 유지돼요'
                : '바 속도가 떨어지거나 자세가 무너지면 멈추세요\n실패할 때까지 하지 않아요',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: reps < set.targetReps ? cs.error : cs.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton(
      {required this.icon, required this.onPressed, this.tooltip});

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 28,
      style: IconButton.styleFrom(
        backgroundColor: cs.surfaceContainerHigh,
        foregroundColor: cs.onSurface,
        minimumSize: const Size(56, 56),
      ),
      icon: Icon(icon),
    );
  }
}

final _compact = TextButton.styleFrom(
  visualDensity: VisualDensity.compact,
  padding: const EdgeInsets.symmetric(horizontal: 8),
  minimumSize: const Size(48, 40),
);

class _RestTimerCard extends StatelessWidget {
  const _RestTimerCard({
    required this.remaining,
    required this.total,
    required this.onAdd,
    required this.onSkip,
  });

  final int remaining;
  final int total;
  final VoidCallback onAdd;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final mm = (remaining ~/ 60).toString().padLeft(2, '0');
    final ss = (remaining % 60).toString().padLeft(2, '0');
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(
                value: total == 0 ? 0 : remaining / total,
                strokeWidth: 4,
                strokeCap: StrokeCap.round,
                backgroundColor: cs.outlineVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('휴식',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant)),
                    Text('$mm:$ss',
                        style: theme.textTheme.titleLarge.num
                            ?.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            TextButton(
              style: _compact,
              onPressed: onAdd,
              child: const Text('+30초'),
            ),
            TextButton(
              style: _compact,
              onPressed: onSkip,
              child: const Text('건너뛰기'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetTile extends StatelessWidget {
  const _SetTile({required this.set, required this.current, this.onTap});

  final SetRecord set;
  final bool current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final Color? fg = set.done
        ? cs.onSurfaceVariant
        : current
            ? cs.primary
            : null;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: current ? cs.primary.withValues(alpha: 0.10) : null,
        ),
        child: Row(
          children: [
            Icon(
              set.done
                  ? Icons.check_circle
                  : current
                      ? Icons.play_circle_fill
                      : Icons.circle_outlined,
              size: 20,
              color: set.done || current ? cs.primary : cs.outlineVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(set.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: fg,
                    fontWeight: current ? FontWeight.w800 : null,
                  )),
            ),
            Text(
              '${formatKg(set.weight)}kg × '
              '${set.done && set.actualReps != null ? set.actualReps : set.repsText}',
              style: theme.textTheme.bodyMedium.num?.copyWith(
                color: fg,
                fontWeight: current ? FontWeight.w800 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
