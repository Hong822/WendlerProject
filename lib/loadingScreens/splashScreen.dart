import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wendler_fitness/loadingScreens/preConfigScreen.dart';
import '../globals/globalSQLDB.dart';
import '../globals/globalVariables.dart';
import '../homeScreen.dart';
import '../globals/globalPreferenceController.dart';
import '../sqlData/dataModel.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _transAnimation;

  late bool bPreConfigured = true;
  bool bLoadingFinish = false;
  DateTime? startTick;

  loadPref() async {
    await PreferenceController.init(); // SharedPreferences 초기화
    bPreConfigured =
        (PreferenceController.getString('SEX', '') == '') ? false : true;
    if (bPreConfigured) {
      Timer(const Duration(seconds: 3), () {
        // Navigate to HomeScreen after 5 seconds
        setState(() {
          _animationController.reset();
          _animationController.forward();
          // _animationController.animateTo(0.4);
        });
      });
    }
    bLoadingFinish = true;
    setState(() {});
  }

  void settingAnimation() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animationController.addListener(() {
      // print(
      //     "Splash Value ${_animationController.value} / Status ${_animationController.status}");

      // Check if the animation has completed
      if (_animationController.status == AnimationStatus.completed) {
        DateTime endTick = DateTime.now();
        // int diff = endTick.difference(startTick!).inMilliseconds;
        // print("TimeGap = $diff");
        // Navigation to PreConfigScreen when animation is complete
        Navigator.push<dynamic>(
          context,
          MaterialPageRoute<dynamic>(
            builder: (BuildContext context) =>
                (bPreConfigured) ? const HomeScreen() : const PreConfigScreen(),
          ),
        );
      }
    });

    Tween<Offset> exitTransition =
        Tween<Offset>(begin: const Offset(0, 0), end: const Offset(0, -1));
    _transAnimation = exitTransition.animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.fastOutSlowIn,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    settingAnimation();
    loadPref();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: const Color(0xffF7EBE1),
      body: SlideTransition(
        position: _transAnimation,
        child: Column(
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              height: (MediaQuery.of(context).size.height) * 0.7,
              child: Image.asset(
                'assets/loadingImages/splashScreen.png',
                fit: BoxFit.cover,
              ),
            ),
            AddStartButton(),
          ],
        ),
      ),
    );
  }

  AddStartButton() {
    if (bLoadingFinish) {
      return Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
        child: InkWell(
          onTap: () {
            startTick = DateTime.now();
            setState(() {
              _animationController.reset();
              _animationController.forward();
              // _animationController.animateTo(0.4);
            });
          },
          child: (bPreConfigured)
              ? Container(
                  height: 58,
                  padding: const EdgeInsets.only(
                    left: 56.0,
                    right: 56.0,
                    top: 16,
                    bottom: 16,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(38.0),
                    color: const Color(0xff132137),
                  ),
                  child: Text(
                    "오늘도 화이팅!",
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                )
              : Container(
                  height: 58,
                  padding: const EdgeInsets.only(
                    left: 56.0,
                    right: 56.0,
                    top: 16,
                    bottom: 16,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(38.0),
                    color: const Color(0xff132137),
                  ),
                  child: Text(
                    "초기 설정화면으로 이동",
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
        ),
      );
    } else {
      return const Stack(
        alignment: Alignment.center,
        children: [
          Text("로딩 중..."),
          CircularProgressIndicator(),
        ],
      );
    }
  }
}
