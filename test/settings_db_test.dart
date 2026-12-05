import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wendler_fitness/core/wendler.dart';
import 'package:wendler_fitness/data/app_settings.dart';
import 'package:wendler_fitness/data/workout_db.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('AppSettings', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'SEX': 'male',
        'WEIGHT': '70',
        'SQUAT_RM': '140',
        'MILITARYPRESS_RM': '60',
        'DEADLIFT_RM': '180',
        'BENCHPRESS_RM': '100',
        'ROUTINEORDER': ['BENCHPRESS', 'SQUAT', 'MILPRESS', 'DEADLIFT'],
        'WORKOUTPROGRAM': 'F.S.L',
      });
      await AppSettings.init();
    });

    test('기존 온보딩 키를 읽고 TM을 1RM의 90%로 계산', () {
      expect(AppSettings.isSetupDone, isTrue);
      expect(AppSettings.tm(Lift.squat), 125); // 126 -> 125
      expect(AppSettings.tm(Lift.bench), 90);
      expect(AppSettings.liftOrder.first, Lift.bench);
    });

    test('사이클 완료 시 TM 증가 (상체 2.5 / 하체 5)', () async {
      await AppSettings.completeSetup();
      await AppSettings.setProgress(const Progress(cycle: 1, week: 3, slot: 3));
      final done = await AppSettings.advanceProgress();
      expect(done, isTrue);
      expect(AppSettings.progress, const Progress(cycle: 2, week: 0, slot: 0));
      expect(AppSettings.tm(Lift.squat), 130);
      expect(AppSettings.tm(Lift.bench), 92.5);
      expect(AppSettings.tm(Lift.milPress), 57.5); // 54 -> 55, +2.5
    });
  });

  group('WorkoutDb', () {
    setUp(() async {
      await WorkoutDb.close();
      await WorkoutDb.open(path: inMemoryDatabasePath);
    });

    test('세션 생성 → 세트 완료 → 종료 → 목록 조회', () async {
      final planned = WendlerProgram.buildSession(
          tm: 100, week: 0, supplemental: Supplemental.bbb, step: 2.5);
      final s = await WorkoutDb.createSession(
        lift: Lift.squat,
        cycle: 1,
        week: 0,
        tm: 100,
        supplemental: Supplemental.bbb,
        bodyweight: 70,
        planned: planned,
      );
      expect((await WorkoutDb.getActiveSession())!.id, s.id);

      final pr = s.sets.firstWhere((e) => e.kind == SetKind.pr);
      pr
        ..done = true
        ..actualReps = 8;
      await WorkoutDb.updateSet(pr);
      s.status = SessionStatus.done;
      await WorkoutDb.updateSession(s);

      expect(await WorkoutDb.getActiveSession(), isNull);
      final list = await WorkoutDb.listFinishedSessions();
      expect(list.length, 1);
      expect(list.first.sets.length, planned.length);
      expect(list.first.estimated1Rm, closeTo(85 * (1 + 8 / 30), 0.01));
    });

    test('restartSession은 세트 기록을 초기화', () async {
      final s = await WorkoutDb.createSession(
        lift: Lift.bench,
        cycle: 1,
        week: 3,
        tm: 80,
        supplemental: Supplemental.fsl,
        bodyweight: 70,
        planned: WendlerProgram.buildSession(
            tm: 80, week: 3, supplemental: Supplemental.fsl, step: 2.5),
      );
      s.sets.first.done = true;
      await WorkoutDb.updateSet(s.sets.first);
      await WorkoutDb.restartSession(s);
      final reloaded = await WorkoutDb.getSession(s.id!);
      expect(reloaded!.doneCount, 0);

      await WorkoutDb.deleteSession(s.id!);
      expect(await WorkoutDb.getSession(s.id!), isNull);
    });
  });
}
