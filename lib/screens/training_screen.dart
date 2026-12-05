import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/wendler.dart';
import '../data/app_settings.dart';
import '../data/workout_db.dart';
import '../services/backup_service.dart';
import '../services/rest_notifier.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs.dart';
import '../widgets/term_info.dart';
import '../widgets/plate_view.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key, required this.sessionId});

  final int sessionId;

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

enum _Checkpoint { joker, supplemental, finish }

class _TrainingScreenState extends State<TrainingScreen>
    with WidgetsBindingObserver {
  SessionRecord? _session;
  int _idx = 0;
  int _reps = 0;
  double? _prevBestE1rm;

  PageController? _page;

  DateTime? _restEnd;
  int _restTotal = 0;
  Timer? _ticker;
  bool _busy = false;

  /// 마지막에 보조 운동 체크리스트 카드를 붙일지 (화면을 열 때 설정 기준)
  final bool _hasAssist = AppSettings.useAssistance;

  List<SetRecord> get _sets => _session!.sets;
  int get _pageCount => _sets.length + (_hasAssist ? 1 : 0);
  bool get _onAssist => _idx >= _sets.length;
  SetRecord get _current => _sets[_idx.clamp(0, _sets.length - 1)];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    RestNotifier.keepScreenOn(true);
    RestNotifier.ensurePermission();
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _page?.dispose();
    RestNotifier.cancel();
    RestNotifier.keepScreenOn(false);
    super.dispose();
  }

  /// 앱이 백그라운드로 가면 휴식 종료 알림 예약, 돌아오면 취소 (앱 안에서는 진동으로 알림)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      final end = _restEnd;
      if (end != null && _session != null) {
        RestNotifier.schedule(end,
            body: _onAssist
                ? '다음 · 보조 운동'
                : '다음 · ${_current.label} ${formatKg(_current.weight)}kg × ${_current.repsText}');
      }
    } else if (state == AppLifecycleState.resumed) {
      RestNotifier.cancel();
      if (mounted) setState(() {});
    }
  }

  Future<void> _load() async {
    final s = await WorkoutDb.getSession(widget.sessionId);
    final best = s == null ? null : await WorkoutDb.bestE1rm(s.lift);
    if (!mounted) return;
    if (s == null || s.sets.isEmpty) {
      Navigator.pop(context);
      return;
    }
    var idx = s.currentIndex.clamp(0, s.sets.length - 1);
    if (s.sets[idx].done) {
      final next = s.sets.indexWhere((e) => !e.done, idx);
      idx = next != -1
          ? next
          : _hasAssist
              ? s.sets.length
              : s.sets.length - 1;
    }
    final rest = AppSettings.loadRest(s.id!);
    setState(() {
      _session = s;
      _prevBestE1rm = best;
      _page = PageController(initialPage: idx, viewportFraction: 0.8);
      _setIndex(idx, persist: false);
      if (rest != null) {
        _restTotal = rest.total;
        _restEnd = rest.end;
        _runTicker();
      }
    });
  }

  void _setIndex(int idx, {bool persist = true, bool animate = false}) {
    if (_session == null) return;
    final changed = idx != _idx;
    _idx = idx;
    if (idx < _sets.length) {
      _reps = _sets[idx].actualReps ?? _sets[idx].targetReps;
    }
    if (persist && changed && idx < _sets.length) {
      _session!.currentIndex = idx;
      WorkoutDb.updateSession(_session!);
    }
    final page = _page;
    if (animate && page != null && page.hasClients) {
      page.animateToPage(idx,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic);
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
    _saveRest();
    _runTicker();
  }

  void _saveRest() {
    final end = _restEnd;
    final id = _session?.id;
    if (end != null && id != null) AppSettings.saveRest(id, end, _restTotal);
  }

  void _runTicker() {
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
    AppSettings.clearRest();
    RestNotifier.cancel();
  }

  void _extendRest(int sec) {
    if (_restEnd == null) return;
    setState(() {
      _restEnd = _restEnd!.add(Duration(seconds: sec));
      _restTotal += sec;
    });
    _saveRest();
  }

  // ------------------------------------------------------------------ actions
  void _toggleAssist(int i) {
    final s = _session!;
    setState(() {
      if (!s.assistanceDone.remove(i)) s.assistanceDone.add(i);
    });
    HapticFeedback.selectionClick();
    WorkoutDb.updateSession(s);
  }

  Future<void> _completeCurrent() async {
    if (_busy) return;
    _busy = true;
    try {
      final from = _idx;
      final s = _current;
      final before = (done: s.done, reps: s.actualReps, at: s.doneAt);
      s.done = true;
      s.actualReps = s.amrap ? _reps : s.targetReps;
      s.doneAt = DateTime.now();
      await WorkoutDb.updateSet(s);
      HapticFeedback.mediumImpact();
      final moved = await _moveNext(from: from);
      if (moved && mounted) {
        setState(() => _startRest(s.kind));
        _showUndo(from, s, before);
      }
    } finally {
      _busy = false;
    }
  }

  /// 세트 완료 되돌리기 스낵바
  void _showUndo(
      int from, SetRecord s, ({bool done, int? reps, DateTime? at}) before) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      duration: const Duration(seconds: 4),
      content: Text('${s.label} 완료'),
      action: SnackBarAction(
        label: '되돌리기',
        onPressed: () async {
          if (!mounted || _session?.status != SessionStatus.active) return;
          s
            ..done = before.done
            ..actualReps = before.reps
            ..doneAt = before.at;
          await WorkoutDb.updateSet(s);
          if (!mounted) return;
          setState(() {
            _stopRest();
            _setIndex(from, animate: true);
          });
        },
      ),
    ));
  }

  /// 다음 세트로 이동. 세션이 끝났으면 false.
  Future<bool> _moveNext({required int from}) async {
    final next = from + 1;
    if (next >= _sets.length) {
      if (_hasAssist) {
        setState(() => _setIndex(_sets.length, animate: true));
        return true;
      }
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
    if (!mounted) return false;

    switch (choice) {
      case _Checkpoint.finish:
        if (_hasAssist) {
          setState(() => _setIndex(_sets.length, animate: true));
          return true;
        }
        await _finish(confirm: false);
        return false;
      case _Checkpoint.supplemental:
        setState(() => _setIndex(suppIdx, animate: true));
        return true;
      case _Checkpoint.joker:
      case null:
        setState(() => _setIndex(next, animate: true));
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
              title: Text(_hasAssist ? '마무리 · 보조 운동으로' : '오늘 운동 종료'),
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
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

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
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: true,
      builder: (_) => _ResultSheet(
        session: session,
        prevBestE1rm: _prevBestE1rm,
        tmChanges: tmChanges,
      ),
    );
    if (mounted) Navigator.pop(context);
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
    final page = _page;
    if (session == null || page == null) {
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
          centerTitle: true,
          title: Column(
            children: [
              Text(session.lift.koName,
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: cs.onSurfaceVariant)),
              Text('${_idx + 1} / $_pageCount',
                  style: theme.textTheme.titleMedium.num),
            ],
          ),
          actions: [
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
        body: Column(
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: _restEnd == null
                  ? const SizedBox(height: 12)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: _RestBadge(
                        remaining: _restRemaining,
                        total: _restTotal,
                        onAdd: () => _extendRest(30),
                        onEnd: () => setState(_stopRest),
                      ),
                    ),
            ),
            Expanded(
              child: PageView.builder(
                controller: page,
                itemCount: _pageCount,
                onPageChanged: (i) => setState(() => _setIndex(i)),
                itemBuilder: (ctx, i) => AnimatedBuilder(
                  animation: page,
                  builder: (ctx, child) {
                    final p = page.hasClients && page.position.haveDimensions
                        ? page.page ?? _idx.toDouble()
                        : _idx.toDouble();
                    final d = (p - i).abs().clamp(0.0, 1.0);
                    return Opacity(
                      opacity: 1 - d * 0.65,
                      child: Transform.scale(scale: 1 - d * 0.1, child: child),
                    );
                  },
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
                    child: i >= _sets.length
                        ? _AssistCard(
                            focused: i == _idx,
                            done: session.assistanceDone,
                            onToggle: _toggleAssist,
                          )
                        : _SetCard(
                            set: _sets[i],
                            focused: i == _idx,
                            reps: i == _idx ? _reps : null,
                            onRepsChanged: (v) => setState(() => _reps = v),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: _onAssist
              ? FilledButton.icon(
                  onPressed: () => _finish(
                      confirm: _sets
                          .any((e) => !e.done && e.kind != SetKind.joker)),
                  icon: const Icon(Icons.flag_rounded),
                  label: const Text('운동 마치기'),
                )
              : FilledButton.icon(
                  onPressed: _completeCurrent,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(_current.done ? '다시 기록' : '완료하고 다음'),
                ),
        ),
      ),
    );
  }
}

/// 마무리 카드: 보조 운동(Assistance) 체크리스트
class _AssistCard extends StatelessWidget {
  const _AssistCard({
    required this.focused,
    required this.done,
    required this.onToggle,
  });

  final bool focused;
  final Set<int> done;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final names = AppSettings.assistanceNames;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: focused
            ? BorderSide(color: cs.primary, width: 2)
            : BorderSide(color: cs.outlineVariant),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('마무리 · 보조 운동',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: cs.onSurfaceVariant)),
              const InfoButton(Term.assistance, size: 16),
            ]),
            Text('50~100회씩',
                style: theme.textTheme.headlineMedium.num
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (var i = 0; i < AppSettings.assistanceCategories.length; i++)
              CheckboxListTile(
                value: done.contains(i),
                onChanged: (_) => onToggle(i),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text(AppSettings.assistanceCategories[i]),
                subtitle: Text(names[i],
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            const SizedBox(height: 8),
            Text('체크하지 않아도 마칠 수 있어요',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

/// 세트 하나 = 카드 하나
class _SetCard extends StatelessWidget {
  const _SetCard({
    required this.set,
    required this.focused,
    required this.reps,
    required this.onRepsChanged,
  });

  final SetRecord set;
  final bool focused;
  final int? reps; // 현재 카드일 때만
  final ValueChanged<int> onRepsChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final r = reps;
    final showStepper = set.amrap && focused && r != null;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: focused
            ? BorderSide(color: cs.primary, width: 2)
            : BorderSide(color: cs.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SectionLabel(set.label, color: set.amrap ? cs.primary : null),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatKg(set.weight),
                style: theme.textTheme.displayLarge.num?.copyWith(
                  fontSize: 80,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2,
                  height: 1.0,
                ),
              ),
            ),
            Text('kg',
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            Text(
              set.done
                  ? '✓ × ${set.actualReps ?? set.targetReps}'
                  : '× ${set.repsText}',
              style: theme.textTheme.headlineMedium.num?.copyWith(
                fontWeight: FontWeight.w800,
                color: set.done ? cs.primary : null,
              ),
            ),
            const SizedBox(height: 16),
            PlateView(
                weight: set.weight,
                bar: AppSettings.barWeight,
                showCaption: false),
            if (showStepper) ...[
              const SizedBox(height: 16),
              _RepsStepper(set: set, reps: r, onChanged: onRepsChanged),
            ],
          ],
        ),
      ),
    );
  }
}

