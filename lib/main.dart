import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/app_settings.dart';
import 'data/workout_db.dart';
import 'screens/splash_screen.dart';
import 'services/rest_notifier.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.init();
  await WorkoutDb.open();
  await initializeDateFormatting('ko');
  await RestNotifier.init();
  // 세로 방향만 허용
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

/// 글자 크기 상한 (시스템 설정 배율)
const kMaxTextScale = 1.3;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wendler 5/3/1',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      // 시스템 글꼴을 크게 설정해도 큰 숫자 카드가 깨지지 않도록 상한을 둔다
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: kMaxTextScale,
        child: child!,
      ),
      home: const SplashScreen(),
    );
  }
}
