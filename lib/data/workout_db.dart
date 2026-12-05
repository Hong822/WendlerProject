import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/wendler.dart';

class SetRecord {
  SetRecord({
    this.id,
    required this.sessionId,
    required this.order,
    required this.kind,
    required this.kindIndex,
    required this.percent,
    required this.weight,
    required this.targetReps,
    required this.amrap,
    this.actualReps,
    this.done = false,
    this.doneAt,
  });

  int? id;
  int sessionId;
  final int order;
  final SetKind kind;
  final int kindIndex;
  final double percent;
  final double weight;
  final int targetReps;
  final bool amrap;
  int? actualReps;
  bool done;
  DateTime? doneAt;

  String get label =>
      kind == SetKind.pr ? 'PR 세트' : '${kind.koName} ${kindIndex + 1}세트';

  String get repsText => amrap ? '$targetReps+' : '$targetReps';

  factory SetRecord.fromPlanned(int sessionId, int order, PlannedSet s) =>
      SetRecord(
        sessionId: sessionId,
        order: order,
        kind: s.kind,
        kindIndex: s.kindIndex,
        percent: s.percent,
        weight: s.weight,
        targetReps: s.reps,
        amrap: s.amrap,
      );

  factory SetRecord.fromMap(Map<String, Object?> m) => SetRecord(
        id: m['id'] as int,
        sessionId: m['sessionId'] as int,
        order: m['ord'] as int,
        kind: SetKind.fromName(m['kind'] as String),
        kindIndex: m['kindIndex'] as int,
        percent: (m['percent'] as num).toDouble(),
        weight: (m['weight'] as num).toDouble(),
        targetReps: m['targetReps'] as int,
        amrap: (m['amrap'] as int) == 1,
        actualReps: m['actualReps'] as int?,
        done: (m['done'] as int) == 1,
        doneAt:
            m['doneAt'] == null ? null : DateTime.parse(m['doneAt'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'sessionId': sessionId,
        'ord': order,
        'kind': kind.name,
        'kindIndex': kindIndex,
        'percent': percent,
        'weight': weight,
        'targetReps': targetReps,
        'amrap': amrap ? 1 : 0,
        'actualReps': actualReps,
        'done': done ? 1 : 0,
        'doneAt': doneAt?.toIso8601String(),
      };
}

enum SessionStatus { active, done }

class SessionRecord {
  SessionRecord({
    this.id,
    required this.startedAt,
    this.finishedAt,
    required this.lift,
    required this.cycle,
    required this.week,
    required this.tm,
    required this.supplemental,
    required this.bodyweight,
    this.status = SessionStatus.active,
    this.currentIndex = 0,
    this.sets = const [],
    Set<int>? assistanceDone,
  }) : assistanceDone = assistanceDone ?? {};

  int? id;
  final DateTime startedAt;
  DateTime? finishedAt;
  final Lift lift;
  final int cycle;
  final int week;
  final double tm;
  final Supplemental supplemental;
  final double bodyweight;
  SessionStatus status;
  int currentIndex;
  List<SetRecord> sets;

  /// 체크한 보조 운동(Assistance) 항목 번호 (0 밀기, 1 당기기, 2 한 다리·코어)
  Set<int> assistanceDone;

  bool get isDeload => week == WendlerProgram.deloadWeek;

  SetRecord? get prSet {
    for (final s in sets) {
      if (s.kind == SetKind.pr) return s;
    }
    return null;
  }

  /// PR 세트 기반 추정 1RM (기록 없으면 null)
  double? get estimated1Rm {
    final pr = prSet;
    if (pr == null || !pr.done || (pr.actualReps ?? 0) <= 0) return null;
    return WendlerProgram.estimated1Rm(pr.weight, pr.actualReps!);
  }

  int get doneCount => sets.where((s) => s.done).length;

  double get totalVolume => sets
      .where((s) => s.done)
      .fold(0.0, (sum, s) => sum + s.weight * (s.actualReps ?? s.targetReps));

  factory SessionRecord.fromMap(Map<String, Object?> m) => SessionRecord(
        id: m['id'] as int,
        startedAt: DateTime.parse(m['startedAt'] as String),
        finishedAt: m['finishedAt'] == null
            ? null
            : DateTime.parse(m['finishedAt'] as String),
        lift: Lift.fromId(m['lift'] as String),
        cycle: m['cycle'] as int,
        week: m['week'] as int,
        tm: (m['tm'] as num).toDouble(),
        supplemental: Supplemental.fromId(m['supplemental'] as String),
        bodyweight: (m['bodyweight'] as num).toDouble(),
        status: SessionStatus.values.byName(m['status'] as String),
        currentIndex: m['currentIndex'] as int,
        assistanceDone: _parseIndices(m['assistance'] as String?),
      );

  static Set<int> _parseIndices(String? v) => v == null || v.isEmpty
      ? {}
      : v.split(',').map(int.tryParse).whereType<int>().toSet();

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'startedAt': startedAt.toIso8601String(),
        'finishedAt': finishedAt?.toIso8601String(),
        'lift': lift.id,
        'cycle': cycle,
        'week': week,
        'tm': tm,
        'supplemental': supplemental.id,
        'bodyweight': bodyweight,
        'status': status.name,
        'currentIndex': currentIndex,
        'assistance': (assistanceDone.toList()..sort()).join(','),
      };
}

/// 무게별 최고 반복 기록
typedef RepRecord = ({double weight, int reps, double e1rm, DateTime date});

/// PR(+) 세트와 조커 세트에서 무게별 최고 반복 수. 무거운 무게부터.
List<RepRecord> repRecords(Iterable<SessionRecord> sessions) {
  final best = <double, RepRecord>{};
  for (final s in sessions) {
    for (final set in s.sets) {
      if (!set.done || (set.kind != SetKind.pr && set.kind != SetKind.joker)) {
        continue;
      }
      final reps = set.actualReps ?? set.targetReps;
      if (reps <= 0) continue;
      final cur = best[set.weight];
      if (cur == null || reps > cur.reps) {
        best[set.weight] = (
          weight: set.weight,
          reps: reps,
          e1rm: WendlerProgram.estimated1Rm(set.weight, reps),
          date: s.startedAt,
        );
      }
    }
  }
  return best.values.toList()..sort((a, b) => b.weight.compareTo(a.weight));
}

class WorkoutDb {
  WorkoutDb._();

