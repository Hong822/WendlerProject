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
        print(
            "[${_animationController?.status}] ${_animationController?.value}");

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

    Tween<Offset> enterTransition =
        Tween<Offset>(begin: const Offset(0, 0), end: const Offset(0, 0));
    Tween<Offset> exitTransition =
        Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-1, 0));

    Animation<Offset> enterAnimationOfFirstView = enterTransition.animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: const Interval(
          0.0,
          1.0,
          curve: Curves.fastOutSlowIn,
        ),
      ),
    );

    Animation<Offset> exitAnimationOfFirstView = exitTransition.animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: const Interval(
          0.3,
          0.6,
          curve: Curves.fastOutSlowIn,
        ),
      ),
    );

    Animation<Offset> enterAnimationOfSecondView = enterTransition.animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: const Interval(
          0.3,
          0.6,
          curve: Curves.fastOutSlowIn,
        ),
      ),
    );

    Animation<Offset> exitAnimationOfSecondView = exitTransition.animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: const Interval(
          0.6,
          1.0,
          curve: Curves.fastOutSlowIn,
        ),
      ),
    );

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
                    weightList: widget.weightList,
                    workoutOfToday: widget.workoutOfToday,
                    enterAnimation: enterAnimationOfFirstView,
                    exitAnimation: exitAnimationOfFirstView,
                    animationController: _animationController!,
                  ),
                  TrainingView(
                    weightList: widget.weightList,
                    workoutOfToday: widget.workoutOfToday,
                    enterAnimation: enterAnimationOfSecondView,
                    exitAnimation: exitAnimationOfSecondView,
                    animationController: _animationController!,
                  ),
                  // TrainingViewSecond(
                  //   weightList: widget.weightList,
                  //   workoutOfToday: widget.workoutOfToday,
                  //   animationController: _animationController!,
                  // ),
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
