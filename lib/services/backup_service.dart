import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/wendler.dart';
import '../data/app_settings.dart';
import '../data/workout_db.dart';

/// 기록 백업(JSON) 내보내기·가져오기와 운동 기록 텍스트 공유
class BackupService {
  BackupService._();

  static const _app = 'wendler531';
  static const _version = 1;

  // ------------------------------------------------------------ JSON 백업
  /// 설정 + 전체 기록을 JSON 문자열로
  static Future<String> buildBackupJson() async {
    final prefs = AppSettings.prefs;
    final prefMap = <String, Object?>{};
    for (final k in prefs.getKeys()) {
      final v = prefs.get(k);
      prefMap[k] = switch (v) {
        bool b => {'t': 'b', 'v': b},
        int i => {'t': 'i', 'v': i},
        double d => {'t': 'd', 'v': d},
        String s => {'t': 's', 'v': s},
        List l => {'t': 'l', 'v': l.cast<String>()},
        _ => null,
      };
    }
    prefMap.removeWhere((_, v) => v == null);
    final dump = await WorkoutDb.dumpAll();
    return const JsonEncoder.withIndent(' ').convert({
      'app': _app,
      'version': _version,
      'exportedAt': DateTime.now().toIso8601String(),
      'prefs': prefMap,
      ...dump,
    });
  }

  /// JSON 파일을 만들어 공유 시트로 내보내기 (드라이브·메일 등에 저장)
  static Future<void> exportBackup() async {
    final json = await buildBackupJson();
    final dir = await getTemporaryDirectory();
    final name =
        'wendler531_backup_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.json';
    final file = File(p.join(dir.path, name));
    await file.writeAsString(json);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'application/json')],
      subject: '5/3/1 기록 백업',
    ));
  }

  /// 파일 선택 → 내용 반환 (취소 시 null)
  static Future<String?> pickBackupFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (files.isEmpty) return null;
    return utf8.decode(await files.first.readAsBytes());
  }

  /// 백업 내용 검증. 문제가 있으면 에러 메시지, 없으면 null.
  static String? validate(String json) {
    try {
      final m = jsonDecode(json);
      if (m is! Map || m['app'] != _app) return '5/3/1 앱의 백업 파일이 아니에요';
      if ((m['version'] as num? ?? 0) > _version) {
        return '더 새로운 버전의 앱에서 만든 백업이에요';
      }
      if (m['sessions'] is! List || m['sets'] is! List || m['prefs'] is! Map) {
        return '백업 파일이 손상되었어요';
      }
      return null;
    } catch (_) {
      return '백업 파일을 읽을 수 없어요';
    }
  }

  /// 백업 복원: 현재 설정·기록을 모두 교체
  static Future<void> restore(String json) async {
    final m = jsonDecode(json) as Map<String, dynamic>;
    List<Map<String, Object?>> rows(String key) => (m[key] as List)
        .map((e) => Map<String, Object?>.from(e as Map))
        .toList();
    await WorkoutDb.restoreAll(rows('sessions'), rows('sets'));

    final prefs = AppSettings.prefs;
    await prefs.clear();
    final pm = m['prefs'] as Map<String, dynamic>;
    for (final e in pm.entries) {
      final t = (e.value as Map)['t'];
      final v = (e.value as Map)['v'];
      switch (t) {
        case 'b':
          await prefs.setBool(e.key, v as bool);
        case 'i':
          await prefs.setInt(e.key, (v as num).toInt());
        case 'd':
          await prefs.setDouble(e.key, (v as num).toDouble());
        case 's':
          await prefs.setString(e.key, v as String);
        case 'l':
          await prefs.setStringList(e.key, (v as List).cast<String>());
      }
    }
  }

  // ------------------------------------------------------------ 텍스트 공유
  static const _liftEn = {
    Lift.squat: 'Squat',
    Lift.bench: 'Bench',
    Lift.deadlift: 'Deadlift',
    Lift.milPress: 'Press',
  };

  /// 예) "12.05 Squat 80x5, 92.5x5, 107.5x9 · BBB 62.5x10x5"
  static String sessionText(SessionRecord s) {
    final done = s.sets.where((e) => e.done).toList();
    final main = done
        .where((e) =>
            e.kind == SetKind.main ||
            e.kind == SetKind.pr ||
            e.kind == SetKind.deload ||
            e.kind == SetKind.joker)
        .map((e) => '${formatKg(e.weight)}x${e.actualReps ?? e.targetReps}')
        .join(', ');
    final supp = done.where((e) => e.kind == SetKind.supplemental).toList();
    final buf = StringBuffer(
        '${DateFormat('MM.dd').format(s.startedAt)} ${_liftEn[s.lift]} $main');
    if (supp.isNotEmpty) {
      buf.write(' · ${s.supplemental.id} '
          '${formatKg(supp.first.weight)}x${supp.first.targetReps}x${supp.length}');
    }
    final e = s.estimated1Rm;
    if (e != null) {
      buf.write(' (e1RM ${formatKg(WendlerProgram.roundWeight(e, 0.5))})');
    }
    return buf.toString();
  }

  static Future<void> shareSession(SessionRecord s) =>
      SharePlus.instance.share(ShareParams(text: sessionText(s)));
}
