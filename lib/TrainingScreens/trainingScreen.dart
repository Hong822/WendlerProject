import 'dart:async';

import 'package:flutter/material.dart';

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

  // Page setup Variables
  bool bP1Visible = true;
  int curRoutineIdx = 0;
  String contentOfPage1 = "";
  String contentOfPage2 = "";
  bool bUpdateNeeded = true;
  final bool _bRoutineFinish = false;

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
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(_animationController);

    _offsetAnimationPage2 = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: const Offset(1.0, 0.0),
    ).animate(_animationController);
  }

  @override
  void initState() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _animationController?.addListener(
      () {
        // print([${_animationController?.status}] ${_animationController?.value}");
        if (_animationController?.status == AnimationStatus.completed) {
          // print("Animation Finish / (${DateTime.now().difference(StartTick!).inMilliseconds})");
          print("Animation Finish");
        }
      },
    );
    settingAnimation();
    _animationController.forward();

    settingStopwatch();
    // handleStartStop();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
                  trainingView(_offsetAnimationPage1, true),
                  trainingView(_offsetAnimationPage2, false),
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

  Widget trainingView(Animation<Offset> offsetAnimation, bool isPage1) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double fullDeviceWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      width: fullDeviceWidth,
      child: SlideTransition(
        position: offsetAnimation,
        child: Container(
          color: (isPage1 == true) ? Colors.green : Colors.blue,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _getRoutineContent(isPage1),
                textAlign: TextAlign.center,
              ),
              // const Text("25KG"),
            ],
          ),
        ),
      ),
    );
  }

  String _getRoutineContent(bool isPage1) {
    if (bUpdateNeeded) {
      String contentOfPage = "${widget.workoutOfToday}\n";
      contentOfPage += setContentOfPage(
          isPage1, (isPage1) ? curRoutineIdx : ++curRoutineIdx);
      if (isPage1) {
        contentOfPage1 = contentOfPage;
      } else {
        contentOfPage2 = contentOfPage;
      }
    }
    bUpdateNeeded = (isPage1 == false) ? false : true;
    if (isPage1) {
      return contentOfPage1;
    } else {
      return contentOfPage2;
    }
    // return addRoutineCompleteMessage(contentOfPage, isPage1);
    // } else {
    //   print("오늘의 운동을 완료하였습니다. 오늘도 더 강해졌습니다.");
    //   return "오늘의 운동을 완료하였습니다. 오늘도 더 강해졌습니다.";
    // }
  }

  String setContentOfPage(bool isPage1, int targetRoutineIdx) {
    String contentOfPage = "";
    String tempStr = "\n";
    if (isPage1) {
      tempStr += "첫번째 페이지";
      tempStr += (bP1Visible) ? " (보임)" : " (안 보임)";
    } else {
      tempStr += "두번째 페이지";
      tempStr += (bP1Visible) ? " (안 보임)" : " (보임)";
    }
    tempStr += "\ncurRoutineIdx: $curRoutineIdx";
    tempStr += "\n\n";
    contentOfPage += tempStr;
    contentOfPage += "${widget.totalSet[targetRoutineIdx][0]}입니다.\n";
    contentOfPage +=
        "${widget.totalSet[targetRoutineIdx][1]}kg, ${widget.totalSet[targetRoutineIdx][2]}번";

    print("============");
    print(contentOfPage);
    print("============");

    return contentOfPage;
  }

  String addRoutineCompleteMessage(String contentOfPage, bool isPage1) {
    print("$isPage1 / $bP1Visible");
    print("$contentOfPage");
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
                setPageSlideAnimation(bP1Visible);
                _animationController.forward(from: 0.0);
              });

              bP1Visible = !bP1Visible;
              if (bP1Visible) {
                bUpdateNeeded = true;
                curRoutineIdx++;
              } else {
                bUpdateNeeded = false;
              }
            }
            // if (_bRoutineFinish == false) {
            //   if (curRoutine != Routine.rest) {
            //     prevRoutine = curRoutine;
            //     curRoutine = Routine.rest;
            //
            //     setHistoryData(widget.historyData, curSetCnt);
            //     await GlobalSQLDB.updateHistoryData(
            //         widget.historyData); // 데이터 넣기
            //     curSetCnt++;
            //   } else {
            //     if (isRoutineFinish() == true) {
            //       curRoutine = nextRoutine(prevRoutine);
            //       _bRoutineFinish = (curRoutine == Routine.rest) ? true : false;
            //       curSetCnt = 0;
            //     } else {
            //       curRoutine = prevRoutine;
            //     }
            //   }
            //   setState(() {
            //     setPageSlideAnimation(bP1Visible);
            //     bP1Visible = !bP1Visible;
            //     _animationController.forward(from: 0.0);
            //   });
            // }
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

  void setPageSlideAnimation(bool bPage1Visible) {
    if (bPage1Visible) {
      _offsetAnimationPage1 = Tween<Offset>(
        begin: const Offset(0, 0),
        end: const Offset(-1.0, 0.0),
      ).animate(_animationController);

      _offsetAnimationPage2 = Tween<Offset>(
        begin: const Offset(1.0, 0.0),
        end: const Offset(0, 0),
      ).animate(_animationController);
    } else {
      _offsetAnimationPage1 = Tween<Offset>(
        begin: const Offset(1.0, 0.0),
        end: const Offset(0, 0),
      ).animate(_animationController);

      _offsetAnimationPage2 = Tween<Offset>(
        begin: const Offset(0, 0),
        end: const Offset(-1.0, 0.0),
      ).animate(_animationController);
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
}
