/// Wendler 5/3/1 프로그램의 순수 계산 로직 (UI/저장소와 무관).
library;

enum Lift {
  squat('SQUAT', '스쿼트', 'SQUAT_RM', isLower: true),
  milPress('MILPRESS', '밀리터리 프레스', 'MILITARYPRESS_RM', isLower: false),
  deadlift('DEADLIFT', '데드리프트', 'DEADLIFT_RM', isLower: true),
  bench('BENCHPRESS', '벤치 프레스', 'BENCHPRESS_RM', isLower: false);

  const Lift(this.id, this.koName, this.rmKey, {required this.isLower});

  final String id;
  final String koName;
  final String rmKey;
  final bool isLower;

  static Lift fromId(String id) =>
      Lift.values.firstWhere((l) => l.id == id, orElse: () => Lift.squat);
}

enum SetKind {
  warmup('워밍업'),
  main('메인'),
  pr('PR'),
  joker('조커'),
  supplemental('보조'),
  deload('디로딩');

  const SetKind(this.koName);

  final String koName;

  static SetKind fromName(String name) =>
      SetKind.values.firstWhere((k) => k.name == name);
}

enum Supplemental {
  fsl('F.S.L', 'First Set Last'),
  ssl('S.S.L', 'Second Set Last'),
  bbb('B.B.B', 'Boring But Big'),
  ddd('D.D.D', 'D.D.D');

  const Supplemental(this.id, this.description);

  final String id;
  final String description;

  static Supplemental fromId(String id) => Supplemental.values
      .firstWhere((s) => s.id == id, orElse: () => Supplemental.fsl);
}

/// 처방된 한 세트 (TM 대비 비율, 반복수, 계산된 무게)
class PlannedSet {
  const PlannedSet({
    required this.kind,
    required this.kindIndex,
    required this.percent,
    required this.reps,
    required this.weight,
    this.amrap = false,
  });

  final SetKind kind;
  final int kindIndex; // 같은 종류 안에서 몇 번째 세트인지 (0부터)
  final double percent;
  final int reps;
  final double weight;
  final bool amrap;

  String get label =>
      kind == SetKind.pr ? 'PR 세트' : '${kind.koName} ${kindIndex + 1}세트';
}

class WendlerProgram {
  WendlerProgram._();

  static const int weeksPerCycle = 4;
  static const int deloadWeek = 3;

  static const List<String> weekNames = [
    '1주차 · 5s',
    '2주차 · 3s',
    '3주차 · 5/3/1',
    '4주차 · 디로딩',
  ];

  // [percent, reps]
  static const List<List<num>> _warmup = [
    [0.40, 5],
    [0.50, 5],
    [0.60, 3],
  ];

  static const List<List<List<num>>> _main = [
    [
      [0.65, 5],
      [0.75, 5],
    ],
    [
      [0.70, 3],
      [0.80, 3],
    ],
    [
      [0.75, 5],
      [0.85, 3],
    ],
  ];

  static const List<List<num>> _pr = [
    [0.85, 5],
    [0.90, 3],
    [0.95, 1],
  ];

  static const List<List<List<num>>> _joker = [
    [
      [0.95, 5],
      [1.05, 5],
      [1.10, 2],
    ],
    [
      [1.00, 3],
      [1.05, 3],
      [1.15, 1],
    ],
    [
      [1.05, 1],
      [1.15, 1],
      [1.20, 1],
    ],
  ];

  static const List<List<num>> _deload = [
    [0.40, 5],
    [0.50, 5],
    [0.60, 5],
  ];

  /// 보조 세트: [percent per week(0..2), reps, sets]
  static List<num> _supplementalSpec(Supplemental s, int week) {
    switch (s) {
      case Supplemental.fsl:
        return [_main[week][0][0], 5, 5]; // 첫 메인 세트 무게
      case Supplemental.ssl:
        return [_main[week][1][0], 5, 5]; // 두 번째 메인 세트 무게
      case Supplemental.bbb:
        return [0.50, 10, 5]; // 5 x 10 @ 50%
      case Supplemental.ddd:
        return [0.50, 5, 5];
    }
  }

  /// 가장 가까운 [step] 단위로 반올림
  static double roundWeight(double weight, double step) {
    if (step <= 0) return weight;
    final r = (weight / step).round() * step;
    return double.parse(r.toStringAsFixed(2));
  }

  /// [step] 단위로 내림 (부동소수 오차 보정)
  static double floorWeight(double weight, double step) {
    if (step <= 0) return weight;
    final r = (weight / step + 1e-9).floor() * step;
    return double.parse(r.toStringAsFixed(2));
  }

  /// 초기 TM: 1RM × 비율을 원판 단위로 **내림** (너무 무겁게 시작하지 않도록)
  static double initialTm(double oneRm, double tmPercent, double step) =>
      floorWeight(oneRm * tmPercent, step);

  /// [weight]로 몇 회를 하면 추정 1RM이 [best]를 넘는지 (최소 반복수). 30회 넘으면 null.
  static int? repsToBeat(double weight, double best) {
    if (weight <= 0) return null;
    for (var r = 1; r <= 30; r++) {
      if (estimated1Rm(weight, r) > best + 1e-9) return r;
    }
    return null;
  }

  /// PR 세트에서 크게 실패했을 때: TM을 10% 낮추고 원판 단위로 내림
  static double reducedTm(double tm, double step) =>
      floorWeight(tm * 0.9, step);

