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
  final int _curDay =
      int.parse(PreferenceController.getString('LASTDAYNUMBER', '0'));
  final int _curWkTurn =
      int.parse(PreferenceController.getString('WEEKNUMBER', '0')) % 4;
  final String _extraRoutine =
      PreferenceController.getString("WORKOUTPROGRAM", "F.S.L");
  final List<int> _rmList = [
    int.parse(PreferenceController.getString('SQUAT_RM', '0')),
    int.parse(PreferenceController.getString('MILITARYPRESS_RM', '0')),
    int.parse(PreferenceController.getString('DEADLIFT_RM', '0')),
    int.parse(PreferenceController.getString('BENCHPRESS_RM', '0')),
  ];

  late List<List<List<double>>> _mainRoutineOfToday = [];
  late List<double> _extraRoutineOfToday;
  late String _workoutOfToday;

  final int _weighStep = 5;
  late int _rmToday;
  late int _tmToday;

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
                  List<int> temp = [0];
                  Navigator.push<dynamic>(
                    context,
                    MaterialPageRoute<dynamic>(
                      // builder: (BuildContext context) => HomeScreen(),

                      builder: (BuildContext context) => TrainingHomeScreen(
                        weightList: temp,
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
    _workoutOfToday =
        PreferenceController.getStringList('ROUTINEORDER')[_curDay];

    _setRMofToday();
    _setRoutineWeight();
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

    returnString += "\n";
    if (_curWkTurn == 3) {
      // Warming
      getRoutineString("디로딩", _mainRoutineOfToday[0]);
    } else {
      // Warming
      returnString += getRoutineString("워밍업", _mainRoutineOfToday[0]);
      returnString += "\n";
      // Main Set
      returnString += getRoutineString("메인세트", _mainRoutineOfToday[1]);
      returnString += "\n";
      // prSet
      returnString += getRoutineString("PR세트", _mainRoutineOfToday[2]);
      returnString += "\n";
      // Joker Set
      returnString += getRoutineString("조커세트", _mainRoutineOfToday[3]);
      returnString += "\n";
      // Additional Routine
      returnString += getRoutineString(_extraRoutine, [_extraRoutineOfToday]);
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
      wh_Week: int.parse(PreferenceController.getString('WEEKNUMBER', '0')),
      wh_Day: _curDay,
      wh_SetInfo_WarmUp: List.filled(3, false),
      wh_SetInfo_Main: List.filled(2, false),
      wh_SetInfo_PR: false,
      wh_SetInfo_Joker: List.filled(3, false),
      wh_Additional_Type: _extraRoutine,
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
    if (0 <= _curWkTurn && _curWkTurn <= 2) {
      // SetMainRoutine
      addMultiRoutinesToMainRoutineList(
          GlobalVariables.get_warmingUpRoutine(_curWkTurn));
      addMultiRoutinesToMainRoutineList(
          GlobalVariables.get_mainRoutine(_curWkTurn));
      addSingleRoutineToMainRoutineList(
          GlobalVariables.get_prRoutine(_curWkTurn));
      addMultiRoutinesToMainRoutineList(
          GlobalVariables.get_jokerRoutine(_curWkTurn));

      // Set Extra Routine
      Map<String, Function(int)> routineMap = {
        "F.S.L": GlobalVariables.get_extraFSLRoutine,
        "S.S.L": GlobalVariables.get_extraSSLRoutine,
        "B.B.B": GlobalVariables.get_extraBBBRoutine,
        "D.D.D": GlobalVariables.get_extraDDDRoutine,
      };

      Function(int) routineMethod = routineMap[_extraRoutine]!;
      _extraRoutineOfToday = routineMethod(_curWkTurn);
      _extraRoutineOfToday[0] = Util()
          .mRound(_tmToday * _extraRoutineOfToday[0], _weighStep)
          .toDouble();
    } else {
      // _curWeek == 3
      addMultiRoutinesToMainRoutineList(
          GlobalVariables.get_deloadingRoutine(0));
    }
  }

  void addMultiRoutinesToMainRoutineList(List<List<double>> routine) {
    for (int i = 0; i < routine[_curWkTurn].length; i++) {
      routine[i][0] =
          Util().mRound(_tmToday * routine[i][0], _weighStep).toDouble();
    }
    _mainRoutineOfToday.add(routine);
  }

  void addSingleRoutineToMainRoutineList(List<double> routine) {
    routine[0] = Util().mRound(_tmToday * routine[0], _weighStep).toDouble();
    _mainRoutineOfToday.add([routine]);
  }

  String getRoutineString(String s, List<List<double>> routine) {
    String result = "";

    var f = NumberFormat('###,###,###', 'en_US');
    for (int i = 0; i < routine.length; i++) {
      if (routine.length == 1) {
        result +=
        "$s: ${f.format(routine[i][0])}kg, ${f.format(routine[i][1])}세트\n";
      } else {
        result +=
            "$s ${i + 1}: ${f.format(routine[i][0])}kg, ${f.format(routine[i][1])}세트\n";
      }
    }

    return result;
  }
}
