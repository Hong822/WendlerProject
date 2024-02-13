import 'package:flutter/material.dart';
import 'package:wendler_fitness/TrainingScreens/TrainingHomeScreen.dart';
import 'package:intl/intl.dart';
import 'globals.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<int> _weightList;
  late String _workoutOfToday;
  late int _today;
  late int _curWeek;
  static List<List<int>> _setCounter = GlobalVariables.get_setCounter();

  @override
  void initState() {
    _retreiveTodayWorkoutRoutine();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double statusBar = MediaQuery.of(context).viewPadding.top;
    return Scaffold(
      body: Container(
        color: Colors.green,
        child: Padding(
          padding: EdgeInsets.only(top: statusBar),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: Icon(Icons.settings),
              ),
              getRoutineOfToday(),
              const Text(
                "나의 정보: 남, 70kg\n 벤치 100kg, \n 벤치, 밀프, 스쿼트, 데드\n B.B.B",
              ),
              OutlinedButton(
                onPressed: () {
                  GlobalVariables.openSQFDB(); // Open DB

                  Navigator.push<dynamic>(
                    context,
                    MaterialPageRoute<dynamic>(
                      // builder: (BuildContext context) => HomeScreen(),
                      builder: (BuildContext context) => TrainingHomeScreen(
                          weightList: _weightList,
                          workoutOfToday: _workoutOfToday),
                    ),
                  );
                },
                child: const Text("운동 시작"),
              ),
              OutlinedButton(
                onPressed: () {
                  // Navigator.push<dynamic>(
                  //   context,
                  //   MaterialPageRoute<dynamic>(
                  //     // builder: (BuildContext context) => HomeScreen(),
                  //     builder: (BuildContext context) =>
                  //     const TrainingHomeScreen(),
                  //   ),
                  // );
                },
                child: const Text("이전 기록"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _retreiveTodayWorkoutRoutine() {
    _today = int.parse(PreferenceController.getString('LASTDAYNUMBER', '0'));
    _curWeek = int.parse(PreferenceController.getString('WEEKNUMBER', '0'));
    List<String> routineOrder =
        PreferenceController.getStringList('ROUTINEORDER');
    _workoutOfToday = routineOrder[_today];
    int rmOfTodayworkout = 0;

    if (_workoutOfToday == "SQUAT") {
      rmOfTodayworkout =
          int.parse(PreferenceController.getString('SQUAT_RM', '0'));
    } else if (_workoutOfToday == "MILPRESS") {
      rmOfTodayworkout =
          int.parse(PreferenceController.getString('MILITARYPRESS_RM', '0'));
    } else if (_workoutOfToday == "DEADLIFT") {
      rmOfTodayworkout =
          int.parse(PreferenceController.getString('DEADLIFT_RM', '0'));
    } else {
      // if (workoutOfToday == "BENCHPRESS")
      rmOfTodayworkout =
          int.parse(PreferenceController.getString('BENCHPRESS_RM', '0'));
    }

    const int weighStep = 5;
    int tm = Util().mRound(rmOfTodayworkout * 0.9, weighStep);

    List<List<double>> weightPercentage =
        GlobalVariables.get_weightPercentage();
    _weightList = List.filled(weightPercentage[_curWeek].length, 0);

    for (int i = 0; i < weightPercentage[_curWeek].length; i++) {
      _weightList[i] =
          Util().mRound(tm * weightPercentage[_curWeek][i], weighStep);
    }

    print("tm = $tm");
    print(rmOfTodayworkout);
    print(_weightList);
  }

  Widget getRoutineOfToday() {
    String returnString = "오늘은 ";
    if (_workoutOfToday == "SQUAT") {
      returnString += "스쿼트입니다.\n";
    } else if (_workoutOfToday == "MILPRESS") {
      returnString += "밀리터리 프레스입니다.\n";
    } else if (_workoutOfToday == "DEADLIFT") {
      returnString += "데드리프트입니다.\n";
    } else {
      // if (workoutOfToday == "BENCHPRESS")
      returnString += "벤치 프레스입니다.\n";
    }

    var f = NumberFormat('###,###,###', 'en_US');

    if (_curWeek % 3 == 0) {
    } else {
      int setCnt = 1;
      int _weightIdx = 0;
      for (_weightIdx; _weightIdx < 6; _weightIdx++) {
        if (_weightList[_weightIdx] == 0) continue;

        returnString +=
            "워밍업 $setCnt: ${f.format(_weightList[_weightIdx])}kg, ${_setCounter[_curWeek][_weightIdx]}세트\n";
        setCnt++;
      }

      setCnt = 1;
      for (_weightIdx; _weightIdx < 10; _weightIdx++) {
        if (_weightList[_weightIdx] == 0) continue;

        returnString +=
            "본세트 $setCnt: ${f.format(_weightList[_weightIdx])}kg, ${_setCounter[_curWeek][_weightIdx]}세트\n";
        setCnt++;
      }

      setCnt = 1;
      for (_weightIdx; _weightIdx < 12; _weightIdx++) {
        if (_weightList[_weightIdx] == 0) continue;
        returnString +=
            "PR세트: ${f.format(_weightList[_weightIdx])}kg, ${_setCounter[_curWeek][_weightIdx]}세트\n";
        setCnt++;
      }

      setCnt = 1;
      for (_weightIdx; _weightIdx < 18; _weightIdx++) {
        if (_weightList[_weightIdx] == 0) continue;
        returnString +=
            "조커세트 $setCnt: ${f.format(_weightList[_weightIdx])}kg, ${_setCounter[_curWeek][_weightIdx]}세트\n";
        setCnt++;
      }

      returnString +=
          "F.S.L: ${f.format(_weightList[_weightIdx])}kg, ${_setCounter[_curWeek][_weightIdx]}세트\n";

      _weightIdx++;
      returnString +=
          "S.S.L: ${f.format(_weightList[_weightIdx])}kg, ${_setCounter[_curWeek][_weightIdx]}세트\n";

      _weightIdx++;
      print(f.format(_weightList[_weightIdx]));
      returnString +=
          "B.B.B: ${f.format(_weightList[_weightIdx])}kg, ${_setCounter[_curWeek][_weightIdx]}세트\n";
    }

    return Text(
      returnString,
      textAlign: TextAlign.center,
    );
  }
}
