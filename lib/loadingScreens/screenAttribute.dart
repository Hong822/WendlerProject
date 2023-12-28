import 'package:flutter/material.dart';
import 'package:wendler_fitness/loadingScreens/screens/configurationFinishScreen.dart';
import 'package:wendler_fitness/loadingScreens/screens/programSelectScreen.dart';
import 'package:wendler_fitness/loadingScreens/screens/rmInputView.dart';
import 'package:wendler_fitness/loadingScreens/screens/sexSelectScreen.dart';
import 'package:wendler_fitness/loadingScreens/screens/splashScreen.dart';
import 'package:wendler_fitness/loadingScreens/screens/weightInputScreen.dart';


class LoadingScreenList {
  LoadingScreenList({
    this.navigateScreen,
    this.imagePath = '',
  });

  Widget? navigateScreen;
  String imagePath;

  static List<LoadingScreenList> screenList = [
    LoadingScreenList(
      imagePath: 'assets/loadingImages/initialScreen.png',
      navigateScreen: const SplashScreen(),
    ),
    LoadingScreenList(
      imagePath: 'assets/loadingImages/relax_image.png',
      navigateScreen: const RMInputScreen(),
    ),
    LoadingScreenList(
      imagePath: 'assets/loadingImages/care_image.png',
      navigateScreen: const SexSelectScreen(),
    ),
    LoadingScreenList(
      imagePath: 'assets/loadingImages/mood_dairy_image.png',
      navigateScreen: const WeightInputScreen(),
    ),
    LoadingScreenList(
      imagePath: 'assets/design_course/relax_image.png',
      navigateScreen: const ProgramSelectScreen(),
    ),
    LoadingScreenList(
      imagePath: 'assets/design_course/welcome.png',
      navigateScreen: const ConfigurationFinishScreen(),
    ),
  ];
}
