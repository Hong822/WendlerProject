import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:wendler_fitness/globals.dart';

import '../sqlData/dataModel.dart';

class TrainingHomeScreen extends StatefulWidget {
  final List<int> weightList;
  final String workoutOfToday;
  final HistoryData historyData;

  const TrainingHomeScreen({
    Key? key,
    required this.weightList,
    required this.workoutOfToday,
    required this.historyData,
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

  String contentOfPage1 = "";
  String contentOfPage2 = "";
  int curRoutineIdx = 0;

  int _curWeek = int.parse(PreferenceController.getString('WEEKNUMBER', '0'));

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
    // t = Timer.periodic(
    //   const Duration(milliseconds: 100),
    //   (timer) {
    //     setState(() {});
    //   },
    // );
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
      duration: const Duration(seconds: 1),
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
    // handleStartStop();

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
                  trainingView(_offsetAnimationPage1, true),
                  trainingView(_offsetAnimationPage2, false),
                ],
              ),
            ),
            SizedBox(
              height: 50,
            ),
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

  Widget trainingView(Animation<Offset> _offsetAnimation, bool bPage1) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double fullDeviceWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      width: fullDeviceWidth,
      child: SlideTransition(
        position: _offsetAnimation,
        child: Container(
          color: (bPage1 == true) ? Colors.green : Colors.blue,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _getRoutineContent(bPage1),
                textAlign: TextAlign.center,
              ),
              // const Text("25KG"),
            ],
          ),
        ),
      ),
    );
  }

  String _getRoutineContent(bool bPage1) {
    String contentOfPage = "${widget.workoutOfToday}\n";
    if (widget.weightList[curRoutineIdx] == 0) {
      contentOfPage += "휴식 시간입니다.";
    } else {
      if (curRoutineIdx < 6) {
        contentOfPage += "워밍업 세트입니다.\n";
      } else if (6 <= curRoutineIdx && curRoutineIdx < 10) {
        contentOfPage += "메인 세트입니다.\n";
      } else if (10 <= curRoutineIdx && curRoutineIdx < 13) {
        contentOfPage += "PR 세트입니다.\n";
      } else if (13 <= curRoutineIdx && curRoutineIdx < 19) {
        contentOfPage += "Joker 세트입니다.\n";
      }
      contentOfPage +=
          "${widget.weightList[curRoutineIdx]} * ${GlobalVariables.get_setCounter()[_curWeek][curRoutineIdx]}";
    }

    print("bPage1 = $bPage1, bPage1Visible = $bPage1Visible");
    print(contentOfPage);

    if (bPage1 == true) {
      return contentOfPage1 =
          (bPage1Visible == true) ? contentOfPage : "$contentOfPage1\n수행완료";
    } else {
      return contentOfPage2 =
          (bPage1Visible == false) ? contentOfPage : "$contentOfPage2\n수행완료";
    }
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
            if (GlobalVariables.get_setCounter()[_curWeek].length - 2 >
                curRoutineIdx) curRoutineIdx++;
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
