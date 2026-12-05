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

    test('초기 TM은 원판 단위로 내림 (밀프 60 × 0.9 = 54 → 52.5)', () {
      expect(AppSettings.tm(Lift.milPress), 52.5);
    });

    group('사이클 종료 시 TM', () {
      setUp(() async {
        await WorkoutDb.close();
        await WorkoutDb.open(path: inMemoryDatabasePath);
        await AppSettings.completeSetup();
      });

      /// 지정한 사이클·종목·주차의 완료된 세션을 PR 반복수와 함께 기록
      Future<void> logPr(Lift lift, int week, int actual) async {
        final s = await WorkoutDb.createSession(
          lift: lift,
          cycle: 1,
          week: week,
          tm: AppSettings.tm(lift),
          supplemental: Supplemental.fsl,
          bodyweight: 70,
          planned: WendlerProgram.buildSession(
              tm: AppSettings.tm(lift),
              week: week,
              supplemental: Supplemental.fsl,
              step: 2.5),
        );
        final pr = s.sets.firstWhere((e) => e.kind == SetKind.pr)
          ..done = true
          ..actualReps = actual;
        await WorkoutDb.updateSet(pr);
        s.status = SessionStatus.done;
        await WorkoutDb.updateSession(s);
      }

      test('최소 반복을 넘긴 종목만 증가, 미달·기록 없음은 유지', () async {
        // 스쿼트: 3주 모두 최소 반복 달성 → +5
        await logPr(Lift.squat, 0, 7);
        await logPr(Lift.squat, 1, 5);
        await logPr(Lift.squat, 2, 2);
        // 벤치: 3주차 1+ 에서 0회 → 유지
        await logPr(Lift.bench, 0, 6);
        await logPr(Lift.bench, 2, 0);
        // 데드: 2주차만 달성 → +5
        await logPr(Lift.deadlift, 1, 4);
        // 밀프: 기록 없음 → 유지

        await AppSettings.setProgress(
            const Progress(cycle: 1, week: 3, slot: 3));
        final changes = await AppSettings.advanceProgress();

        expect(changes, isNotNull);
        expect(
            AppSettings.progress, const Progress(cycle: 2, week: 0, slot: 0));
        final byLift = {for (final c in changes!) c.lift: c};
        expect(byLift[Lift.squat]!.decision, TmDecision.increase);
        expect(AppSettings.tm(Lift.squat), 130);
        expect(byLift[Lift.bench]!.decision, TmDecision.hold);
        expect(AppSettings.tm(Lift.bench), 90);
        expect(byLift[Lift.deadlift]!.decision, TmDecision.increase);
        expect(AppSettings.tm(Lift.deadlift), 165); // 162 → 160 (내림) + 5
        expect(byLift[Lift.milPress]!.decision, TmDecision.noData);
        expect(AppSettings.tm(Lift.milPress), 52.5);
      });

      test('사이클 중간에는 TM 변화 없음', () async {
        await AppSettings.setProgress(
            const Progress(cycle: 1, week: 1, slot: 3));
        expect(await AppSettings.advanceProgress(), isNull);
        expect(AppSettings.tm(Lift.squat), 125);
      });

      test('reduceTm: 10% 낮추고 원판 단위로 내림', () async {
        expect(await AppSettings.reduceTm(Lift.squat), 112.5); // 125*0.9=112.5
        expect(await AppSettings.reduceTm(Lift.squat), 100); // 101.25 → 100
      });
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
