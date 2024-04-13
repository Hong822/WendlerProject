import 'dart:async';

import 'package:flutter/material.dart';

import '../homeScreen.dart';
import '../globals/globalSQLDB.dart';
import '../sqlData/dataModel.dart';

class TrainingHomeScreen extends StatefulWidget {
  final String workoutOfToday;
  final List<dynamic> warmingUpSet;
  final List<dynamic> mainSet;
  final List<dynamic> prSet;
  final List<dynamic> jokerSet;
  final List<dynamic> deLoadingSet;
  final List<dynamic> extraSet;
  final HistoryData historyData;

  const TrainingHomeScreen({
    Key? key,
    required this.workoutOfToday,
    required this.warmingUpSet,
    required this.mainSet,
    required this.prSet,
    required this.jokerSet,
    required this.deLoadingSet,
    required this.extraSet,
    required this.historyData,
  }) : super(key: key);

  @override
  State<TrainingHomeScreen> createState() => _TrainingHomeScreenState();
}

enum Routine { warmingUp, main, pr, joker, extra, rest }

Routine nextRoutine(Routine curRoutine) {
  final int index = curRoutine.index;
  final List<Routine> values = Routine.values;
  if (index < values.length - 1) {
    return values[index + 1];
  }
  // 다음 값이 없을 경우 현재 값 그대로 반환
  return curRoutine;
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
  bool bPage1Visible = true;
  String contentOfPage1 = "";
  String contentOfPage2 = "";

  Routine curRoutine = Routine.warmingUp;
  Routine prevRoutine = Routine.warmingUp;
  int curSetCnt = 0;
  bool _bRoutineFinish = false;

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

  Widget trainingView(
      Animation<Offset> offsetAnimation, bool bViewIdentifierPage1) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double fullDeviceWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      width: fullDeviceWidth,
      child: SlideTransition(
        position: offsetAnimation,
        child: Container(
          color: (bViewIdentifierPage1 == true) ? Colors.green : Colors.blue,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _getRoutineContent(bViewIdentifierPage1),
                textAlign: TextAlign.center,
              ),
              // const Text("25KG"),
            ],
          ),
        ),
      ),
    );
  }

  String _getRoutineContent(bool bViewIdentifierPage1) {
    // if (_bRoutineFinish == false) {
    String contentOfPage = "${widget.workoutOfToday}\n";

    // print("\n\nRoutine Content Check - Page1 is $bViewIdentifierPage1");
    // print("${widget.weightList}");
    // print("${widget.weightList.length}");
    // print("$curRoutineIdx");
    // print("${widget.weightList[curRoutineIdx]}\n");
    if (curRoutine == Routine.rest) {
      contentOfPage += "휴식 시간입니다.";
    } else {
      if (curRoutine == Routine.warmingUp) {
        contentOfPage += getRoutineString(widget.warmingUpSet, curSetCnt);
      } else if (curRoutine == Routine.main) {
        contentOfPage += getRoutineString(widget.mainSet, curSetCnt);
      } else if (curRoutine == Routine.pr) {
        contentOfPage += getRoutineString(widget.prSet, curSetCnt);
      } else if (curRoutine == Routine.joker) {
        contentOfPage += getRoutineString(widget.jokerSet, curSetCnt);
      } else if (curRoutine == Routine.extra) {
        contentOfPage += getRoutineString(widget.extraSet, curSetCnt);
      }
    }
    return addRoutineCompleteMessage(contentOfPage, bViewIdentifierPage1);
    // } else {
    //   print("오늘의 운동을 완료하였습니다. 오늘도 더 강해졌습니다.");
    //   return "오늘의 운동을 완료하였습니다. 오늘도 더 강해졌습니다.";
    // }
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
            setNextRoutine();
            if (_bRoutineFinish == false) {
              if (curRoutine != Routine.rest) {
                prevRoutine = curRoutine;
                curRoutine = Routine.rest;

                setHistoryData(widget.historyData, curSetCnt);
                await GlobalSQLDB.updateHistoryData(
                    widget.historyData); // 데이터 넣기
                curSetCnt++;
              } else {
                if (isRoutineFinish() == true) {
                  curRoutine = nextRoutine(prevRoutine);
                  _bRoutineFinish = (curRoutine == Routine.rest)? true : false;
                  curSetCnt = 0;
                } else {
                  curRoutine = prevRoutine;
                }
              }
              setState(() {
                setPageSlideAnimation(bPage1Visible);
                bPage1Visible = !bPage1Visible;
                _animationController.forward(from: 0.0);
              });
            } else {
              Navigator.push<dynamic>(
                context,
                MaterialPageRoute<dynamic>(
                  builder: (BuildContext context) => const HomeScreen(),
                ),
              );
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
    if (curRoutine == Routine.warmingUp) {
      historyData.wh_SetInfo_WarmUp![setCnt] = true;
    } else if (curRoutine == Routine.main) {
      historyData.wh_SetInfo_Main![setCnt] = true;
    } else if (curRoutine == Routine.pr) {
      historyData.wh_SetInfo_PR = true;
    } else if (curRoutine == Routine.joker) {
      historyData.wh_SetInfo_Joker![setCnt] = true;
    }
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

  String addRoutineCompleteMessage(
      String contentOfPage, bool bViewIdentifierPage1) {
    if (bViewIdentifierPage1 == true) {
      contentOfPage1 =
          (bPage1Visible == true) ? contentOfPage : "$contentOfPage1\n수행완료";
      return contentOfPage1;
    } else {
      contentOfPage2 =
          (bPage1Visible == false) ? contentOfPage : "$contentOfPage2\n수행완료";
      return contentOfPage2;
    }
  }

  String getRoutineString(List routine, int curSetCnt) {
    String result = "${routine[curSetCnt][0]}입니다.\n";
    result += "${routine[curSetCnt][1]}kg, ${routine[curSetCnt][2]}번";
    return result;
  }

  bool isRoutineFinish() {
    bool bResult = true;
    if (prevRoutine == Routine.warmingUp) {
      bResult = (widget.warmingUpSet.length > curSetCnt) ? false : true;
    } else if (prevRoutine == Routine.main) {
      bResult = (widget.mainSet.length > curSetCnt) ? false : true;
    } else if (prevRoutine == Routine.pr) {
      bResult = (widget.prSet.length > curSetCnt) ? false : true;
    } else if (prevRoutine == Routine.joker) {
      bResult = (widget.jokerSet.length > curSetCnt) ? false : true;
    } else if (prevRoutine == Routine.extra) {
      bResult = (widget.extraSet.length > curSetCnt) ? false : true;
    }
    return bResult;
  }

  void setNextRoutine() {
    if (prevRoutine == Routine.warmingUp) {
      bResult = (widget.warmingUpSet.length > curSetCnt) ? false : true;
    } else if (prevRoutine == Routine.main) {
      bResult = (widget.mainSet.length > curSetCnt) ? false : true;
    } else if (prevRoutine == Routine.pr) {
      bResult = (widget.prSet.length > curSetCnt) ? false : true;
    } else if (prevRoutine == Routine.joker) {
      bResult = (widget.jokerSet.length > curSetCnt) ? false : true;
    } else if (prevRoutine == Routine.extra) {
      bResult = (widget.extraSet.length > curSetCnt) ? false : true;
    }
  }
}
