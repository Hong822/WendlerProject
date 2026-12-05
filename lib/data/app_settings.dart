import 'package:shared_preferences/shared_preferences.dart';

import '../core/wendler.dart';
import 'workout_db.dart';

/// 사용자 설정과 프로그램 진행 상태 (SharedPreferences 기반).
///
/// 온보딩 화면이 사용하는 기존 문자열 키(SEX, WEIGHT, *_RM, WORKOUTPROGRAM,
/// ROUTINEORDER)를 그대로 읽는다.
class AppSettings {
  AppSettings._();

  static late SharedPreferences _p;

  static Future<void> init() async {
    _p = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs => _p;

  // ---- keys
  static const _kSex = 'SEX';
  static const _kWeight = 'WEIGHT';
  static const _kProgram = 'WORKOUTPROGRAM';
  static const _kOrder = 'ROUTINEORDER';
  static const _kSetupDone = 'SETUP_DONE';
  static const _kTmPercent = 'TM_PERCENT';
  static const _kRoundStep = 'ROUND_STEP';
  static const _kCycle = 'PROGRESS_CYCLE';
  static const _kWeek = 'PROGRESS_WEEK';
  static const _kSlot = 'PROGRESS_SLOT';
  static const _kRestSec = 'REST_SECONDS';
  static const _kRestState = 'REST_STATE';
  static const _kBarWeight = 'BAR_WEIGHT';
  static const _kUseDeload = 'USE_DELOAD';
  static const _kUseAssist = 'USE_ASSISTANCE';
  static const _kAssistNames = 'ASSISTANCE_NAMES';
  static String _tmKey(Lift l) => 'TM_${l.id}';

  static double _parseDouble(String? s, double def) =>
      double.tryParse((s ?? '').trim()) ?? def;

  // ---- setup
  static bool get isSetupDone =>
      _p.getBool(_kSetupDone) ??
      ((_p.getString(_kSex) ?? '').isNotEmpty &&
          liftOrderRaw.length == 4 &&
          _p.getString(_kProgram) != null);

  /// 온보딩 완료 시 호출: 진행 상태 초기화, TM을 1RM 기준으로 재계산
  static Future<void> completeSetup() async {
    for (final l in Lift.values) {
      await _p.remove(_tmKey(l));
    }
    await setProgress(const Progress(cycle: 1, week: 0, slot: 0));
    await _p.setBool(_kSetupDone, true);
  }

  static Future<void> resetAll() async {
    await _p.clear();
  }

  // ---- profile
  static String get sex => _p.getString(_kSex) ?? '';
  static Future<void> setSex(String v) => _p.setString(_kSex, v);

  static double get bodyweight => _parseDouble(_p.getString(_kWeight), 0);
  static Future<void> setBodyweight(double v) =>
      _p.setString(_kWeight, formatKg(v));

  // ---- lifts
  static double oneRm(Lift l) => _parseDouble(_p.getString(l.rmKey), 0);
  static Future<void> setOneRm(Lift l, double v) =>
      _p.setString(l.rmKey, formatKg(v));

  static double tm(Lift l) {
    final stored = _p.getDouble(_tmKey(l));
    if (stored != null) return stored;
    return WendlerProgram.initialTm(oneRm(l), tmPercent, roundStep);
  }

  static Future<void> setTm(Lift l, double v) => _p.setDouble(_tmKey(l), v);

  static double get tmPercent => _p.getDouble(_kTmPercent) ?? 0.9;
  static Future<void> setTmPercent(double v) => _p.setDouble(_kTmPercent, v);

  static double get roundStep => _p.getDouble(_kRoundStep) ?? 2.5;
  static Future<void> setRoundStep(double v) => _p.setDouble(_kRoundStep, v);

  // ---- program
  /// 기본 보조 세트 (종목별 설정이 없을 때)
  static Supplemental get supplemental =>
      Supplemental.fromId(_p.getString(_kProgram) ?? 'F.S.L');

  /// 모든 종목을 [s]로 (종목별 설정 초기화)
  static Future<void> setSupplemental(Supplemental s) async {
    await _p.setString(_kProgram, s.id);
    for (final l in Lift.values) {
      await _p.remove(_suppKey(l));
    }
  }

  static String _suppKey(Lift l) => 'PROGRAM_${l.id}';

  /// 종목별 보조 세트
  static Supplemental supplementalFor(Lift l) {
    final id = _p.getString(_suppKey(l));
    return id == null ? supplemental : Supplemental.fromId(id);
  }

  static Future<void> setSupplementalFor(Lift l, Supplemental s) =>
      _p.setString(_suppKey(l), s.id);

  static List<String> get liftOrderRaw => _p.getStringList(_kOrder) ?? [];

  static List<Lift> get liftOrder {
    final raw = liftOrderRaw.map(Lift.fromId).toSet().toList();
    for (final l in Lift.values) {
      if (!raw.contains(l)) raw.add(l);
    }
    return raw;
  }

  static Future<void> setLiftOrder(List<Lift> order) =>
      _p.setStringList(_kOrder, order.map((l) => l.id).toList());

  // ---- progress
  static Progress get progress => Progress(
        cycle: _p.getInt(_kCycle) ?? 1,
        week: (_p.getInt(_kWeek) ?? 0).clamp(0, 3),
        slot: (_p.getInt(_kSlot) ?? 0).clamp(0, 3),
      );

  static Future<void> setProgress(Progress p) async {
    await _p.setInt(_kCycle, p.cycle < 1 ? 1 : p.cycle);
    await _p.setInt(_kWeek, p.week.clamp(0, 3));
    await _p.setInt(_kSlot, p.slot.clamp(0, 3));
  }

  static Lift get currentLift => liftOrder[progress.slot];

  /// 세션 완료 처리: 다음 세션으로 진행.
  /// 사이클이 끝나면 종목별로 이번 사이클 PR 세트 결과를 보고 TM을 올리거나 유지하고,
  /// 그 결과를 반환한다. 사이클이 끝나지 않았으면 null.
  static Future<List<TmChange>?> advanceProgress() async {
    final cur = progress;
    final r = cur.advance(weeksPerCycle: weeksPerCycle);
    List<TmChange>? changes;
    if (r.cycleCompleted) {
      final results = await WorkoutDb.prResultsForCycle(cur.cycle);
      changes = [];
      for (final l in liftOrder) {
        final before = tm(l);
        final decision = WendlerProgram.decideTmChange(results[l] ?? const []);
        final after = decision == TmDecision.increase
            ? before + WendlerProgram.tmIncrement(l)
            : before;
        await setTm(l, after);
        changes.add(TmChange(l, decision, before, after));
      }
    }
    await setProgress(r.next);
    return changes;
  }

  /// PR 세트에서 크게 실패했을 때 TM 10% 감량. 바뀐 TM 반환.
  static Future<double> reduceTm(Lift l) async {
    final v = WendlerProgram.reducedTm(tm(l), roundStep);
    await setTm(l, v);
    return v;
  }

  // ---- deload
  /// 4주차 디로딩 사용 여부. 끄면 3주 웨이브로 사이클이 끝난다.
  static bool get useDeload => _p.getBool(_kUseDeload) ?? true;
  static Future<void> setUseDeload(bool v) => _p.setBool(_kUseDeload, v);
  static int get weeksPerCycle => useDeload ? 4 : 3;

  // ---- assistance (마무리 보조 운동 체크리스트)
  static const assistanceCategories = ['밀기', '당기기', '한 다리 · 코어'];
  static const _assistDefaults = ['딥스, 푸시업', '턱걸이, 로우', '런지, 행잉 레그레이즈'];

  static bool get useAssistance => _p.getBool(_kUseAssist) ?? true;
  static Future<void> setUseAssistance(bool v) => _p.setBool(_kUseAssist, v);

  /// 분류별로 내가 하는 운동 이름
  static List<String> get assistanceNames {
    final v = _p.getStringList(_kAssistNames);
    return v != null && v.length == assistanceCategories.length
        ? v
        : _assistDefaults;
  }

  static Future<void> setAssistanceName(int i, String name) {
    final list = [...assistanceNames];
    list[i] = name.trim().isEmpty ? _assistDefaults[i] : name.trim();
    return _p.setStringList(_kAssistNames, list);
  }

  // ---- training
  static int get restSeconds => _p.getInt(_kRestSec) ?? 120;
  static Future<void> setRestSeconds(int v) => _p.setInt(_kRestSec, v);

  static double get barWeight => _p.getDouble(_kBarWeight) ?? 20;
  static Future<void> setBarWeight(double v) => _p.setDouble(_kBarWeight, v);

  // ---- 진행 중인 휴식 (앱이 종료돼도 복원)
  static Future<void> saveRest(int sessionId, DateTime end, int total) =>
      _p.setString(
          _kRestState, '$sessionId|${end.millisecondsSinceEpoch}|$total');

  /// [sessionId]의 휴식이 아직 끝나지 않았으면 (종료 시각, 전체 초)
  static ({DateTime end, int total})? loadRest(int sessionId) {
    final parts = _p.getString(_kRestState)?.split('|');
    if (parts == null || parts.length != 3) return null;
    if (int.tryParse(parts[0]) != sessionId) return null;
    final ms = int.tryParse(parts[1]);
    final total = int.tryParse(parts[2]);
    if (ms == null || total == null) return null;
    final end = DateTime.fromMillisecondsSinceEpoch(ms);
    if (!end.isAfter(DateTime.now())) return null;
    return (end: end, total: total);
  }

  static Future<void> clearRest() => _p.remove(_kRestState);
}
