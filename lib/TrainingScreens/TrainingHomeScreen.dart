import 'package:flutter/material.dart';
import 'package:wendler_fitness/TrainingScreens/views/trainingView_Second.dart';

import 'views/trainingView_First.dart';

class TrainingHomeScreen extends StatefulWidget {
  final List<int> weightList;
  final String workoutOfToday;

  const TrainingHomeScreen({
    Key? key,
    required this.weightList,
    required this.workoutOfToday,
  }) : super(key: key);

  @override
  State<TrainingHomeScreen> createState() => _TrainingHomeScreenState();
}

class _TrainingHomeScreenState extends State<TrainingHomeScreen>
    with TickerProviderStateMixin {
  AnimationController? _animationController;
  String TodayRoutinePreview = "";

  @override
  void initState() {
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 5000));
    _animationController?.addListener(
      () {
        // print(
        //     "[${_animationController?.status}] ${_animationController?.value}");
        //
        // if (_animationController?.status == AnimationStatus.completed) {
        //   print(
        //       "Animation Finish / (${DateTime.now().difference(StartTick!).inMilliseconds})");
        // }
      },
    );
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
                  TrainingViewFirst(
                    weightList: widget.weightList,
                    animationController: _animationController!,
                  ),
                  TrainingViewSecond(
                    weightList: widget.weightList,
                    animationController: _animationController!,
                  ),
                  // BottomButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