class _RepsStepper extends StatelessWidget {
  const _RepsStepper(
      {required this.set, required this.reps, required this.onChanged});

  final SetRecord set;
  final int reps;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final under = reps < set.targetReps;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RoundButton(
              icon: Icons.remove,
              tooltip: '반복 수 줄이기',
              onPressed: reps > 0 ? () => onChanged(reps - 1) : null,
            ),
            SizedBox(
              width: 72,
              child: Text('$reps',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineLarge.num?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: under ? cs.error : null,
                  )),
            ),
            _RoundButton(
              icon: Icons.add,
              tooltip: '반복 수 늘리기',
              onPressed: reps < 50 ? () => onChanged(reps + 1) : null,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                under
                    ? '최소 ${set.targetReps}회 미달 · TM 유지'
                    : '자세가 무너지기 전까지',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: under ? cs.error : cs.onSurfaceVariant),
              ),
            ),
            const InfoButton(Term.amrap, size: 16),
          ],
        ),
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
      iconSize: 26,
      style: IconButton.styleFrom(
        backgroundColor: cs.surfaceContainerHigh,
        foregroundColor: cs.onSurface,
        minimumSize: const Size(52, 52),
      ),
      icon: Icon(icon),
    );
  }
}

/// 카드 위 작은 휴식 배지
class _RestBadge extends StatelessWidget {
  const _RestBadge({
    required this.remaining,
    required this.total,
    required this.onAdd,
    required this.onEnd,
  });

