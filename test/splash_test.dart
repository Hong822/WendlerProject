import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wendler_fitness/data/app_settings.dart';
import 'package:wendler_fitness/data/workout_db.dart';
import 'package:wendler_fitness/screens/onboarding_screen.dart';
import 'package:wendler_fitness/screens/splash_screen.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await WorkoutDb.close();
    await WorkoutDb.open(path: inMemoryDatabasePath);
  });

  testWidgets('설정 전에는 자동 이동하지 않고 버튼으로 온보딩 진입', (t) async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.init();
    await t.pumpWidget(const MaterialApp(home: SplashScreen()));
    await t.pump(const Duration(seconds: 5));
    expect(find.byType(SplashScreen), findsOneWidget);
    await t.tap(find.text('초기 설정 시작'));
    await t.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('설정 완료 상태면 3초 뒤 자동으로 스플래시를 벗어남', (t) async {
    SharedPreferences.setMockInitialValues({'SETUP_DONE': true});
    await AppSettings.init();
    await t.pumpWidget(const MaterialApp(home: SplashScreen()));
    await t.pump(const Duration(seconds: 2));
    expect(find.byType(SplashScreen), findsOneWidget);
    await t.pump(const Duration(milliseconds: 1100));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(SplashScreen), findsNothing);
    // 홈 화면의 DB 로딩 완료까지 대기
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump();
  });
}
