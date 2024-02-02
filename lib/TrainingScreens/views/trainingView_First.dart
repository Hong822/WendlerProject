import 'dart:async';

import 'package:flutter/material.dart';

class TrainingView extends StatefulWidget {
  final List<int> weightList;
  final String workoutOfToday;
  final Animation<Offset> enterAnimation;
  final Animation<Offset> exitAnimation;
  final AnimationController animationController;

  const TrainingView({
    Key? key,
    required this.weightList,
    required this.workoutOfToday,
    required this.enterAnimation,
    required this.exitAnimation,
    required this.animationController,
  }) : super(key: key);

  @override
  State<TrainingView> createState() => _TrainingViewState();
}

class _TrainingViewState extends State<TrainingView> {
  late Animation<Offset> _enterAnimation;
  late Animation<Offset> _exitAnimation;
  late Stopwatch stopwatch;
  late Timer t;
  bool bShowReadyPopup = false;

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
  //
  // void settingAnimation() {
  //   Tween<Offset> enterTransition =
  //       Tween<Offset>(begin: const Offset(1, 0), end: const Offset(0, 0));
  //   _enterAnimation = enterTransition.animate(
  //     CurvedAnimation(
  //       parent: widget.animationController,
  //       curve: const Interval(
  //         0.0,
  //         0.5,
  //         curve: Curves.fastOutSlowIn,
  //       ),
  //     ),
  //   );
  //
  //   Tween<Offset> exitTransition =
  //       Tween<Offset>(begin: const Offset(0, 0), end: const Offset(1, 0));
  //   _exitAnimation = exitTransition.animate(
  //     CurvedAnimation(
  //       parent: widget.animationController,
  //       curve: const Interval(
  //         0.5,
  //         1.0,
  //         curve: Curves.fastOutSlowIn,
  //       ),
  //     ),
  //   );
  // }

  @override
  void initState() {
    super.initState();

    settingStopwatch();
    // settingAnimation();
  }

  @override
  Widget build(BuildContext context) {
    // print("Trainving View");
    double fullDeviceWidth = MediaQuery.of(context).size.width;
    return Container(
      color: Colors.red,
    );
    return SlideTransition(
      position: _enterAnimation,
      child: SlideTransition(
        position: _exitAnimation,
        child: SizedBox(
          width: fullDeviceWidth,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("${widget.workoutOfToday}"),
                  const Text("25KG"),
                  ShowStopWatch(),
                  // FilledButton(
                  //   onPressed: () {
                  //     stopwatch.reset();
                  //     handleStartStop();
                  //     bShowReadyPopup = true;
                  //   },
                  //   child: Text("시작"),
                  // ),
                  FilledButton(
                    onPressed: () {
                      handleStartStop();
                      stopwatch.reset();
                      // ToDo: Move to next Set
                    },
                    child: const Text("완료"),
                  ),
                ],
              ),
              // if (bShowReadyPopup) ShowGetReadyPopup(),
            ],
          ),
        ),
      ),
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