  final int remaining;
  final int total;
  final VoidCallback onAdd;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final mm = (remaining ~/ 60).toString();
    final ss = (remaining % 60).toString().padLeft(2, '0');
    final compact = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      minimumSize: const Size(48, 40),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              value: total == 0 ? 0 : remaining / total,
              strokeWidth: 3,
              backgroundColor: cs.outlineVariant,
            ),
          ),
          const SizedBox(width: 10),
          Text('휴식 ', style: theme.textTheme.bodyMedium),
          Expanded(
            child: Text('$mm:$ss',
                style: theme.textTheme.titleMedium.num
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ),
          TextButton(
              style: compact, onPressed: onAdd, child: const Text('+30초')),
          TextButton(style: compact, onPressed: onEnd, child: const Text('끝')),
        ],
      ),
    );
  }
}

/// 운동 결과 바텀시트
class _ResultSheet extends StatefulWidget {
  const _ResultSheet({
    required this.session,
    required this.prevBestE1rm,
    required this.tmChanges,
  });

  final SessionRecord session;
  final double? prevBestE1rm;
  final List<TmChange>? tmChanges;

  @override
  State<_ResultSheet> createState() => _ResultSheetState();
}

class _ResultSheetState extends State<_ResultSheet> {
  double? _reducedTo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = widget.session;
    final pr = s.prSet;
    final e1rm = s.estimated1Rm;
    final prev = widget.prevBestE1rm;
    final isRecord = e1rm != null && (prev == null || e1rm > prev + 1e-9);
    final missed =
        pr != null && pr.done && (pr.actualReps ?? 0) < pr.targetReps;
    final next = AppSettings.progress;
    final curTm = AppSettings.tm(s.lift);
    final volume = s.totalVolume;

