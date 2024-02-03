import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:wendler_fitness/globals.dart';

class TrainingHomeScreen extends StatefulWidget {
  final List<int> weightList;
  final String workoutOfToday;

  const TrainingHomeScreen({
    Key? key,
    required this.weightList,
    required this.workoutOfToday,
  }) : super(key: key);

  @override
  State<TrainingHomeScreen> createState() => _TrainingHomeScreenState();
}

class _TrainingHomeScreenState extends State<TrainingHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _offsetAnimationPage1;
  late Animation<Offset> _offsetAnimationPage2;
  bool bPage1Visible = true;

  late Stopwatch stopwatch;
  late Timer t;
  bool bShowReadyPopup = false;

  String TodayRoutinePreview = "";

  void handleStartStop() {
    if (stopwatch.isRunning) {
      print("Stop");
      stopwatch.stop();
    } else {
      print("Start");
      stopwatch.start();
    }
  }

  void settingStopwatch() {
    stopwatch = Stopwatch();
    t = Timer.periodic(
      const Duration(milliseconds: 100),
      (timer) {
        setState(() {});
      },
    );
  }

  void settingAnimation() {
    _offsetAnimationPage1 = Tween<Offset>(
      begin: Offset(1.0, 0.0),
      // begin: Offset.zero,
      end: Offset.zero,
    ).animate(_animationController);

    _offsetAnimationPage2 = Tween<Offset>(
      begin: Offset(1.0, 0.0),
      end: Offset(1.0, 0.0),
    ).animate(_animationController);
  }

  @override
  void initState() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    // _animationController?.addListener(
    //   () {
    //     print(
    //         "[${_animationController?.status}] ${_animationController?.value}");
    //     // if (_animationController?.status == AnimationStatus.completed) {
    //     //   print(
    //     //       "Animation Finish / (${DateTime.now().difference(StartTick!).inMilliseconds})");
    //     // }
    //   },
    // );

    settingAnimation();
    _animationController.forward();

    settingStopwatch();
    handleStartStop();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double statusBar = MediaQuery.of(context).viewPadding.top;
    // print("build / bPage1Visible = ${bPage1Visible}");
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(top: statusBar),
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: Icon(Icons.settings),
            ),
            ClipRect(
              child: Stack(
                children: [
                  trainingView(_offsetAnimationPage1, "Page 1"),
                  trainingView(_offsetAnimationPage2, "Page 2"),
                ],
              ),
            ),
            Expanded(child: SizedBox()),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ShowStopWatch(),
                BottomButton(),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget trainingView(Animation<Offset> _offsetAnimation, String _title) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double fullDeviceWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      width: fullDeviceWidth,
      child: SlideTransition(
        position: _offsetAnimation,
        child: Container(
          color: Colors.green,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("${widget.workoutOfToday}"),
              // const Text("25KG"),
            ],
          ),
        ),
      ),
    );
  }

  BottomButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // FilledButton(
        //   onPressed: () {
        //     handleStartStop();
        //     stopwatch.reset();
        //     // ToDo: Move to next Set
        //   },
        //   child: const Text("타이머 리셋"),
        // ),
        FilledButton(
          onPressed: () {
            setState(() {
              if (bPage1Visible) {
                _offsetAnimationPage1 = Tween<Offset>(
                  begin: Offset(0, 0),
                  end: Offset(-1.0, 0.0),
                ).animate(_animationController);

                _offsetAnimationPage2 = Tween<Offset>(
                  begin: Offset(1.0, 0.0),
                  end: Offset(0, 0),
                ).animate(_animationController);
              } else {
                _offsetAnimationPage1 = Tween<Offset>(
                  begin: Offset(1.0, 0.0),
                  end: Offset(0, 0),
                ).animate(_animationController);

                _offsetAnimationPage2 = Tween<Offset>(
                  begin: Offset(0, 0),
                  end: Offset(-1.0, 0.0),
                ).animate(_animationController);
              }
              bPage1Visible = !bPage1Visible;
              _animationController.forward(from: 0.0);
            });
          },
          child: const Text("완료"),
        ),
      ],
    );
  }

  ShowStopWatch() {
    var milli = stopwatch.elapsed.inMilliseconds;

    // String milliseconds = (milli % 1000)
    //     .toString()
    //     .padLeft(3, "0"); // this one for the miliseconds
    String seconds = ((milli ~/ 1000) % 60)
        .toString()
        .padLeft(2, "0"); // this is for the second
    String minutes = ((milli ~/ 1000) ~/ 60)
        .toString()
        .padLeft(2, "0"); // this is for the minute

    return Text("$minutes:$seconds");
  }

  ShowGetReadyPopup() {
    if (bShowReadyPopup) {
      var milli = stopwatch.elapsed.inMilliseconds;

      int seconds = (milli ~/ 1000) % 60;
      int countDown = 10 - seconds;
      String readyString = "준비하세요. $countDown 초 뒤에 시작합니다.";

      if (countDown == 0) {
        bShowReadyPopup = false;
        stopwatch.reset();
      }
      return Container(
        color: Colors.red,
        child: Text(readyString),
      );
    }
    return;
  }
}
