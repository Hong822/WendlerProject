import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wendler_fitness/loadingScreens/splashScreen.dart';

import 'TrainingScreens/TrainingHomeScreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    // Only vertical direction of device is possible
    DeviceOrientation.portraitDown
    // Only reversed vertical direction of device is possible
  ]).then((_) => runApp(const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness:
          !kIsWeb && Platform.isAndroid ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));

    return MaterialApp(
      title: 'You are Beautiful!',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // primarySwatch: Colors.blue,
        // textTheme: AppTheme.textTheme,
        // platform: TargetPlatform.android,
        // platform: TargetPlatform.iOS,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.white,
          primary: Colors.black,
          // secondary: Colors.blue,
        ),
        textTheme: const TextTheme(
            bodyMedium: TextStyle(
          fontSize: 20,
          color: Colors.black,
          fontWeight: FontWeight.normal,
        )),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      // home: const TrainingHomeScreen(weightList: [],workoutOfToday: "",),
    );
  }
}