  /// 사이클 종료 시 종목별 TM 변경 판단.
  /// 이번 사이클 PR 세트 기록([results]: 목표/실제 반복수)이 모두 최소 반복수를
  /// 넘겼을 때만 증가. 하나라도 미달이면 유지, 기록이 없으면 유지.
  static TmDecision decideTmChange(List<({int target, int actual})> results) {
    if (results.isEmpty) return TmDecision.noData;
    return results.every((r) => r.actual >= r.target)
        ? TmDecision.increase
        : TmDecision.hold;
  }

  /// 사이클 종료 시 TM 증가량 (상체 2.5kg, 하체 5kg)
  static double tmIncrement(Lift lift) => lift.isLower ? 5.0 : 2.5;

  /// Epley 공식으로 추정 1RM
  static double estimated1Rm(double weight, int reps) {
    if (reps <= 0 || weight <= 0) return 0;
    if (reps == 1) return weight;
    return weight * (1 + reps / 30.0);
  }

  /// 한 세션(한 종목, 한 주차)의 전체 세트 목록
  static List<PlannedSet> buildSession({
    required double tm,
    required int week,
    required Supplemental supplemental,
    required double step,
  }) {
    final sets = <PlannedSet>[];

    PlannedSet make(SetKind kind, int idx, num pct, num reps,
            {bool amrap = false}) =>
        PlannedSet(
          kind: kind,
          kindIndex: idx,
          percent: pct.toDouble(),
          reps: reps.toInt(),
          weight: roundWeight(tm * pct, step),
          amrap: amrap,
        );

    if (week == deloadWeek) {
      for (var i = 0; i < _deload.length; i++) {
        sets.add(make(SetKind.deload, i, _deload[i][0], _deload[i][1]));
      }
      return sets;
    }

    for (var i = 0; i < _warmup.length; i++) {
      sets.add(make(SetKind.warmup, i, _warmup[i][0], _warmup[i][1]));
    }
    for (var i = 0; i < _main[week].length; i++) {
      sets.add(make(SetKind.main, i, _main[week][i][0], _main[week][i][1]));
    }
    sets.add(make(SetKind.pr, 0, _pr[week][0], _pr[week][1], amrap: true));
    for (var i = 0; i < _joker[week].length; i++) {
      sets.add(make(SetKind.joker, i, _joker[week][i][0], _joker[week][i][1]));
    }
    final spec = _supplementalSpec(supplemental, week);
    for (var i = 0; i < spec[2]; i++) {
      sets.add(make(SetKind.supplemental, i, spec[0], spec[1]));
    }
    return sets;
  }

  /// 한쪽에 꽂을 원판 목록 (탐욕법). 남는 무게가 있으면 [PlateResult.remainder]에 표시.
  static PlateResult platesPerSide(
    double total, {
    double bar = 20,
    List<double> plates = const [25, 20, 15, 10, 5, 2.5, 1.25],
  }) {
    var perSide = (total - bar) / 2;
    if (perSide <= 0) return const PlateResult([], 0);
    final result = <double>[];
    final sorted = [...plates]..sort((a, b) => b.compareTo(a));
    for (final p in sorted) {
      while (perSide + 1e-9 >= p) {
        result.add(p);
        perSide -= p;
      }
    }
    return PlateResult(result, double.parse(perSide.toStringAsFixed(2)));
  }
}

enum TmDecision {
  increase('증가'),
  hold('유지 · 최소 반복 미달'),
  noData('유지 · PR 기록 없음');

  const TmDecision(this.koLabel);

  final String koLabel;
}

/// 사이클 종료 시 한 종목의 TM 변경 결과
class TmChange {
  const TmChange(this.lift, this.decision, this.before, this.after);

  final Lift lift;
  final TmDecision decision;
  final double before;
  final double after;
}

class PlateResult {
  const PlateResult(this.plates, this.remainder);

  final List<double> plates;
  final double remainder;
}

/// 사이클/주차/세션 진행 상태
class Progress {
  const Progress({required this.cycle, required this.week, required this.slot});

  final int cycle; // 1부터
  final int week; // 0..3
  final int slot; // 0..3 (운동 순서상의 위치)

  /// 다음 세션으로 진행. 사이클이 넘어가면 [cycleCompleted]가 true.
  /// [weeksPerCycle]: 디로딩 사용 시 4, 사용하지 않으면 3.
  ({Progress next, bool cycleCompleted}) advance({
    int liftsPerWeek = 4,
    int weeksPerCycle = WendlerProgram.weeksPerCycle,
  }) {
    var s = slot + 1, w = week, c = cycle;
    var completed = false;
    if (s >= liftsPerWeek) {
      s = 0;
      w++;
      if (w >= weeksPerCycle) {
        w = 0;
        c++;
        completed = true;
      }
    }
    return (
      next: Progress(cycle: c, week: w, slot: s),
      cycleCompleted: completed
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Progress &&
      other.cycle == cycle &&
      other.week == week &&
      other.slot == slot;

  @override
  int get hashCode => Object.hash(cycle, week, slot);

  @override
  String toString() => 'Progress(c$cycle w$week s$slot)';
}

String formatKg(double w) => w == w.roundToDouble()
    ? w.toStringAsFixed(0)
    : w.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
