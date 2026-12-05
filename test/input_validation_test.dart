import 'package:flutter_test/flutter_test.dart';
import 'package:wendler_fitness/core/input_validation.dart';

void main() {
  test('validateKg', () {
    expect(validateKg('', min: 20, max: 300), isNotNull);
    expect(validateKg('0', min: 20, max: 300), isNotNull);
    expect(validateKg('abc', min: 20, max: 300), isNotNull);
    expect(validateKg('70.5', min: 20, max: 300), isNull);
    expect(validateKg('301', min: 20, max: 300), isNotNull);
  });

  test('appendKgChar: 형식에 맞을 때만 추가', () {
    expect(appendKgChar('', '7'), '7');
    expect(appendKgChar('0', '7'), '7');
    expect(appendKgChar('', '.'), '0.');
    expect(appendKgChar('70', '.'), '70.');
    expect(appendKgChar('70.', '.'), '70.');
    expect(appendKgChar('70.25', '1'), '70.25');
    expect(appendKgChar('123', '4'), '123');
  });

  test('removeLastChar: 빈 문자열에서도 예외 없음', () {
    expect(removeLastChar(''), '');
    expect(removeLastChar('70'), '7');
  });
}
