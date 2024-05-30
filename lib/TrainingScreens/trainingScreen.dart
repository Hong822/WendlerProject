import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wendler_fitness/TrainingScreens/trainingView.dart';
import 'package:wendler_fitness/globals/globalVariables.dart';

import '../globals/globalPreferenceController.dart';
import '../globals/globalSQLDB.dart';
import '../globals/globalUtils.dart';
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
  String contentOfPage1 = "";
  String contentOfPage2 = "";

  int curRoutineIdx = 0;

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
            await updateHistoryData();
            await determineNextScreen();
          },
          child: const Text("완료"),
        ),
      ],
    );
  }

  Future<void> determineNextScreen() async {
    if (await isFinish()) {
      Navigator.push<dynamic>(
        context,
        MaterialPageRoute<dynamic>(
          builder: (BuildContext context) => const HomeScreen(),
        ),
      );
    } else {
      setState(() {
        setPageSlideAnimation();
        curRoutineIdx++;
        setPageContent();
        _animationController.forward(from: 0.0);
      });
    }
  }

  Future<bool> isFinish() async {
    bool bResult = false;

    int nextIdx = curRoutineIdx + 1;
    if (widget.totalSet[nextIdx][0] == "Finish") {
      curRoutineIdx = 0; // 루틴을 다시 처음부터 하도록 초기화 한다.
      bResult = true;
    } else if (widget.totalSet[nextIdx][0] == "FinishCheck") {
      String contentString = "그만 하시겠습니까?\n";
      contentString += "남은 루틴\n";

      int? response;
      if (curRoutineIdx == 5) {
        response = await Util().showButtonPopup(
          context,
          "종료",
          contentString += "조커세트\n추가 세트",
          ["그만하기", "조커 세트로 이동", "추가 세트로 이동"],
        );
      } else {
        response = await Util().showButtonPopup(
          context,
          "종료",
          contentString += "추가 세트",
          ["그만하기", "추가 세트로 이동"],
        );
      }

      if (response == 0) {
        // 종료
        GlobalVariables.setIdxForResume(curRoutineIdx + 1);
        bResult = true;
      } else if (response == 1) {
        // 바로 다음 셋으로 이동 (Joker or 추가세트)
        curRoutineIdx++;
        bResult = false;
      } else {
        // 추가셋으로 건너뛰기
        curRoutineIdx += 5;
        bResult = false;
      }
    }

    if (bResult && GlobalVariables.isFirstWorkout()) {
      int weekNum = int.parse(PreferenceController.getString('WEEKNUMBER', ""));
      PreferenceController.setString('WEEKNUMBER', (weekNum + 1).toString());

      int dayNum =
          int.parse(PreferenceController.getString('LASTDAYNUMBER', ""));
      PreferenceController.setString('LASTDAYNUMBER', (dayNum + 1).toString());

      // 처음하는 운동이 끝났다. 다음부터는 처음이 아닌 걸로 설정해두자
      GlobalVariables.setFirstWorkout(false);
    }
    return bResult;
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
    String content = "";

    if (widget.totalSet[curRoutineIdx][0] == "FinishCheck" ||
        widget.totalSet[curRoutineIdx][0] == "Finish") {
      content = "루틴을 선택해주세요";
    } else {
      content = "${widget.workoutOfToday}\n";
      content += "${widget.totalSet[curRoutineIdx][0]}입니다.\n";
      content += "${widget.totalSet[curRoutineIdx]?[1]}kg\n";
      content += "${widget.totalSet[curRoutineIdx]?[2]}번";
    }

    (bP1Visible == false) ? contentOfPage1 = content : contentOfPage2 = content;
  }

  void switchVisiblePage() {
    print("switchVisiblePage");
    bP1Visible = !bP1Visible;
    // curRoutineIdx++;
    // setContentOfPage();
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

  updateHistoryData() async {
    setHistoryData(widget.historyData);
    await GlobalSQLDB.updateHistoryData(widget.historyData); // 데이터 넣기
  }

  void setHistoryData(HistoryData historyData) {
    if (0 <= curRoutineIdx && curRoutineIdx <= 2) {
      historyData.wh_SetInfo_WarmUp![curRoutineIdx] = true;
    } else if (3 <= curRoutineIdx && curRoutineIdx <= 4) {
      historyData.wh_SetInfo_Main![curRoutineIdx - 3] = true;
    } else if (curRoutineIdx == 5) {
      historyData.wh_SetInfo_PR = true;
    } else if (7 <= curRoutineIdx && curRoutineIdx <= 9) {
      historyData.wh_SetInfo_Joker![curRoutineIdx - 7] = true;
    } else if (11 <= curRoutineIdx && curRoutineIdx <= 15) {
      historyData.wh_SetInfo_Joker![curRoutineIdx - 11] = true;
    }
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
}
