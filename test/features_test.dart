import 'dart:io';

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

  group('종목별 보조 세트', () {
    test('설정이 없으면 기본값, 종목별로 바꾸면 그 종목만', () async {
      expect(AppSettings.supplementalFor(Lift.bench), Supplemental.bbb);
      await AppSettings.setSupplementalFor(Lift.bench, Supplemental.fsl);
      expect(AppSettings.supplementalFor(Lift.bench), Supplemental.fsl);
      expect(AppSettings.supplementalFor(Lift.squat), Supplemental.bbb);
      // 전체 변경은 종목별 설정을 덮어씀
      await AppSettings.setSupplemental(Supplemental.ssl);
      for (final l in Lift.values) {
        expect(AppSettings.supplementalFor(l), Supplemental.ssl);
      }
    });
  });

  group('보조 운동 체크리스트', () {
    test('운동 이름 변경, 빈 값이면 기본값', () async {
      await AppSettings.setAssistanceName(0, ' 벤치 딥스 ');
      expect(AppSettings.assistanceNames[0], '벤치 딥스');
      await AppSettings.setAssistanceName(0, '');
      expect(AppSettings.assistanceNames[0], '딥스, 푸시업');
    });

    test('체크 항목 저장·불러오기, 백업 복원에도 유지', () async {
      final s = await logSession(Lift.squat, cycle: 1, week: 0, prReps: 6);
      s.assistanceDone.addAll({2, 0});
      await WorkoutDb.updateSession(s);
      expect((await WorkoutDb.getSession(s.id!))!.assistanceDone, {0, 2});

      final json = await BackupService.buildBackupJson();
      await WorkoutDb.clearAll();
      await BackupService.restore(json);
      expect((await WorkoutDb.getSession(s.id!))!.assistanceDone, {0, 2});
    });

    test('v1 DB(assistance 컬럼 없음)를 열면 컬럼 추가', () async {
      await WorkoutDb.close();
      final path = '${Directory.systemTemp.createTempSync('w531').path}/v1.db';
      final old = await databaseFactory.openDatabase(path,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, _) async {
              await db.execute('''CREATE TABLE sessions(
                id INTEGER PRIMARY KEY AUTOINCREMENT, startedAt TEXT NOT NULL,
                finishedAt TEXT, lift TEXT NOT NULL, cycle INTEGER NOT NULL,
                week INTEGER NOT NULL, tm REAL NOT NULL,
                supplemental TEXT NOT NULL, bodyweight REAL NOT NULL,
                status TEXT NOT NULL, currentIndex INTEGER NOT NULL DEFAULT 0)''');
              await db.execute('''CREATE TABLE sets(
                id INTEGER PRIMARY KEY AUTOINCREMENT, sessionId INTEGER NOT NULL,
                ord INTEGER NOT NULL, kind TEXT NOT NULL,
                kindIndex INTEGER NOT NULL, percent REAL NOT NULL,
                weight REAL NOT NULL, targetReps INTEGER NOT NULL,
                amrap INTEGER NOT NULL, actualReps INTEGER,
                done INTEGER NOT NULL DEFAULT 0, doneAt TEXT)''');
              await db.insert('sessions', {
                'startedAt': DateTime(2026).toIso8601String(),
                'lift': 'SQUAT', 'cycle': 1, 'week': 0, 'tm': 100,
                'supplemental': 'B.B.B', 'bodyweight': 70, 'status': 'done',
              });
            },
          ));
      await old.close();

      await WorkoutDb.open(path: path);
      final s = await WorkoutDb.getSession(1);
      expect(s!.assistanceDone, isEmpty);
      s.assistanceDone.add(1);
      await WorkoutDb.updateSession(s);
      expect((await WorkoutDb.getSession(1))!.assistanceDone, {1});
    });
  });

  test('무게별 최고 반복: 같은 무게는 최고 반복만, 무거운 무게부터', () async {
    await logSession(Lift.squat, cycle: 1, week: 0, prReps: 8); // 85kg
    await logSession(Lift.squat, cycle: 2, week: 0, prReps: 10); // 85kg
    await logSession(Lift.squat, cycle: 2, week: 1, prReps: 6); // 90kg
    final recs = repRecords(await WorkoutDb.listFinishedSessions());
    expect(recs.map((r) => (r.weight, r.reps)), [(90.0, 6), (85.0, 10)]);
    expect(recs.last.e1rm, closeTo(113.3, 0.1));
  });
}
