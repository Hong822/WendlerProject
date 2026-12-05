// 앱 아이콘 생성기.
// 실행: flutter test tool/generate_icons_test.dart
// - Android 적응형 아이콘 전경/모노크롬 벡터 (API 26+)
// - 레거시 PNG 아이콘 (mipmap-*, API 24~25)
// 일반 `flutter test`(test/ 폴더)에는 포함되지 않는다.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _bg = Color(0xFF0E0F12);
const _lime = Color(0xFFD4FF3A);
const _stroke = 4.5;
const _res = 'android/app/src/main/res';

/// 108×108 적응형 아이콘 좌표계의 "5/3/1" 획 (안전 영역 66dp 안쪽)
List<List<Offset>> _glyphs() {
  const top = 41.0, mid = 54.0, bottom = 67.0;
  const w = 12.0, slash = 6.0, one = 5.0, gap = 3.5;
  const total = w * 2 + slash * 2 + one + gap * 4;
  var x = 54 - total / 2;
  final out = <List<Offset>>[];
  // 5
  out.add([
    Offset(x + w, top), Offset(x, top), Offset(x, mid),
    Offset(x + w, mid), Offset(x + w, bottom), Offset(x, bottom),
  ]);
  x += w + gap;
  out.add([Offset(x + slash, top), Offset(x, bottom)]);
  x += slash + gap;
  // 3
  out.add([
    Offset(x, top), Offset(x + w, top), Offset(x + w, bottom), Offset(x, bottom),
  ]);
  out.add([Offset(x + 3, mid), Offset(x + w, mid)]);
  x += w + gap;
  out.add([Offset(x + slash, top), Offset(x, bottom)]);
  x += slash + gap;
  // 1
  out.add([Offset(x, top + 4), Offset(x + one, top), Offset(x + one, bottom)]);
  return out;
}

String _f(double v) => v.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');

String _vector(String color) {
  final paths = _glyphs().map((pts) {
    final d = StringBuffer('M${_f(pts.first.dx)},${_f(pts.first.dy)}');
    for (final p in pts.skip(1)) {
      d.write(' L${_f(p.dx)},${_f(p.dy)}');
    }
    return '''    <path
        android:pathData="$d"
        android:strokeColor="$color"
        android:strokeWidth="$_stroke"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:fillColor="#00000000" />''';
  }).join('\n');
  return '''<?xml version="1.0" encoding="utf-8"?>
<!-- tool/generate_icons_test.dart 로 생성됨 -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
$paths
</vector>
''';
}

Future<List<int>> _png(int size) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  final s = size / 72.0; // 108 좌표계 중 가운데 72 영역을 아이콘 전체로
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
        Radius.circular(size * 0.22)),
    Paint()..color = _bg,
  );
  c.scale(s);
  c.translate(-18, -18);
  final paint = Paint()
    ..color = _lime
    ..style = PaintingStyle.stroke
    ..strokeWidth = _stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  for (final pts in _glyphs()) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    c.drawPath(path, paint);
  }
  final img = await rec.endRecording().toImage(size, size);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  testWidgets('generate app icons', (t) async {
    await t.runAsync(() async {
      File('$_res/drawable/ic_launcher_foreground.xml')
          .writeAsStringSync(_vector('#FFD4FF3A'));
      File('$_res/drawable/ic_launcher_monochrome.xml')
          .writeAsStringSync(_vector('#FFFFFFFF'));
      const sizes = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
      for (final e in sizes.entries) {
        File('$_res/mipmap-${e.key}/ic_launcher.png')
            .writeAsBytesSync(await _png(e.value));
      }
    });
  });
}
