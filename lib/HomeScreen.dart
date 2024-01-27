import 'package:flutter/material.dart';
import 'package:wendler_fitness/TrainingScreens/TrainingHomeScreen.dart';

import 'globals.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {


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
              getPreviewText(),
              const Text(
                "오늘은 데드리프트.",
              ),
              const Text(
                "워밍업 1: 25kg, 5 * 1",
              ),
              const Text(
                "워밍업 2: 25kg, 5 * 1",
              ),
              const Text(
                "워밍업 3: 25kg, 5 * 1",
              ),
              const Text(
                "본세트 1: 25kg, 5 * 1",
              ),
              const Text(
                "본세트 2: 25kg, 5 * 1",
              ),
              const Text(
                "PR 세트: 25kg, 5 * 1",
              ),
              const Text(
                "나의 정보: 남, 70kg\n 벤치 100kg, \n 벤치, 밀프, 스쿼트, 데드\n B.B.B",
              ),
              OutlinedButton(
                onPressed: () {
                  Navigator.push<dynamic>(
                    context,
                    MaterialPageRoute<dynamic>(
                      // builder: (BuildContext context) => HomeScreen(),
                      builder: (BuildContext context) =>
                          const TrainingHomeScreen(),
                    ),
                  );
                },
                child: const Text("오늘의 운동"),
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
    int today = GlobalVariables.get_Preference_LastDayNumber();
    int curWeek = GlobalVariables.get_Preference_WeekNumber();
    List<String> routineOrder = GlobalVariables.get_Preference_RoutineOrder();
    String workoutOfToday = routineOrder[today];
    int rmOfTodayworkout = 0;

    print("Today = $today");
    print("workoutOfToday = $workoutOfToday");

    if (workoutOfToday == "Squat") {
      rmOfTodayworkout = GlobalVariables.get_Preference_SquatRM();
    } else if (workoutOfToday == "MilPress")
      rmOfTodayworkout = GlobalVariables.get_Preference_MilitaryPressRM();
    else if (workoutOfToday == "DeadLift")
      rmOfTodayworkout = GlobalVariables.get_Preference_DeadLiftRM();
    else // if (workoutOfToday == "BenchPress")
      rmOfTodayworkout = GlobalVariables.get_Preference_BenchPressRM();

    print(rmOfTodayworkout);
  }

  Widget getPreviewText() {
    return Text("Testsetsetset");
  }
}
