import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wendler_fitness/TrainingScreens/trainingView.dart';

import '../globals/globalSQLDB.dart';
import '../homeScreen.dart';
import '../sqlData/dataModel.dart';

class TrainingHomeScreen extends StatefulWidget {
  final String workoutOfToday;
  final List<dynamic> totalSet;
  final HistoryData historyData;

  const TrainingHomeScreen({
    Key? key,
    required this.workoutOfToday,
    required this.totalSet,
    required this.historyData,
  }) : super(key: key);

  @override
  State<TrainingHomeScreen> createState() => _TrainingHomeScreenState();
}

class _TrainingHomeScreenState extends State<TrainingHomeScreen>
    with TickerProviderStateMixin {
  // Timer Variables
  late Stopwatch stopwatch;
  late Timer t;
  bool bShowReadyPopup = false;

  // Animation Variables
  late AnimationController _animationController;
  late Animation<Offset> _offsetAnimationPage1;
  late Animation<Offset> _offsetAnimationPage2;

  static const double animationStart = 1.0;
  static const double animationGap = 1.0;

  // Page setup Variables
  bool bP1Visible = false;
  int idxOfLastPage = 0;
  String contentOfPage1 = "";
  String contentOfPage2 = "";

  void handleStartStop() {
    print(stopwatch.isRunning ? "Stop" : "Start");
    stopwatch.isRunning ? stopwatch.stop() : stopwatch.start();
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

  void initAnimationSetting() {
    _offsetAnimationPage1 = Tween<Offset>(
      begin: const Offset(animationStart, 0.0),
      end: const Offset(animationStart - animationGap, 0.0),
    ).animate(_animationController);

    _offsetAnimationPage2 = Tween<Offset>(
      begin: const Offset(animationStart, 0.0),
      end: const Offset(animationStart, 0.0),
    ).animate(_animationController);
  }

  @override
  void initState() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _animationController.addListener(
      () {
        // print(
        //     "[${_animationController?.status}] ${_animationController?.value}");
        if (_animationController.status == AnimationStatus.completed) {
          // print("Animation Finish / (${DateTime.now().difference(StartTick!).inMilliseconds})");
          print("Animation Finish");
          switchVisiblePage();
        }
      },
    );
    initAnimationSetting();
    setPageContent();
    _animationController.forward();
    settingStopwatch();
    // handleStartStop();
    print("init");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    print("build");
    double statusBar = MediaQuery.of(context).viewPadding.top;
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
                  TrainingView(
                    offsetAnimation: _offsetAnimationPage1,
                    isPage1: true,
                    content: contentOfPage1,
                  ),
                  TrainingView(
                    offsetAnimation: _offsetAnimationPage2,
                    isPage1: false,
                    content: contentOfPage2,
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 50,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                showStopWatch(),
                bottomButton(),
              ],
            )
          ],
        ),
      ),
    );
  }

  String addRoutineCompleteMessage(String contentOfPage, bool isPage1) {
    print("$isPage1 / $bP1Visible");
    print(contentOfPage);
    if (isPage1 == true) {
      contentOfPage1 =
          (bP1Visible == true) ? contentOfPage : "$contentOfPage1\n수행완료";
      return contentOfPage1;
    } else {
      contentOfPage2 =
          (bP1Visible == false) ? contentOfPage : "$contentOfPage2\n수행완료";
      return contentOfPage2;
    }
  }

  bottomButton() {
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
          onPressed: () async {
            if (_animationController.status != AnimationStatus.completed) {
              return;
            }
            // setHistoryData(widget.historyData, curSetCnt);
            await GlobalSQLDB.updateHistoryData(widget.historyData); // 데이터 넣기

            if (isFinish()) {
              Navigator.push<dynamic>(
                context,
                MaterialPageRoute<dynamic>(
                  builder: (BuildContext context) => const HomeScreen(),
                ),
              );
            } else {
              setState(() {
                setPageSlideAnimation();
                idxOfLastPage++;
                setPageContent();
                _animationController.forward(from: 0.0);
              });
            }
          },
          child: const Text("완료"),
        ),
      ],
    );
  }

  showStopWatch() {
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

  showGetReadyPopup() {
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

  void setHistoryData(HistoryData historyData, int setCnt) {
    // if (curRoutine == Routine.warmingUp) {
    //   historyData.wh_SetInfo_WarmUp![setCnt] = true;
    // } else if (curRoutine == Routine.main) {
    //   historyData.wh_SetInfo_Main![setCnt] = true;
    // } else if (curRoutine == Routine.pr) {
    //   historyData.wh_SetInfo_PR = true;
    // } else if (curRoutine == Routine.joker) {
    //   historyData.wh_SetInfo_Joker![setCnt] = true;
    // }
  }

  void setPageSlideAnimation() {
    final beginOffset1 = bP1Visible
        ? const Offset(animationStart - animationGap, 0)
        : const Offset(animationStart, 0.0);
    final endOffset1 = bP1Visible
        ? const Offset(animationStart - (animationGap * 2), 0.0)
        : const Offset(animationStart - animationGap, 0);

    final beginOffset2 = bP1Visible
        ? const Offset(animationStart, 0.0)
        : const Offset(animationStart - animationGap, 0);
    final endOffset2 = bP1Visible
        ? const Offset(animationStart - animationGap, 0)
        : const Offset(animationStart - (animationGap * 2), 0.0);

    _offsetAnimationPage1 = Tween<Offset>(begin: beginOffset1, end: endOffset1)
        .animate(_animationController);
    _offsetAnimationPage2 = Tween<Offset>(begin: beginOffset2, end: endOffset2)
        .animate(_animationController);
  }

  void setPageContent() {
    String content = "${widget.workoutOfToday}\n";
    content += "${widget.totalSet[idxOfLastPage][0]}입니다.\n";
    content += "${widget.totalSet[idxOfLastPage][1]}kg\n";
    content += "${widget.totalSet[idxOfLastPage][2]}번";

    if (bP1Visible) {
      contentOfPage2 = content;
    } else {
      contentOfPage1 = content;
    }
  }

  bool isFinish() {
    bool bResult = false;
    return bResult;
  }

  bool isRoutineFinish() {
    bool bResult = true;
    // if (prevRoutine == Routine.warmingUp) {
    //   bResult = (widget.warmingUpSet.length > curSetCnt) ? false : true;
    // } else if (prevRoutine == Routine.main) {
    //   bResult = (widget.mainSet.length > curSetCnt) ? false : true;
    // } else if (prevRoutine == Routine.pr) {
    //   bResult = (widget.prSet.length > curSetCnt) ? false : true;
    // } else if (prevRoutine == Routine.joker) {
    //   bResult = (widget.jokerSet.length > curSetCnt) ? false : true;
    // } else if (prevRoutine == Routine.extra) {
    //   bResult = (widget.extraSet.length > curSetCnt) ? false : true;
    // }
    return bResult;
  }

  void switchVisiblePage() {
    print("switchVisiblePage");
    bP1Visible = !bP1Visible;
    // curRoutineIdx++;
    // setContentOfPage();
  }
}
