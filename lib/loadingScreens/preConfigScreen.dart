import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:wendler_fitness/homeScreen.dart';
import 'package:wendler_fitness/loadingScreens/views/progressNavigator.dart';
import 'package:wendler_fitness/loadingScreens/views/configurationFinishView.dart';
import 'package:wendler_fitness/loadingScreens/views/programSelectView.dart';
import 'package:wendler_fitness/loadingScreens/views/rmInputView.dart';
import 'package:wendler_fitness/loadingScreens/views/routineOrderSelectView.dart';
import 'package:wendler_fitness/loadingScreens/views/sexSelectView.dart';
import 'package:wendler_fitness/loadingScreens/views/weightInputView.dart';
import '../globals/globalVariables.dart';

class PreConfigScreen extends StatefulWidget {
  const PreConfigScreen({super.key});

  @override
  State<PreConfigScreen> createState() => _PreConfigScreenState();
}

class _PreConfigScreenState extends State<PreConfigScreen>
    with TickerProviderStateMixin {
  late StreamSubscription<bool> keyboardSubscription;

  AnimationController? _animationController;

  bool isKeyboardVisible = false;

  @override
  void initState() {
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 5000));
    _animationController?.addListener(() {
      // print(
      //     "[${_animationController?.status}] ${_animationController?.value}");

      if (_animationController?.status == AnimationStatus.completed) {
      }
    });

    _animationController
        ?.animateTo(GlobalVariables.get_loadingScreen_Screen1());

    var keyboardVisibilityController = KeyboardVisibilityController();
    print(
        'Keyboard visibility direct query: ${keyboardVisibilityController.isVisible}');

    // Subscribe
    keyboardSubscription = keyboardVisibilityController.onChange.listen(
      (bool visible) {
        print('Keyboard visibility update. Is visible: $visible');
        isKeyboardVisible = visible;
        setState(() {});
      },
    );

    super.initState();
  }

  @override
  void dispose() {
    _animationController?.dispose();
    keyboardSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7EBE1),
      body: ClipRect(
        child: Stack(
          children: [
            SexSelectView(
              animationController: _animationController!,
              navigateToNextScreen: _navigateToNextScreen,
            ),
            WeightInputView(
              animationController: _animationController!,
              navigateToNextScreen: _navigateToNextScreen,
            ),
            RMInputView(
              animationController: _animationController!,
              navigateToNextScreen: _navigateToNextScreen,
            ),
            RoutineOrderSelectView(
              animationController: _animationController!,
              navigateToNextScreen: _navigateToNextScreen,
            ),
            ProgramSelectView(
              animationController: _animationController!,
              navigateToNextScreen: _navigateToNextScreen,
            ),
            ConfigurationFinishView(
              animationController: _animationController!,
              navigateToNextScreen: _goToHomeMenu,
            ),
            if (isKeyboardVisible == false)
              PageIdxNavigator(
                animationController: _animationController!,
              )
            // onNextClick: _onNextClick),
          ],
        ),
      ),
    );
  }

  void _navigateToNextScreen(double nNextScreenIdx) {
    _animationController!.animateTo(nNextScreenIdx);
    GlobalVariables.set_loadingScreenIdx(
        (GlobalVariables.get_loadingScreen_CurIdx() + 1) % // Next Idx
            GlobalVariables.get_loadingScreen_Cnt());
  }

  void _goToHomeMenu() {
    Navigator.push<dynamic>(
      context,
      MaterialPageRoute<dynamic>(
        // builder: (BuildContext context) => HomeScreen(),
        builder: (BuildContext context) => const HomeScreen(),
      ),
    );
  }

//
// void _onNextClick() {
//   StartTick = DateTime.now();
//   if (_animationController!.value >= g_LoadingScreen_InitialScreenIdx &&
//       _animationController!.value <= g_LoadingScreen_1stScreenIdx) {
//     // 1st view
//     _animationController?.animateTo(g_LoadingScreen_2ndScreenIdx); // 2nd view
//   } else if (_animationController!.value >= g_LoadingScreen_2ndScreenIdx &&
//       _animationController!.value < g_LoadingScreen_3rdScreenIdx) {
//     _animationController?.animateTo(g_LoadingScreen_3rdScreenIdx); // 3rd view
//   } else if (_animationController!.value >= g_LoadingScreen_3rdScreenIdx &&
//       _animationController!.value < g_LoadingScreen_4thScreenIdx) {
//     _animationController?.animateTo(g_LoadingScreen_4thScreenIdx); // 4th view
//   } else if (_animationController!.value >= g_LoadingScreen_4thScreenIdx &&
//       _animationController!.value < g_LoadingScreen_5thScreenIdx) {
//     _animationController?.animateTo(g_LoadingScreen_5thScreenIdx); // 4th view
//   } else if (_animationController!.value >= g_LoadingScreen_5thScreenIdx) {
//     // finish view
//     _goToHomeMenu();
//   }
//   g_LoadingScreen_CurIdx = (g_LoadingScreen_CurIdx + 1) % g_LoadingScreen_Cnt;
//   print("IDX = $g_LoadingScreen_CurIdx");
// }
}
