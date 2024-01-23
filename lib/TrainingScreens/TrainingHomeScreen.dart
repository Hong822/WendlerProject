import 'package:flutter/material.dart';

import 'views/previewView.dart';
import 'views/trainingView.dart';

class TrainingHomeScreen extends StatefulWidget {
  const TrainingHomeScreen({super.key});

  @override
  State<TrainingHomeScreen> createState() => _TrainingHomeScreenState();
}

class _TrainingHomeScreenState extends State<TrainingHomeScreen>
    with TickerProviderStateMixin {
  AnimationController? _animationController;
  String TodayRoutinePreview = "";

  @override
  void initState() {
    _retreiveTodayWorkoutRoutine();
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
                  TrainingView(animationController: _animationController!),
                  // BottomButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _retreiveTodayWorkoutRoutine() {

  }
}
