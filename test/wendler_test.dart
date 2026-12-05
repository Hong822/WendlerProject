import 'package:flutter_test/flutter_test.dart';
import 'package:wendler_fitness/core/wendler.dart';

void main() {
  group('roundWeight', () {
    test('가장 가까운 단위로 반올림', () {
      expect(WendlerProgram.roundWeight(91.2, 2.5), 90);
      expect(WendlerProgram.roundWeight(91.3, 2.5), 92.5);
      expect(WendlerProgram.roundWeight(97.4, 5), 95);
    });
  });

  group('buildSession', () {
    test('1주차: 워밍업3 + 메인2 + PR1 + 조커3 + FSL5', () {
      final s = WendlerProgram.buildSession(
          tm: 100, week: 0, supplemental: Supplemental.fsl, step: 2.5);
      expect(s.length, 14);
      expect(s.map((e) => e.weight).take(6), [40, 50, 60, 65, 75, 85]);
      final pr = s.firstWhere((e) => e.kind == SetKind.pr);
      expect(pr.amrap, isTrue);
      expect(pr.reps, 5);
      final supp = s.where((e) => e.kind == SetKind.supplemental).toList();
      expect(supp.length, 5);
      expect(supp.every((e) => e.weight == 65 && e.reps == 5), isTrue);
    });

    test('3주차 PR은 95% x 1+, SSL은 85%', () {
      final s = WendlerProgram.buildSession(
          tm: 100, week: 2, supplemental: Supplemental.ssl, step: 2.5);
      final pr = s.firstWhere((e) => e.kind == SetKind.pr);
      expect(pr.weight, 95);
      expect(pr.reps, 1);
      expect(s.last.weight, 85);
    });

    test('BBB는 5x10 @50%', () {
      final s = WendlerProgram.buildSession(
          tm: 100, week: 1, supplemental: Supplemental.bbb, step: 2.5);
      final supp = s.where((e) => e.kind == SetKind.supplemental).toList();
      expect(supp.length, 5);
      expect(supp.every((e) => e.reps == 10 && e.weight == 50), isTrue);
    });

    test('디로딩 주차는 3세트만', () {
      final s = WendlerProgram.buildSession(
          tm: 100, week: 3, supplemental: Supplemental.fsl, step: 2.5);
      expect(s.length, 3);
      expect(s.every((e) => e.kind == SetKind.deload), isTrue);
    });
  });

  group('TM 규칙', () {
    test('초기 TM은 내림', () {
      expect(WendlerProgram.initialTm(60, 0.9, 2.5), 52.5); // 54
      expect(WendlerProgram.initialTm(150, 0.9, 2.5), 135);
      expect(WendlerProgram.initialTm(100, 0.9, 5), 90);
      expect(WendlerProgram.initialTm(103, 0.9, 5), 90); // 92.7
    });
    test('10% 감량', () {
      expect(WendlerProgram.reducedTm(100, 2.5), 90);
      expect(WendlerProgram.reducedTm(92.5, 2.5), 82.5); // 83.25
    });
    test('사이클 증가 판단', () {
      expect(WendlerProgram.decideTmChange([]), TmDecision.noData);
      expect(
          WendlerProgram.decideTmChange(
              [(target: 5, actual: 8), (target: 1, actual: 1)]),
          TmDecision.increase);
      expect(
          WendlerProgram.decideTmChange(
              [(target: 5, actual: 8), (target: 3, actual: 2)]),
          TmDecision.hold);
    });
  });

  test('추정 1RM (Epley)', () {
    expect(WendlerProgram.estimated1Rm(100, 1), 100);
    expect(WendlerProgram.estimated1Rm(100, 10), closeTo(133.33, 0.01));
    expect(WendlerProgram.estimated1Rm(100, 0), 0);
  });

  group('platesPerSide', () {
    test('100kg = 한쪽 25+15', () {
      final r = WendlerProgram.platesPerSide(100);
      expect(r.plates, [25, 15]);
      expect(r.remainder, 0);
    });
    test('바보다 가벼우면 빈 바', () {
      expect(WendlerProgram.platesPerSide(20).plates, isEmpty);
    });
    test('딱 떨어지지 않으면 나머지 표시', () {
      final r = WendlerProgram.platesPerSide(61);
      expect(r.plates, [20]);
      expect(r.remainder, 0.5);
    });
  });

  group('Progress.advance', () {
    test('4종목마다 다음 주차', () {
      var p = const Progress(cycle: 1, week: 0, slot: 3);
      final r = p.advance();
      expect(r.next, const Progress(cycle: 1, week: 1, slot: 0));
      expect(r.cycleCompleted, isFalse);
    });
    test('디로딩 마지막 종목 후 사이클 증가', () {
      final r = const Progress(cycle: 2, week: 3, slot: 3).advance();
      expect(r.next, const Progress(cycle: 3, week: 0, slot: 0));
      expect(r.cycleCompleted, isTrue);
    });
    test('16세션이면 정확히 한 사이클', () {
      var p = const Progress(cycle: 1, week: 0, slot: 0);
      var completed = 0;
      for (var i = 0; i < 16; i++) {
        final r = p.advance();
        p = r.next;
        if (r.cycleCompleted) completed++;
      }
      expect(p, const Progress(cycle: 2, week: 0, slot: 0));
      expect(completed, 1);
    });
  });
}