  static Database? _db;
  static const _fileName = 'Wendler531.db';
  static const _legacyFileName = 'WorkoutHistory.db';

  static Database get db {
    final d = _db;
    if (d == null) throw StateError('WorkoutDb.open()을 먼저 호출하세요');
    return d;
  }

  static Future<void> open({String? path}) async {
    if (_db != null) return;
    final dir = await getDatabasesPath();
    // 이전 버전 스키마(컬럼 고정형) DB는 호환되지 않으므로 제거
    await databaseFactory.deleteDatabase(p.join(dir, _legacyFileName));

    _db = await openDatabase(
      path ?? p.join(dir, _fileName),
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sessions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            startedAt TEXT NOT NULL,
            finishedAt TEXT,
            lift TEXT NOT NULL,
            cycle INTEGER NOT NULL,
            week INTEGER NOT NULL,
            tm REAL NOT NULL,
            supplemental TEXT NOT NULL,
            bodyweight REAL NOT NULL,
            status TEXT NOT NULL,
            currentIndex INTEGER NOT NULL DEFAULT 0,
            assistance TEXT
          )''');
        await db.execute('''
          CREATE TABLE sets(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sessionId INTEGER NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
            ord INTEGER NOT NULL,
            kind TEXT NOT NULL,
            kindIndex INTEGER NOT NULL,
            percent REAL NOT NULL,
            weight REAL NOT NULL,
            targetReps INTEGER NOT NULL,
            amrap INTEGER NOT NULL,
            actualReps INTEGER,
            done INTEGER NOT NULL DEFAULT 0,
            doneAt TEXT
          )''');
        await db.execute('CREATE INDEX idx_sets_session ON sets(sessionId)');
      },
      onUpgrade: (db, from, to) async {
        if (from < 2) {
          await db.execute('ALTER TABLE sessions ADD COLUMN assistance TEXT');
        }
      },
    );
  }

  static Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  static Future<SessionRecord> createSession({
    required Lift lift,
    required int cycle,
    required int week,
    required double tm,
    required Supplemental supplemental,
    required double bodyweight,
    required List<PlannedSet> planned,
  }) async {
    final session = SessionRecord(
      startedAt: DateTime.now(),
      lift: lift,
      cycle: cycle,
      week: week,
      tm: tm,
      supplemental: supplemental,
      bodyweight: bodyweight,
    );
    await db.transaction((txn) async {
      session.id = await txn.insert('sessions', session.toMap());
      final sets = <SetRecord>[];
      for (var i = 0; i < planned.length; i++) {
        final s = SetRecord.fromPlanned(session.id!, i, planned[i]);
        s.id = await txn.insert('sets', s.toMap());
        sets.add(s);
      }
      session.sets = sets;
    });
    return session;
  }

  static Future<List<SetRecord>> _setsOf(DatabaseExecutor ex, int id) async {
    final rows = await ex.query('sets',
        where: 'sessionId = ?', whereArgs: [id], orderBy: 'ord');
    return rows.map(SetRecord.fromMap).toList();
  }

  static Future<SessionRecord?> getSession(int id) async {
    final rows = await db.query('sessions', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    final s = SessionRecord.fromMap(rows.first);
    s.sets = await _setsOf(db, id);
    return s;
  }

  static Future<SessionRecord?> getActiveSession() async {
    final rows = await db.query('sessions',
        where: 'status = ?',
        whereArgs: [SessionStatus.active.name],
        orderBy: 'id DESC',
        limit: 1);
    if (rows.isEmpty) return null;
    final s = SessionRecord.fromMap(rows.first);
    s.sets = await _setsOf(db, s.id!);
    return s;
  }

  /// 완료된 세션 목록 (최신순, 세트 포함)
  static Future<List<SessionRecord>> listFinishedSessions({Lift? lift}) async {
    final rows = await db.query(
      'sessions',
      where: lift == null ? 'status = ?' : 'status = ? AND lift = ?',
      whereArgs: [SessionStatus.done.name, if (lift != null) lift.id],
      orderBy: 'startedAt DESC, id DESC',
    );
    final sessions = rows.map(SessionRecord.fromMap).toList();
    if (sessions.isEmpty) return sessions;
    final setRows = await db.query('sets', orderBy: 'sessionId, ord');
    final byId = <int, List<SetRecord>>{};
    for (final r in setRows) {
      final s = SetRecord.fromMap(r);
      byId.putIfAbsent(s.sessionId, () => []).add(s);
    }
    for (final s in sessions) {
      s.sets = byId[s.id] ?? [];
    }
    return sessions;
  }

  /// 해당 사이클에 완료된 세션들의 PR 세트 결과 (종목별)
  static Future<Map<Lift, List<({int target, int actual})>>> prResultsForCycle(
      int cycle) async {
    final rows = await db.rawQuery('''
      SELECT s.lift AS lift, st.targetReps AS target, st.actualReps AS actual
      FROM sets st JOIN sessions s ON st.sessionId = s.id
      WHERE s.cycle = ? AND s.status = ? AND st.kind = ?
        AND st.done = 1 AND st.actualReps IS NOT NULL
    ''', [cycle, SessionStatus.done.name, SetKind.pr.name]);
    final result = <Lift, List<({int target, int actual})>>{};
    for (final r in rows) {
      result
          .putIfAbsent(Lift.fromId(r['lift'] as String), () => [])
          .add((target: r['target'] as int, actual: r['actual'] as int));
    }
    return result;
  }

  /// 같은 종목·같은 주차의 가장 최근(이번 사이클 이전) PR 세트 기록
  static Future<SetRecord?> lastPr(Lift lift, int week,
      {required int beforeCycle}) async {
    final rows = await db.rawQuery('''
      SELECT st.* FROM sets st JOIN sessions s ON st.sessionId = s.id
      WHERE s.lift = ? AND s.week = ? AND s.cycle < ? AND s.status = ?
        AND st.kind = ? AND st.done = 1 AND st.actualReps IS NOT NULL
      ORDER BY s.cycle DESC, s.startedAt DESC LIMIT 1
    ''',
        [lift.id, week, beforeCycle, SessionStatus.done.name, SetKind.pr.name]);
    return rows.isEmpty ? null : SetRecord.fromMap(rows.first);
  }

  /// 종목의 최고 추정 1RM (PR 세트 기준). 기록 없으면 null.
  static Future<double?> bestE1rm(Lift lift) async {
    final rows = await db.rawQuery('''
      SELECT st.weight AS w, st.actualReps AS r
      FROM sets st JOIN sessions s ON st.sessionId = s.id
      WHERE s.lift = ? AND s.status = ? AND st.kind = ?
        AND st.done = 1 AND st.actualReps > 0
    ''', [lift.id, SessionStatus.done.name, SetKind.pr.name]);
    double? best;
    for (final r in rows) {
      final e = WendlerProgram.estimated1Rm(
          (r['w'] as num).toDouble(), r['r'] as int);
      if (best == null || e > best) best = e;
    }
    return best;
  }

  /// 백업용: 전체 테이블 원본 행
  static Future<Map<String, List<Map<String, Object?>>>> dumpAll() async => {
        'sessions': await db.query('sessions', orderBy: 'id'),
        'sets': await db.query('sets', orderBy: 'id'),
      };

  /// 백업 복원: 기존 기록을 모두 지우고 [sessions]/[sets] 행으로 교체
  static Future<void> restoreAll(List<Map<String, Object?>> sessions,
      List<Map<String, Object?>> sets) async {
    await db.transaction((txn) async {
      await txn.delete('sets');
      await txn.delete('sessions');
      for (final r in sessions) {
        await txn.insert('sessions', r);
      }
      for (final r in sets) {
        await txn.insert('sets', r);
      }
    });
  }

  static Future<void> updateSet(SetRecord s) =>
      db.update('sets', s.toMap(), where: 'id = ?', whereArgs: [s.id]);

  static Future<void> updateSession(SessionRecord s) =>
      db.update('sessions', s.toMap(), where: 'id = ?', whereArgs: [s.id]);

  /// 세션의 모든 세트를 미완료로 되돌리고 처음부터
  static Future<void> restartSession(SessionRecord s) async {
    await db.transaction((txn) async {
      await txn.update('sets', {'done': 0, 'actualReps': null, 'doneAt': null},
          where: 'sessionId = ?', whereArgs: [s.id]);
      await txn.update('sessions', {'currentIndex': 0},
          where: 'id = ?', whereArgs: [s.id]);
    });
  }

  static Future<void> deleteSession(int id) async {
    await db.transaction((txn) async {
      await txn.delete('sets', where: 'sessionId = ?', whereArgs: [id]);
      await txn.delete('sessions', where: 'id = ?', whereArgs: [id]);
    });
  }

  static Future<void> clearAll() async {
    await db.transaction((txn) async {
      await txn.delete('sets');
      await txn.delete('sessions');
    });
  }
}
