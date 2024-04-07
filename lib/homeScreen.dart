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

    var f = NumberFormat('###,###,###', 'en_US');

    returnString += "\n";
    if (_curWkTurn == 3) {
      // Warming
      List<List<double>> deloadingSet = _mainRoutineOfToday[0];
      for (int i = 0; i < deloadingSet.length; i++) {
        returnString +=
            "디로딩 ${i + 1}: ${f.format(deloadingSet[i][0])}kg, ${f.format(deloadingSet[i][1])}세트\n";
      }
    } else {
      // Warming
      List<List<double>> warmingUpSet = _mainRoutineOfToday[0];
      for (int i = 0; i < warmingUpSet.length; i++) {
        returnString +=
            "워밍업 ${i + 1}: ${f.format(warmingUpSet[i][0])}kg, ${f.format(warmingUpSet[i][1])}세트\n";
      }
      returnString += "\n";
      // Main Set
      List<List<double>> mainSet = _mainRoutineOfToday[1];
      for (int i = 0; i < mainSet.length; i++) {
        returnString +=
            "메인세트 ${i + 1}: ${f.format(mainSet[i][0])}kg, ${f.format(mainSet[i][1])}세트\n";
      }
      returnString += "\n";
      // prSet
      List<List<double>> prSet = _mainRoutineOfToday[2];
      for (int i = 0; i < prSet.length; i++) {
        returnString +=
            "PR세트: ${f.format(prSet[i][0])}kg, ${f.format(prSet[i][1])}세트\n";
      }
      returnString += "\n";
      // Joker Set
      List<List<double>> jokerSet = _mainRoutineOfToday[3];
      for (int i = 0; i < jokerSet.length; i++) {
        returnString +=
            "조커세트 ${i + 1}: ${f.format(jokerSet[i][0])}kg, ${f.format(jokerSet[i][1])}세트\n";
      }
      returnString += "\n";
      // Additional Routine
      returnString +=
          "$_extraRoutine: ${f.format(_extraRoutineOfToday[0])}kg, ${f.format(_extraRoutineOfToday[1])}세트\n";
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
      List<List<double>> warmingUpRoutine =
          GlobalVariables.get_warmingUpRoutine(_curWkTurn);
      for (int i = 0; i < warmingUpRoutine[_curWkTurn].length; i++) {
        warmingUpRoutine[i][0] = Util()
            .mRound(_tmToday * warmingUpRoutine[i][0], _weighStep)
            .toDouble();
      }
      _mainRoutineOfToday.add(warmingUpRoutine);

      List<List<double>> mainRoutine =
          GlobalVariables.get_mainRoutine(_curWkTurn);
      for (int i = 0; i < mainRoutine[_curWkTurn].length; i++) {
        mainRoutine[i][0] =
            Util().mRound(_tmToday * mainRoutine[i][0], _weighStep).toDouble();
      }
      _mainRoutineOfToday.add(mainRoutine);

      List<double> prRoutine = GlobalVariables.get_prRoutine(_curWkTurn);
      prRoutine[0] =
          Util().mRound(_tmToday * prRoutine[0], _weighStep).toDouble();
      _mainRoutineOfToday.add([prRoutine]);

      List<List<double>> jokerRoutine =
          GlobalVariables.get_jokerRoutine(_curWkTurn);
      for (int i = 0; i < jokerRoutine[_curWkTurn].length; i++) {
        jokerRoutine[i][0] =
            Util().mRound(_tmToday * jokerRoutine[i][0], _weighStep).toDouble();
      }
      _mainRoutineOfToday.add(jokerRoutine);
    } else {
      // _curWeek == 3
      List<List<double>> deloadingRoutine =
          GlobalVariables.get_deloadingRoutine();
      for (int i = 0; i < deloadingRoutine.length; i++) {
        deloadingRoutine[i][0] = Util()
            .mRound(_tmToday * deloadingRoutine[i][0], _weighStep)
            .toDouble();
      }
      _mainRoutineOfToday.add(deloadingRoutine);
    }

    // Set extra Routine's Weight
    Map<String, Function(int)> routineMap = {
      "F.S.L": GlobalVariables.get_extraFSLRoutine,
      "S.S.L": GlobalVariables.get_extraSSLRoutine,
      "B.B.B": GlobalVariables.get_extraBBBRoutine,
      "D.D.D": GlobalVariables.get_extraDDDRoutine,
    };

    // Get the routine method based on the string
    Function(int) routineMethod = routineMap[_extraRoutine]!;

    _extraRoutineOfToday = routineMethod(_curWkTurn);
    _extraRoutineOfToday[0] = Util()
        .mRound(_tmToday * _extraRoutineOfToday[0], _weighStep)
        .toDouble();
  }
}
