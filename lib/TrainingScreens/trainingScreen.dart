import 'dart:async';

import 'package:flutter/material.dart';

import '../homeScreen.dart';
import '../globals/globalPreferenceController.dart';
import '../globals/globalSQLDB.dart';
import '../globals/globalVariables.dart';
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
  int curRoutineIdx = 0;
  bool _bRoutineFinish = false;

  final int _curWeek =
      int.parse(PreferenceController.getString('WEEKNUMBER', '0'));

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
      if (widget.weightList[curRoutineIdx] == 0) {
        contentOfPage += "휴식 시간입니다.";
      } else {
        if (curRoutineIdx <= 5) {
          contentOfPage += "워밍업 세트입니다.\n";
        } else if (6 <= curRoutineIdx && curRoutineIdx <= 9) {
          contentOfPage += "메인 세트입니다.\n";
        } else if (10 <= curRoutineIdx && curRoutineIdx <= 11) {
          contentOfPage += "PR 세트입니다.\n";
        } else if (12 <= curRoutineIdx && curRoutineIdx <= 17) {
          contentOfPage += "Joker 세트입니다.\n";
        }
        //
        // String workoutProgram = PreferenceController.getString('WORKOUTPROGRAM', "FSL");
        // if (workoutProgram == "FSL"){}
        // else if (12 <= curRoutineIdx && curRoutineIdx <= 17) {
        //   contentOfPage += "Joker 세트입니다.\n";
        // }

        contentOfPage +=
            "${widget.weightList[curRoutineIdx]}kg * ${GlobalVariables.get_setCounter()[_curWeek][curRoutineIdx]}번";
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
            if (_bRoutineFinish == false) {
              if (widget.weightList[curRoutineIdx] != 0) {
                setHistoryData(widget.historyData);
                await GlobalSQLDB.updateHistoryData(
                    widget.historyData); // 데이터 넣기
                // await Global
              }
              setState(() {
                setPageSlideAnimation(bPage1Visible);
                bPage1Visible = !bPage1Visible;
                _animationController.forward(from: 0.0);
              });

              // print("\n\nIdx Check");
              // print(_curWeek);
              // print(GlobalVariables.get_setCounter()[_curWeek]);
              // print("${GlobalVariables.get_setCounter()[_curWeek].length} / $curRoutineIdx");
              // print(GlobalVariables.get_setCounter()[_curWeek][curRoutineIdx]);
              if (GlobalVariables.get_setCounter()[_curWeek].length -1  >
                  curRoutineIdx) {
                curRoutineIdx++;
              } else {
                _bRoutineFinish = true;
              }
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

  void setHistoryData(HistoryData historyData) {
    int newRoutineIdx = curRoutineIdx ~/ 2;
    if (newRoutineIdx <= 2) {
      historyData.wh_SetInfo_WarmUp![newRoutineIdx] = true;
    } else if (3 <= newRoutineIdx && newRoutineIdx <= 4) {
      historyData.wh_SetInfo_Main![newRoutineIdx - 3] = true;
    } else if (newRoutineIdx == 5) {
      historyData.wh_SetInfo_PR = true;
    } else if (6 <= newRoutineIdx && newRoutineIdx <= 8) {
      historyData.wh_SetInfo_Joker![newRoutineIdx - 6] = true;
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
    print("addRoutineCompleteMessage");
    print("bViewIdentifierPage1 = $bViewIdentifierPage1 / bPage1Visible = $bPage1Visible");
    if (bViewIdentifierPage1 == true) {
      contentOfPage1 =
          (bPage1Visible == true) ? contentOfPage : "$contentOfPage1\n수행완료";

      print("_bRoutineFinish = $_bRoutineFinish / contentOfPage1 = $contentOfPage1");
      return contentOfPage1;
    } else {
      contentOfPage2 =
          (bPage1Visible == false) ? contentOfPage : "$contentOfPage2\n수행완료";

      print("_bRoutineFinish = $_bRoutineFinish / contentOfPage2 = $contentOfPage2");
      return contentOfPage2;
    }
  }
}
