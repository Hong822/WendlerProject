import 'package:flutter/material.dart';
import 'package:wendler_fitness/TrainingScreens/trainingScreen.dart';
import 'package:intl/intl.dart';
import 'package:wendler_fitness/sqlData/dataModel.dart';
import 'globals/globalSQLDB.dart';
import 'globals/globalUtils.dart';
import 'globals/globalVariables.dart';
import 'globals/globalPreferenceController.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<int> _mainRoutineWeightList;
  late int _extraRoutineWeight;
  late String _workoutOfToday;
  late final List<int> _rmList = List.filled(4, 0);

  final int _weighStep = 5;
  late int _rmToday;
  late int _tmToday;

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
              getTextAboutRoutineOfToday(),
              const Text(
                "나의 정보: 남, 70kg\n 벤치 100kg, \n 벤치, 밀프, 스쿼트, 데드\n B.B.B",
              ),
              OutlinedButton(
                onPressed: () async {
                  // await GlobalSQLDB.DeleteHistoryData(); // Open DB
                  await GlobalSQLDB.openSQFDB(); // Open DB
                  HistoryData newHistoryData = setNewHistoryData();
                  await GlobalSQLDB.insertHistoryData(newHistoryData); // 데이터 넣기
                  PreferenceController.setString(
                      'LASTID', newHistoryData.id.toString());

                  Navigator.push<dynamic>(
                    context,
                    MaterialPageRoute<dynamic>(
                      // builder: (BuildContext context) => HomeScreen(),
                      builder: (BuildContext context) => TrainingHomeScreen(
                        weightList: _mainRoutineWeightList,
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

    _setRMofToday();
    _setRoutineWeight();

    // print("tm = $tm");
    // print(_mainRoutineWeightList);
  }

  Widget getTextAboutRoutineOfToday() {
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

    if (_curWeek == 3) {
    } else {
      int setCnt = 1;
      int weightIdx = 0;

      // Warming
      for (weightIdx; weightIdx < 6; weightIdx++) {
        if (_mainRoutineWeightList[weightIdx] == 0) continue;
        returnString +=
            "워밍업 $setCnt: ${f.format(_mainRoutineWeightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";
        setCnt++;
      }

      // Main Set
      setCnt = 1;
      for (weightIdx; weightIdx < 10; weightIdx++) {
        if (_mainRoutineWeightList[weightIdx] == 0) continue;
        returnString +=
            "본세트 $setCnt: ${f.format(_mainRoutineWeightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";
        setCnt++;
      }

      // PR Set
      setCnt = 1;
      for (weightIdx; weightIdx < 12; weightIdx++) {
        if (_mainRoutineWeightList[weightIdx] == 0) continue;
        returnString +=
            "PR세트: ${f.format(_mainRoutineWeightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";
        setCnt++;
      }

      // Joker Set
      setCnt = 1;
      for (weightIdx; weightIdx < 17; weightIdx++) {
        if (_mainRoutineWeightList[weightIdx] == 0) continue;
        returnString +=
            "조커세트 $setCnt: ${f.format(_mainRoutineWeightList[weightIdx])}kg, ${_setCounter[_curWeek][weightIdx]}세트\n";
        setCnt++;
      }

      // Additional Routine
      String extraRoutine =
          PreferenceController.getString("WORKOUTPROGRAM", "F.S.L");
      if (extraRoutine == "F.S.L") {
        returnString +=
            "F.S.L: ${f.format(_extraRoutineWeight)}kg, ${_setCounter[_curWeek][0]}세트\n";
      } else if (extraRoutine == "S.S.L") {
        returnString +=
            "S.S.L: ${f.format(_extraRoutineWeight)}kg, ${_setCounter[_curWeek][1]}세트\n";
      } else if (extraRoutine == "B.B.B") {
        returnString +=
            "B.B.B: ${f.format(_extraRoutineWeight)}kg, ${_setCounter[_curWeek][2]}세트\n";
      } else {
        returnString +=
            "D.D.D: ${f.format(_extraRoutineWeight)}kg, ${_setCounter[_curWeek][3]}세트\n";
      }
    }

    return Text(
      returnString,
      textAlign: TextAlign.center,
    );
  }

  HistoryData setNewHistoryData() {
    int rm4 = 0;
    for (int i = 0; i < _rmList.length; i++) {
      rm4 += _rmList[i];
    }
    int rm3 = rm4 - _rmList[1]; // subtract Mil Press's RM for rm3

    return HistoryData(
      id: int.parse(PreferenceController.getString('LASTID', '0')) + 1,
      date: DateFormat('yyyy-MM-dd (EEEE)').format(DateTime.now()),
      routine: _workoutOfToday,
      weight: double.parse(PreferenceController.getString('WEIGHT', '0')),
      rm4: rm4,
      rm3: rm3,
      routineRM: _rmToday,
      wh_Week: _curWeek,
      wh_Day: _curDay,
      wh_SetInfo_WarmUp: List.filled(3, false),
      wh_SetInfo_Main: List.filled(2, false),
      wh_SetInfo_PR: false,
      wh_SetInfo_Joker: List.filled(3, false),
      wh_Additional_Type: "",
      // ToDo: get Workout Type
      wh_Additional_Set: List.filled(10, false),
    );
  }

  void _setRMofToday() {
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

    // calculate TM
    _tmToday = Util().mRound(_rmToday * 0.9, _weighStep);
  }

  void _setRoutineWeight() {
    // Set MainRoutine's WeightList
    List<List<double>> mainRoutineWeightPercentage =
        GlobalVariables.get_mainRoutineWeightPercentage();
    _mainRoutineWeightList =
        List.filled(mainRoutineWeightPercentage[_curWeek].length, 0);

    for (int i = 0; i < mainRoutineWeightPercentage[_curWeek].length; i++) {
      _mainRoutineWeightList[i] = Util().mRound(
          _tmToday * mainRoutineWeightPercentage[_curWeek][i], _weighStep);
    }

    // Set extra Routine's Weight
    List<List<double>> extraRoutineWeightPercentage =
        GlobalVariables.get_extraRoutineWeightPercentage();
    String extraRoutine =
        PreferenceController.getString("WORKOUTPROGRAM", "F.S.L");
    if (extraRoutine == "F.S.L") {
      _extraRoutineWeight = Util().mRound(
          _tmToday * extraRoutineWeightPercentage[_curWeek][0], _weighStep);
      print(_extraRoutineWeight);
    } else if (extraRoutine == "S.S.L") {
      _extraRoutineWeight = Util().mRound(
          _tmToday * extraRoutineWeightPercentage[_curWeek][1], _weighStep);
    } else if (extraRoutine == "B.B.B") {
      _extraRoutineWeight = Util().mRound(
          _tmToday * extraRoutineWeightPercentage[_curWeek][2], _weighStep);
    } else {
      _extraRoutineWeight = Util().mRound(
          _tmToday * extraRoutineWeightPercentage[_curWeek][3], _weighStep);
    }
  }
}
