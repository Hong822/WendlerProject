import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wendler_fitness/core/wendler.dart';
import 'package:wendler_fitness/data/app_settings.dart';
import 'package:wendler_fitness/data/workout_db.dart';
import 'package:wendler_fitness/services/backup_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'SEX': 'male',
      'WEIGHT': '70',
      'SQUAT_RM': '140',
      'MILITARYPRESS_RM': '60',
      'DEADLIFT_RM': '180',
      'BENCHPRESS_RM': '100',
      'ROUTINEORDER': ['SQUAT', 'BENCHPRESS', 'DEADLIFT', 'MILPRESS'],
      'WORKOUTPROGRAM': 'B.B.B',
    });
    await AppSettings.init();
    await AppSettings.completeSetup();
    await WorkoutDb.close();
    await WorkoutDb.open(path: inMemoryDatabasePath);
  });

  Future<SessionRecord> logSession(Lift lift,
      {required int cycle, required int week, required int prReps}) async {
    final s = await WorkoutDb.createSession(
      lift: lift,
      cycle: cycle,
      week: week,
      tm: 100,
      supplemental: Supplemental.bbb,
      bodyweight: 70,
      planned: WendlerProgram.buildSession(
          tm: 100, week: week, supplemental: Supplemental.bbb, step: 2.5),
    );
    for (final set in s.sets) {
      if (set.kind == SetKind.joker) continue;
      set
        ..done = true
        ..actualReps = set.kind == SetKind.pr ? prReps : set.targetReps;
      await WorkoutDb.updateSet(set);
    }
    s.status = SessionStatus.done;
    await WorkoutDb.updateSession(s);
    return (await WorkoutDb.getSession(s.id!))!;
  }

  group('디로딩 주 선택', () {
    test('끄면 3주차가 끝나면 사이클 종료', () async {
      await AppSettings.setUseDeload(false);
      expect(AppSettings.weeksPerCycle, 3);
      await AppSettings.setProgress(const Progress(cycle: 1, week: 2, slot: 3));
      final changes = await AppSettings.advanceProgress();
      expect(changes, isNotNull);
      expect(AppSettings.progress, const Progress(cycle: 2, week: 0, slot: 0));
    });

    test('켜면(기본) 3주차 다음은 디로딩 주', () async {
      await AppSettings.setProgress(const Progress(cycle: 1, week: 2, slot: 3));
      expect(await AppSettings.advanceProgress(), isNull);
      expect(AppSettings.progress.week, 3);
    });
  });

  group('지난 기록 비교', () {
    test('lastPr: 이전 사이클 같은 주차의 최근 PR', () async {
      await logSession(Lift.squat, cycle: 1, week: 0, prReps: 8);
      await logSession(Lift.squat, cycle: 2, week: 0, prReps: 10);
      final last = await WorkoutDb.lastPr(Lift.squat, 0, beforeCycle: 3);
      expect(last!.actualReps, 10);
      final older = await WorkoutDb.lastPr(Lift.squat, 0, beforeCycle: 2);
      expect(older!.actualReps, 8);
      expect(await WorkoutDb.lastPr(Lift.bench, 0, beforeCycle: 3), isNull);
    });

    test('bestE1rm와 repsToBeat', () async {
      await logSession(Lift.squat, cycle: 1, week: 0, prReps: 8); // 85kg × 8
      final best = await WorkoutDb.bestE1rm(Lift.squat);
      expect(best, closeTo(85 * (1 + 8 / 30), 0.01)); // 107.67
      // 같은 85kg라면 9회부터 신기록
      expect(WendlerProgram.repsToBeat(85, best!), 9);
      // 더 무거운 무게면 더 적은 횟수
      expect(WendlerProgram.repsToBeat(97.5, best), 4); // 97.5×4 = 110.5
    });
  });

  group('백업', () {
    test('내보낸 JSON을 검증하고 복원하면 설정·기록이 그대로', () async {
      await logSession(Lift.squat, cycle: 1, week: 0, prReps: 8);
      await AppSettings.setTm(Lift.bench, 97.5);
      final json = await BackupService.buildBackupJson();
      expect(BackupService.validate(json), isNull);

      // 데이터 변경 후 복원
      await WorkoutDb.clearAll();
      await AppSettings.setTm(Lift.bench, 50);
      await AppSettings.setSupplemental(Supplemental.fsl);
      await BackupService.restore(json);

      expect(AppSettings.tm(Lift.bench), 97.5);
      expect(AppSettings.supplemental, Supplemental.bbb);
      expect(AppSettings.isSetupDone, isTrue);
      final list = await WorkoutDb.listFinishedSessions();
      expect(list.single.prSet!.actualReps, 8);
    });

    test('잘못된 파일은 거부', () {
      expect(BackupService.validate('not json'), isNotNull);
      expect(BackupService.validate('{"app":"other"}'), isNotNull);
      expect(BackupService.validate('{"app":"wendler531","version":1}'),
          isNotNull);
    });

    test('기록 텍스트', () async {
      final s = await logSession(Lift.squat, cycle: 1, week: 0, prReps: 8);
      final text = BackupService.sessionText(s);
      expect(text, contains('Squat 65x5, 75x5, 85x8'));
      expect(text, contains('B.B.B 50x10x5'));
      expect(text, contains('e1RM 107.5'));
    });
  });
}
