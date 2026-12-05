import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wendler_fitness/core/wendler.dart';
import 'package:wendler_fitness/data/app_settings.dart';
import 'package:wendler_fitness/data/workout_db.dart';
import 'package:wendler_fitness/main.dart' show kMaxTextScale;
import 'package:wendler_fitness/screens/history_screen.dart';
import 'package:wendler_fitness/screens/home_screen.dart';
import 'package:wendler_fitness/screens/onboarding_screen.dart';
import 'package:wendler_fitness/screens/settings_screen.dart';
import 'package:wendler_fitness/screens/training_screen.dart';
import 'package:wendler_fitness/theme/app_theme.dart';

/// DB(I/O) 작업이 끝날 때까지 실제 시간으로 기다리며 프레임을 진행
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 300));
  }
}

/// 보조 운동 카드에서 '운동 마치기' → (남은 세트 확인) → 결과 시트
Future<void> finishWorkout(WidgetTester t) async {
  await t.tap(find.text('운동 마치기'));
  await settle(t);
  final confirm = find.descendant(
      of: find.byType(AlertDialog), matching: find.text('종료'));
  if (confirm.evaluate().isNotEmpty) {
    await t.tap(confirm);
    await settle(t);
  }
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await initializeDateFormatting('ko');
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

  Widget app(Widget home, {bool dark = true}) => MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        home: home,
      );

  testWidgets('홈 → 운동 → 세트 완료 → PR 기록 → 종료 → 진행 증가', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    await t.pumpWidget(app(const HomeScreen()));
    await settle(t);
    expect(find.text('시작'), findsOneWidget);
    // 그룹별 요약 한 줄
    expect(find.text('오늘은 스쿼트'), findsOneWidget);
    expect(find.text('50 → 75kg · 3세트'), findsOneWidget);
    expect(find.text('82.5 · 95kg × 5'), findsOneWidget);
    expect(find.text('107.5kg × 5+'), findsOneWidget);
    expect(find.text('62.5kg  5×10'), findsOneWidget);

    await t.tap(find.text('시작'));
    await settle(t);
    expect(find.text('워밍업 1세트'), findsWidgets);

    // 워밍업 3 + 메인 2 완료
    for (var i = 0; i < 5; i++) {
      await t.tap(find.text('완료하고 다음'));
      await settle(t);
    }
    expect(find.text('자세가 무너지기 전까지'), findsOneWidget);
    // PR 반복수 +3 (5 -> 8)
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byTooltip('반복 수 늘리기'));
      await t.pump();
    }
    expect(find.text('8'), findsOneWidget);
    await t.tap(find.text('완료하고 다음'));
    await settle(t);

    // 체크포인트 시트 → 마무리(보조 운동 카드)
    expect(find.text('조커 세트 진행'), findsOneWidget);
    await t.tap(find.text('마무리 · 보조 운동으로'));
    await settle(t);
    expect(find.text('마무리 · 보조 운동'), findsOneWidget);
    expect(find.text('15 / 15'), findsOneWidget);
    await t.tap(find.text('밀기'));
    await t.tap(find.text('당기기'));
    await settle(t);
    await finishWorkout(t);
    expect(find.text('스쿼트 완료 🏆'), findsOneWidget);
    expect(find.text('107.5 × 8'), findsOneWidget);
    expect(find.textContaining('첫 기록'), findsOneWidget);
    await t.tap(find.text('확인'));
    await settle(t);

    // 홈으로 복귀, 다음 종목은 벤치
    expect(find.text('오늘은 벤치 프레스'), findsOneWidget);
    expect(AppSettings.progress.slot, 1);

    final done = await t.runAsync(WorkoutDb.listFinishedSessions);
    expect(done!.single.prSet!.actualReps, 8);
    expect(done.single.assistanceDone, {0, 1});

    // 기록 화면: 종목 선택 → 무게별 최고 반복 표
    await t.pumpWidget(app(const HistoryScreen()));
    await settle(t);
    await t.tap(find.widgetWithText(ChoiceChip, '스쿼트'));
    await settle(t);
    await t.scrollUntilVisible(find.text('무게별 최고 반복'), 200,
        scrollable: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down));
    expect(find.text('107.5kg'), findsOneWidget);
    expect(find.text('8회'), findsOneWidget);
  });

  testWidgets('중간에 나가면 이어하기 카드가 보인다', (t) async {
    await t.pumpWidget(app(const HomeScreen()));
    await settle(t);
    await t.tap(find.text('시작'));
    await settle(t);
    await t.tap(find.text('완료하고 다음'));
    await settle(t);
    // 뒤로가기 → 확인
    final nav = t.state<NavigatorState>(find.byType(Navigator));
    nav.maybePop();
    await settle(t);
    await t.tap(find.text('나가기'));
    await settle(t);
    expect(find.text('스쿼트 진행 중'), findsOneWidget);
    expect(find.text('1/14'), findsOneWidget);
  });

  testWidgets('PR 최소 반복 미달 → 경고 표시, TM 10% 낮추기', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(const HomeScreen()));
    await settle(t);
    await t.tap(find.text('시작'));
    await settle(t);
    for (var i = 0; i < 5; i++) {
      await t.tap(find.text('완료하고 다음'));
      await settle(t);
    }
    // 5+ 세트에서 3회만
    await t.tap(find.byTooltip('반복 수 줄이기'));
    await t.tap(find.byTooltip('반복 수 줄이기'));
    await t.pump();
    expect(find.text('최소 5회 미달 · TM 유지'), findsOneWidget);
    await t.tap(find.text('완료하고 다음'));
    await settle(t);
    await t.tap(find.text('마무리 · 보조 운동으로'));
    await settle(t);
    await finishWorkout(t);

    expect(find.textContaining('최소 반복 수(5회) 미달'), findsOneWidget);
    await t.tap(find.text('TM 10% 낮추기 (125 → 112.5kg)'));
    await settle(t);
    expect(find.text('TM을 112.5kg으로 낮췄어요'), findsOneWidget);
    expect(AppSettings.tm(Lift.squat), 112.5);
  });

  testWidgets('세트 완료 되돌리기 · 스와이프는 기록하지 않음', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(const HomeScreen()));
    await settle(t);
    await t.tap(find.text('시작'));
    await settle(t);
    await t.tap(find.text('완료하고 다음'));
    await settle(t);
    expect(find.text('2 / 15'), findsOneWidget);
    expect(find.text('워밍업 1세트 완료'), findsOneWidget);
    await t.tap(find.text('되돌리기'));
    await settle(t);
    expect(find.text('1 / 15'), findsOneWidget);
    var s = await t.runAsync(WorkoutDb.getActiveSession);
    expect(s!.doneCount, 0);

    // 스와이프로 다음 카드 보기 → 기록되지 않음
    await t.drag(find.byType(PageView), const Offset(-160, 0));
    await settle(t);
    expect(find.text('2 / 15'), findsOneWidget);
    s = await t.runAsync(WorkoutDb.getActiveSession);
    expect(s!.doneCount, 0);
  });

  testWidgets('휴식 중 화면을 나갔다 와도 휴식 타이머 복원', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(const HomeScreen()));
    await settle(t);
    await t.tap(find.text('시작'));
    await settle(t);
    await t.tap(find.text('완료하고 다음'));
    await settle(t);
    expect(find.text('+30초'), findsOneWidget);

    // 트레이닝 화면을 완전히 없앤 뒤(앱 종료와 같은 상황) 다시 열기
    final s = await t.runAsync(WorkoutDb.getActiveSession);
    await t.pumpWidget(app(const SizedBox()));
    await t.pumpWidget(app(TrainingScreen(sessionId: s!.id!)));
    await settle(t);
    expect(find.text('+30초'), findsOneWidget);
    expect(find.text('2 / 15'), findsOneWidget);

    // 휴식을 끝내면 저장된 상태도 지워짐
    await t.tap(find.text('끝'));
    await settle(t);
    expect(AppSettings.loadRest(s.id!), isNull);
  });

  testWidgets('작은 화면 + 큰 글꼴에서도 레이아웃이 넘치지 않음', (t) async {
    t.view.physicalSize = const Size(720, 1280); // 360×640dp
    t.view.devicePixelRatio = 2;
    t.platformDispatcher.textScaleFactorTestValue = 2.0; // 상한(1.3)으로 잘림
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    Widget clamped(Widget home) => MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          builder: (c, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: kMaxTextScale, child: child!),
          home: home,
        );
    await t.pumpWidget(clamped(const HomeScreen()));
    await settle(t);
    await t.tap(find.text('시작'));
    await settle(t);
    for (var i = 0; i < 6; i++) {
      await t.tap(find.text('완료하고 다음'));
      await settle(t);
    }
    // 조커 체크포인트 → 건너뛰기 후 BBB까지
    expect(find.text('조커 세트 진행'), findsOneWidget);
    await t.pumpWidget(clamped(const SettingsScreen()));
    await settle(t);
    await t.pumpWidget(clamped(const HistoryScreen()));
    await settle(t);
  });

  testWidgets('운동 시작 연타해도 세션은 하나만 생성', (t) async {
    await t.pumpWidget(app(const HomeScreen()));
    await settle(t);
    await t.tap(find.text('시작'));
    await t.tap(find.text('시작'), warnIfMissed: false);
    await settle(t);
    final count = await t
        .runAsync(() async => (await WorkoutDb.db.query('sessions')).length);
    expect(count, 1);
  });

  testWidgets('1RM이 0이면 운동을 시작하지 않음', (t) async {
    await AppSettings.setOneRm(Lift.squat, 0);
    await AppSettings.prefs.remove('TM_SQUAT');
    await t.pumpWidget(app(const HomeScreen()));
    await settle(t);
    await t.tap(find.text('시작'));
    await settle(t);
    expect(find.text('스쿼트의 1RM/TM을 먼저 설정해 주세요'), findsOneWidget);
    final count = await t
        .runAsync(() async => (await WorkoutDb.db.query('sessions')).length);
    expect(count, 0);
  });

  testWidgets('기록 화면과 설정 화면 렌더링', (t) async {
    await t.pumpWidget(app(const HistoryScreen()));
    await settle(t);
    expect(find.text('아직 완료한 운동이 없어요'), findsOneWidget);

    await t.pumpWidget(app(const SettingsScreen()));
    await settle(t);
    expect(find.text('트레이닝 맥스(TM)'), findsOneWidget);
    expect(find.text('데이터'), findsOneWidget);
  });

  testWidgets('설정: 카테고리 메뉴 → 세부 화면, ⓘ 용어 설명 팝업', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(const SettingsScreen()));
    await settle(t);

    // 첫 화면: TM 카드 + 메뉴 5개
    expect(find.text('125 kg', findRichText: true), findsOneWidget); // 스쿼트 TM (140 × 0.9 → 125)
    expect(find.text('1RM 140'), findsOneWidget);
    for (final m in ['프로그램', '진행 상황', '트레이닝', '내 정보', '데이터']) {
      expect(find.text(m), findsOneWidget);
    }
    expect(find.text('B.B.B · 디로딩 사용'), findsOneWidget);

    // TM ⓘ → 설명 팝업
    await t.tap(find.byTooltip('TM · 트레이닝 맥스 설명'));
    await t.pumpAndSettle();
    expect(find.text('Training Max'), findsOneWidget);
    await t.tap(find.text('알겠어요'));
    await t.pumpAndSettle();

    // 프로그램 → 디로딩 끄기 → 돌아오면 요약 갱신
    await t.tap(find.text('프로그램'));
    await t.pumpAndSettle();
    expect(find.byTooltip('보조 세트 설명'), findsOneWidget);
    await t.tap(find.widgetWithText(SwitchListTile, '디로딩 주'));
    await settle(t);
    expect(AppSettings.useDeload, isFalse);
    // 종목별 보조 세트
    await t.tap(find.text('벤치 프레스'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('F.S.L  ·'));
    await settle(t);
    expect(AppSettings.supplementalFor(Lift.bench), Supplemental.fsl);
    expect(AppSettings.supplementalFor(Lift.squat), Supplemental.bbb);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('종목별 보조 세트 · 디로딩 안 함'), findsOneWidget);

    // 데이터 → 초기화 항목
    await t.tap(find.text('데이터'));
    await t.pumpAndSettle();
    expect(find.text('초기 설정 다시 하기'), findsOneWidget);
    expect(find.text('기록 백업 내보내기'), findsOneWidget);
  });

  testWidgets('라이트 테마에서도 홈/트레이닝 렌더링 오류 없음', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(const HomeScreen(), dark: false));
    await settle(t);
    await t.tap(find.text('시작'));
    await settle(t);
    for (var i = 0; i < 6; i++) {
      await t.tap(find.text('완료하고 다음'));
      await settle(t);
    }
    expect(find.text('조커 세트 진행'), findsOneWidget);
  });

  testWidgets('온보딩 6단계 → 검증 → 저장 → 홈', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    await AppSettings.init();
    await t.pumpWidget(app(const OnboardingScreen()));
    await settle(t);

    // 1. 성별: 선택 전에는 다음 비활성
    final next = find.widgetWithText(FilledButton, '다음');
    expect(t.widget<FilledButton>(next).onPressed, isNull);
    await t.tap(find.text('남성'));
    await t.pump();
    await t.tap(next);
    await settle(t);

    // 2. 체중: 빈 값이면 에러
    await t.tap(next);
    await t.pump();
    expect(find.text('값을 입력해 주세요'), findsOneWidget);
    await t.enterText(find.byType(TextField), '72.5');
    await t.tap(next);
    await settle(t);

    // 3. 1RM
    const rms = {
      '스쿼트': '140',
      '벤치 프레스': '100',
      '데드리프트': '180',
      '밀리터리 프레스': '60'
    };
    for (final e in rms.entries) {
      await t.enterText(find.widgetWithText(TextField, e.key), e.value);
    }
    await t.tap(next);
    await settle(t);

    // 4. 순서: 벤치만 선택 → 나머지는 기본 순서로 뒤에
    await t.tap(find.text('벤치 프레스'));
    await t.pump();
    await t.tap(next);
    await settle(t);

    // 뒤로가기 → 이전 단계로
    await t.tap(find.byTooltip('이전'));
    await settle(t);
    expect(find.text('운동 순서를\n정해 주세요'), findsOneWidget);
    await t.tap(next);
    await settle(t);

    // 5. 보조 프로그램
    await t.tap(find.text('B.B.B'));
    await t.pump();
    await t.tap(next);
    await settle(t);

    // 6. 완료
    expect(find.text('준비 완료!'), findsOneWidget);
    await t.tap(find.text('트레이닝 시작'));
    await settle(t);

    expect(AppSettings.isSetupDone, isTrue);
    expect(AppSettings.bodyweight, 72.5);
    expect(AppSettings.oneRm(Lift.bench), 100);
    expect(AppSettings.oneRm(Lift.milPress), 60);
    expect(AppSettings.liftOrder,
        [Lift.bench, Lift.squat, Lift.milPress, Lift.deadlift]);
    expect(AppSettings.supplemental, Supplemental.bbb);
    expect(find.text('오늘은 벤치 프레스'), findsOneWidget);
  });
}
