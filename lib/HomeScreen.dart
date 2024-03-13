import 'package:flutter/material.dart';
import 'package:wendler_fitness/TrainingScreens/TrainingHomeScreen.dart';
import 'package:intl/intl.dart';
import 'package:wendler_fitness/sqlData/dataModel.dart';
import 'globals.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<int> _weightList;
  late String _workoutOfToday;
  late final List<int> _rmList = List.filled(4, 0);
  late int _rmToday;

  late int _curDay;
  late int _curWeek;
  final List<List<int>> _setCounter = GlobalVariables.get_setCounter();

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
                onPressed: () async {
                  // await GlobalSQLDB.DeleteHistoryData(); // Open DB
                  await GlobalSQLDB.openSQFDB(); // Open DB

                  int rm4 = 0;
                  for (int i = 0; i < _rmList.length; i++) {
                    rm4 += _rmList[i];
                  }
                  int rm3 = rm4 - _rmList[1];

                  HistoryData newHistoryData = HistoryData(
                  id: await GlobalSQLDB.getLastHistoryData().id + 1,
                    date:
                        DateFormat('yyyy-MM-dd (EEEE)').format(DateTime.now()),
                    routine: _workoutOfToday,
                    weight: double.parse(
                        PreferenceController.getString('WEIGHT', '0')),
                    rm4: rm4,
                    rm3: rm3,
                    routineRM: _rmToday,
                    wh_Week: _curWeek,
                    wh_Day: _curDay,
                    wh_SetInfo_WarmUp: List.filled(3, false),
                    wh_SetInfo_Main: List.filled(2, false),
                    wh_SetInfo_PR: false,
                    wh_SetInfo_Joker: List.filled(3, false),
                    wh_Additional_Type: "", // ToDo: get Workout Type
                    wh_Additional_Set: List.filled(10, false),
                  );

                  await GlobalSQLDB.insertHistoryData(newHistoryData); // 데이터 넣기
                  // await GlobalSQLDB.insertHistoryData(newHistoryData); // 데이터 넣기
                  // await GlobalSQLDB.insertHistoryData(newHistoryData); // 데이터 넣기
                  // await GlobalSQLDB.updateSpecificHistoryData(3, "date", "test"); // 데이터 넣기
                  List<HistoryData> getData = await GlobalSQLDB.getDB();
                  for (int i = 0; i < getData.length; i++) {
                    print(getData[i].date);
                  }

                  Navigator.push<dynamic>(
                    context,
                    MaterialPageRoute<dynamic>(
                      // builder: (BuildContext context) => HomeScreen(),
                      builder: (BuildContext context) => TrainingHomeScreen(
                        weightList: _weightList,
                        workoutOfToday: _workoutOfToday,
                        historyData: newHistoryData,
                      ),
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
    _curDay = int.parse(PreferenceController.getString('LASTDAYNUMBER', '0'));
    _curWeek = int.parse(PreferenceController.getString('WEEKNUMBER', '0'));
    List<String> routineOrder =
        PreferenceController.getStringList('ROUTINEORDER');
    _workoutOfToday = routineOrder[_curDay];

    _rmList[0] = int.parse(PreferenceController.getString('SQUAT_RM', '0'));
    _rmList[1] =
        int.parse(PreferenceController.getString('MILITARYPRESS_RM', '0'));
    _rmList[2] = int.parse(PreferenceController.getString('DEADLIFT_RM', '0'));
    _rmList[3] =
        int.parse(PreferenceController.getString('BENCHPRESS_RM', '0'));

    if (_workoutOfToday == "SQUAT") {
      _rmToday = _rmList[0];
    } else if (_workoutOfToday == "MILPRESS") {
      _rmToday = _rmList[1];
    } else if (_workoutOfToday == "DEADLIFT") {
      _rmToday = _rmList[2];
    } else {
      // if (workoutOfToday == "BENCHPRESS")
      _rmToday = _rmList[3];
    }
    const int weighStep = 5;
    int tm = Util().mRound(_rmToday * 0.9, weighStep);

    List<List<double>> weightPercentage =
        GlobalVariables.get_weightPercentage();
    _weightList = List.filled(weightPercentage[_curWeek].length, 0);

    for (int i = 0; i < weightPercentage[_curWeek].length; i++) {
      _weightList[i] =
          Util().mRound(tm * weightPercentage[_curWeek][i], weighStep);
    }

    print("tm = $tm");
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
      int weightIdx = 0;
      for (weightIdx; weightIdx < 6; weightIdx++) {
        if (_weightList[weightIdx] == 0) continue;

        returnString +=
            "워밍업 $setCnt: ${f.format(_weightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";
        setCnt++;
      }

      setCnt = 1;
      for (weightIdx; weightIdx < 10; weightIdx++) {
        if (_weightList[weightIdx] == 0) continue;

        returnString +=
            "본세트 $setCnt: ${f.format(_weightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";
        setCnt++;
      }

      setCnt = 1;
      for (weightIdx; weightIdx < 12; weightIdx++) {
        if (_weightList[weightIdx] == 0) continue;
        returnString +=
            "PR세트: ${f.format(_weightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";
        setCnt++;
      }

      setCnt = 1;
      for (weightIdx; weightIdx < 18; weightIdx++) {
        if (_weightList[weightIdx] == 0) continue;
        returnString +=
            "조커세트 $setCnt: ${f.format(_weightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";
        setCnt++;
      }

      returnString +=
          "F.S.L: ${f.format(_weightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";

      weightIdx++;
      returnString +=
          "S.S.L: ${f.format(_weightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";

      weightIdx++;
      print(f.format(_weightList[weightIdx]));
      returnString +=
          "B.B.B: ${f.format(_weightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";
    }

    return Text(
      returnString,
      textAlign: TextAlign.center,
    );
  }
}