    Widget row(String label, Widget value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(label,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: cs.onSurfaceVariant)),
              ),
              value,
            ],
          ),
        );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${s.lift.koName} 완료 🏆',
                  style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              if (pr != null && pr.done)
                row(
                  'PR',
                  Text('${formatKg(pr.weight)} × ${pr.actualReps}',
                      style: theme.textTheme.headlineSmall.num
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ),
              if (e1rm != null)
                row(
                  '추정 1RM',
                  Text(
                    '${formatKg(WendlerProgram.roundWeight(e1rm, 0.5))}kg'
                    '${isRecord ? (prev == null ? ' · 첫 기록' : ' ▲ 신기록') : ''}',
                    style: theme.textTheme.titleMedium.num?.copyWith(
                      color: isRecord ? cs.primary : null,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              row(
                '세트 · 볼륨',
                Text(
                  '${s.doneCount}/${s.sets.length} · '
                  '${volume >= 1000 ? '${(volume / 1000).toStringAsFixed(1)}t' : '${formatKg(volume)}kg'}',
                  style: theme.textTheme.titleSmall.num,
                ),
              ),
              if (missed) ...[
                const SizedBox(height: 8),
                Text(
                  '최소 반복 수(${pr.targetReps}회) 미달 · 이번 사이클 TM은 오르지 않아요. '
                  '크게 실패했다면 TM을 10% 낮춰 다시 쌓으세요.',
                  style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
                ),
                const SizedBox(height: 8),
                if (_reducedTo == null)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.trending_down),
                    onPressed: () async {
                      final v = await AppSettings.reduceTm(s.lift);
                      if (mounted) setState(() => _reducedTo = v);
                    },
                    label: Text(
                      'TM 10% 낮추기 (${formatKg(curTm)} → '
                      '${formatKg(WendlerProgram.reducedTm(curTm, AppSettings.roundStep))}kg)',
                    ),
                  )
                else
                  Text('TM을 ${formatKg(_reducedTo!)}kg으로 낮췄어요',
                      style: TextStyle(
                          color: cs.primary, fontWeight: FontWeight.w700)),
              ],
              if (widget.tmChanges != null) ...[
                const Divider(height: 28),
                Text('🎉 사이클 완료 · 종목별 TM',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: cs.primary)),
                const SizedBox(height: 4),
                for (final c in widget.tmChanges!)
                  row(
                    c.lift.koName,
                    Text(
                      c.decision == TmDecision.increase
                          ? '${formatKg(c.before)} → ${formatKg(c.after)}kg'
                          : '${formatKg(c.after)}kg ${c.decision.koLabel}',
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
              const SizedBox(height: 12),
              Text(
                '다음 · ${AppSettings.liftOrder[next.slot].koName} '
                '${WendlerProgram.weekNames[next.week]}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => BackupService.shareSession(s),
                    icon: const Icon(Icons.ios_share),
                    label: const Text('공유'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('확인'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
