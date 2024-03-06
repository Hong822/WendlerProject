import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wendler_fitness/globals.dart';

import '../HomeScreen.dart';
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
      // begin: Offset.zero,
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

  Widget trainingView(Animation<Offset> offsetAnimation, bool bPage1) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double fullDeviceWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      width: fullDeviceWidth,
      child: SlideTransition(
        position: offsetAnimation,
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
    if (_bRoutineFinish == false) {
      print("curRoutineIdx = $curRoutineIdx");
      print("weight = ${widget.weightList[curRoutineIdx]}");
      print(widget.weightList);
      String contentOfPage = "${widget.workoutOfToday}\n";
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
    } else {
      return "오늘의 운동을 완료하였습니다. 오늘도 더 강해졌습니다.";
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
            if (_bRoutineFinish == false) {
              if (widget.weightList[curRoutineIdx] != 0) {
                setHistoryData(widget.historyData);
                await GlobalSQLDB.updateHistoryData(
                    widget.historyData); // 데이터 넣기
                // await Global
              }
              setState(() {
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
                bPage1Visible = !bPage1Visible;
                _animationController.forward(from: 0.0);
              });

              if (GlobalVariables.get_setCounter()[_curWeek].length - 2 >
                  curRoutineIdx)
                curRoutineIdx++;
              else {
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
    if (curRoutineIdx == 0) {
      historyData.wh_SetInfo_WarmUp![0] = true;
    } else if (curRoutineIdx == 2) {
      historyData.wh_SetInfo_WarmUp![1] = true;
    } else if (curRoutineIdx == 4) {
      historyData.wh_SetInfo_WarmUp![2] = true;
    } else if (curRoutineIdx == 6) {
      historyData.wh_SetInfo_Main![0] = true;
    } else if (curRoutineIdx == 8) {
      historyData.wh_SetInfo_Main![1] = true;
    } else if (curRoutineIdx == 10) {
      historyData.wh_SetInfo_PR = true;
    } else if (curRoutineIdx == 12) {
      historyData.wh_SetInfo_Joker![0] = true;
    } else if (curRoutineIdx == 14) {
      historyData.wh_SetInfo_Joker![1] = true;
    } else if (curRoutineIdx == 16) {
      historyData.wh_SetInfo_Joker![2] = true;
    }
  }
}
