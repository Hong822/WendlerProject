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
  bool bLoadingFinish = false;

  final int _curDay = GlobalVariables.getCurDay();
  final int _curWkTurn = GlobalVariables.getCurWkTurn();

  // final int _curWkTurn = 3;
  final String _extraRoutine =
      PreferenceController.getString("WORKOUTPROGRAM", "F.S.L");
  final List<int> _rmList = [
    int.parse(PreferenceController.getString('SQUAT_RM', '0')),
    int.parse(PreferenceController.getString('MILITARYPRESS_RM', '0')),
    int.parse(PreferenceController.getString('DEADLIFT_RM', '0')),
    int.parse(PreferenceController.getString('BENCHPRESS_RM', '0')),
  ];

  late String _workoutOfToday;
  final List<dynamic> _warmingUpSet = [];
  final List<dynamic> _mainSet = [];
  final List<dynamic> _prSet = [];
  final List<dynamic> _jokerSet = [];
  final List<dynamic> _deLoadingSet = [];
  final List<dynamic> _extraSet = [];

  final List<dynamic> _totalSet = [];

  final int _weighStep = 5;
  late int _rmToday;
  late int _tmToday;

  Future<void> decideNextRoutine() async {
    await GlobalSQLDB.openSQFDB();
    HistoryData? lastHistory = await GlobalSQLDB.getLastItem();
    /*
    Day 0, 1, 2(Rest), 3, 4, 5(rest), 6(rest)
    Week 0, 1, 2, 3(deloading)
    */

    /*
    * 시나리오
    * 스플래쉬 --> 운동시작 or 히스토리 보기 버튼
    *
    * 운동 시작을 누를 때
    * 1. DB에 있던 날짜와 같은 경우 (=이전에 운동했는데 다시 켰다)
    *   - 다음 루틴을 하거나
    *   - 했던 루틴을 다시 한번 하거나
    * 2. DB에 있던 날짜보다 더 큰경우 (=운동한 다음날 다시 켰다)
    *   - 다음 루틴을 한다

    * 운동 시작 후 운동바꾸기 버튼을 통해서 다음의 동작을 할 수 있다.
    * - 하려는 운동을 선택하기
    * - 주차 리셋하고 루틴 처음부터 다시 하기
    * - 다음 주차로 넘기고 루틴 처음부터 다시 하기
    * - 이전 주차로 돌아가고 루틴 처음부터 다시 하기
    * */

    print(lastHistory);
    if (lastHistory == null) {
      GlobalVariables.setCurDay(0);
      GlobalVariables.setCurWkTurn(0);
    } else {
      DateTime now = DateTime.now();
      DateTime onlyDateNow = DateTime(now.year, now.month, now.day);
      DateTime onlyDateInDB = DateTime.parse(lastHistory.date.split(' ')[0]);
      if (onlyDateNow == onlyDateInDB) {
        // - 다음 루틴을 하거나
        // - 했던 루틴을 다시 한번 하거나
        // ToDo Show Do it again? Or Next Routine Popup
        int? response = await Util().showButtonPopup(
          context,
          "루틴 선택",
          "오늘한 운동을 다시 하시겠습니까?\n다음 운동을 진행하시겠습니까?",
          ["다시 하기", "다음 운동하기"],
        );

        if (response == 0) {
          // 다시 하기
          GlobalVariables.setCurDay(lastHistory.wh_Day);
          GlobalVariables.setCurWkTurn(lastHistory.wh_Week);
        } else {
          // 다음 운동하기
          setNextRoutine(lastHistory);
        }
      } else {
        // 다음 루틴을 한다
        setNextRoutine(lastHistory);
      }
    }
  }

  void setNextRoutine(HistoryData lastHistory) {
    int newDay = (lastHistory.wh_Day + 1) % 7;
    int newWeek = lastHistory.wh_Week;
    if (lastHistory.wh_Day == 0) newWeek = (lastHistory.wh_Week + 1) % 4;

    GlobalVariables.setCurDay(newDay);
    GlobalVariables.setCurWkTurn(newWeek);
  }

  @override
  void initState() {
    decideNextRoutine();
    _retrieveTodayWorkoutRoutine();
    bLoadingFinish = true;
    setState(() {});
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (bLoadingFinish) {
      double statusBar = MediaQuery.of(context).viewPadding.top;
      return Scaffold(
        body: Container(
          color: Colors.green,
          child: Padding(
            padding: EdgeInsets.only(top: statusBar),
            child: SingleChildScrollView(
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
                    child: const Text("운동 시작"),
                    onPressed: () async {
                      /*
                      Compare to the last day in DB
                        if different
                          set the routine index 0
                        else
                          if idx = 0
                            show Retry popup
                            if yes
                              reiterate the routine
                            else
                              exit
                          else
                            show continue or restart popup
                            if continue
                              keep the current routine idx
                            elif restart
                              set the routine index 0
                      */
                      HistoryData? lastHistory =
                          await GlobalSQLDB.getLastItem();
                      if (lastHistory == null ||
                          lastHistory.wh_Day != _curDay) {
                        // await GlobalSQLDB.DeleteHistoryData(); // Open DB
                        HistoryData newHistoryData = setNewHistoryData();
                        await GlobalSQLDB.insertHistoryData(
                            newHistoryData); // 데이터 넣기
                        Navigator.push<dynamic>(
                          context,
                          MaterialPageRoute<dynamic>(
                            // builder: (BuildContext context) => HomeScreen(),
                            builder: (BuildContext context) =>
                                TrainingHomeScreen(
                              workoutOfToday: _workoutOfToday,
                              totalSet: _totalSet,
                              historyData: newHistoryData,
                            ),
                          ),
                        );
                      } else {
                        if (GlobalVariables.getIdxOfResume() == 0) {
                          int? response = await Util().showButtonPopup(
                            context,
                            "종료",
                            "처음부터 다시 운동하시겠어요?",
                            ["다시 운동하기", "운동 종료"],
                          );

                          if (response == 0) {
                            // ToDo reiterate the routine
                          } else {
                            // ToDo exit
                          }
                        } else {
                          int? response = await Util().showButtonPopup(
                            context,
                            "종료",
                            "어떻게 운동하시겠어요?",
                            ["마지막 루틴부터 이어하기", "처음부터 다시 하기", "운동 종료"],
                          );

                          if (response == 0) {
                            //ToDo  keep the current routine idx
                          } else if (response == 1) {
                            // ToDo set the routine index 0
                          } else {
                            // ToDo exit
                          }
                        }
                      }
                    },
                  ),
                  OutlinedButton(
                    child: const Text("이전 기록"),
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
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } else {
      return const Stack(
        alignment: Alignment.center,
        children: [
          Text("로딩 중..."),
          CircularProgressIndicator(),
        ],
      );
    }
  }

  void _retrieveTodayWorkoutRoutine() {
    _workoutOfToday =
        PreferenceController.getStringList('ROUTINEORDER')[_curDay];

    _setRMofToday();
    _setRoutineWeight();
  }

  HistoryData setNewHistoryData() {
    int rm4 = 0;
    for (int i = 0; i < _rmList.length; i++) {
      rm4 += _rmList[i];
    }
    int rm3 = rm4 - _rmList[1]; // subtract Mil Press's RM for rm3

    int newID = int.parse(PreferenceController.getString('LASTID', '0')) + 1;
    PreferenceController.setString('LASTID', newID.toString());
    return HistoryData(
      id: newID,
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
    final List<dynamic> finishCheck = ["FinishCheck"];
    final List<dynamic> finish = ["Finish"];

    if (0 <= _curWkTurn && _curWkTurn <= 2) {
      // SetMainRoutine
      addMultiRoutinesToMainRoutineList(
          _warmingUpSet, GlobalVariables.get_warmingUpRoutine(_curWkTurn));
      addMultiRoutinesToMainRoutineList(
          _mainSet, GlobalVariables.get_mainRoutine(_curWkTurn));
      addSingleRoutineToMainRoutineList(
          _prSet, GlobalVariables.get_prRoutine(_curWkTurn));
      _totalSet.add(finishCheck);
      addMultiRoutinesToMainRoutineList(
          _jokerSet, GlobalVariables.get_jokerRoutine(_curWkTurn));
      // Set Extra Routine
      _totalSet.add(finishCheck);
      Map<String, Function(int)> routineMap = {
        "F.S.L": GlobalVariables.get_extraFSLRoutine,
        "S.S.L": GlobalVariables.get_extraSSLRoutine,
        "B.B.B": GlobalVariables.get_extraBBBRoutine,
        "D.D.D": GlobalVariables.get_extraDDDRoutine,
      };
      Function(int) routineMethod = routineMap[_extraRoutine]!;
      addMultiRoutinesToMainRoutineList(_extraSet, routineMethod(_curWkTurn));
      _totalSet.add(finish);

      // _totalSet.add(_warmingUpSet);
      // _totalSet.add(_mainSet);
      // _totalSet.add(_prSet);
      // _totalSet.add(finishCheck);
      // _totalSet.add(_jokerSet);
      // _totalSet.add(finishCheck);
      // _totalSet.add(_extraSet);
    } else {
      // _curWeek == 3
      addMultiRoutinesToMainRoutineList(
          _deLoadingSet, GlobalVariables.get_deloadingRoutine(0));
      // _totalSet.add(_deLoadingSet);
      _totalSet.add(finish);
    }
  }

  void addMultiRoutinesToMainRoutineList(
      List<dynamic> targetSet, List<List<dynamic>> routine) {
    for (int i = 0; i < routine.length; i++) {
      routine[i][1] =
          Util().mRound(_tmToday * routine[i][1], _weighStep).toDouble();
      targetSet.add(routine[i]);
      _totalSet.add(routine[i]);
    }
  }

  void addSingleRoutineToMainRoutineList(
      List<dynamic> targetSet, List<dynamic> routine) {
    routine[1] = Util().mRound(_tmToday * routine[1], _weighStep).toDouble();
    targetSet.add(routine);
    _totalSet.add(routine);
  }

  String getRoutineString(List<dynamic> routine) {
    String result = "";

    var f = NumberFormat('###,###,###', 'en_US');
    for (int i = 0; i < routine.length; i++) {
      result +=
          "${routine[i][0]}: ${f.format(routine[i][1])}kg, ${f.format(routine[i][2])}번\n";
    }
    return result;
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
      returnString += getRoutineString(_deLoadingSet);
    } else {
      // Warming
      returnString += getRoutineString(_warmingUpSet);
      returnString += "\n";
      // Main Set
      returnString += getRoutineString(_mainSet);
      returnString += "\n";
      // prSet
      returnString += getRoutineString(_prSet);
      returnString += "\n";
      // Joker Set
      returnString += getRoutineString(_jokerSet);
      returnString += "\n";
      // Additional Routine
      returnString += getRoutineString(_extraSet);
    }

    return Text(
      returnString,
      textAlign: TextAlign.center,
    );
  }
}
