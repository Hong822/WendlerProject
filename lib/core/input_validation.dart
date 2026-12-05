import 'package:flutter/services.dart';

import 'wendler.dart';

/// 무게 입력: 정수 최대 3자리 + 소수 최대 2자리
final kgInputFormatter =
    FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,2})?'));

/// 무게 문자열 검증. 문제가 없으면 null, 있으면 에러 메시지.
String? validateKg(String text, {required double min, required double max}) {
  final t = text.trim();
  if (t.isEmpty) return '값을 입력해 주세요';
  final v = double.tryParse(t);
  if (v == null) return '숫자를 입력해 주세요';
  if (v < min || v > max) {
    return '${formatKg(min)} ~ ${formatKg(max)}kg 사이로 입력해 주세요';
  }
  return null;
}

/// 커스텀 숫자 패드에서 한 글자 추가. 형식에 맞지 않으면 기존 값 유지.
String appendKgChar(String current, String ch) {
  var next = current + ch;
  if (next == '.') next = '0.';
  // 앞자리 0 정리 (예: "07" -> "7")
  if (next.length > 1 && next.startsWith('0') && next[1] != '.') {
    next = next.substring(1);
  }
  return RegExp(r'^\d{0,3}(\.\d{0,2})?$').hasMatch(next) ? next : current;
}

/// 마지막 글자 삭제 (빈 문자열이어도 안전)
String removeLastChar(String current) =>
    current.isEmpty ? current : current.substring(0, current.length - 1);
