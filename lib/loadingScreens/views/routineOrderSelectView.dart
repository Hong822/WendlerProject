import 'package:flutter/material.dart';

import '../../globals.dart';

class RoutineOrderSelectView extends StatefulWidget {
  final AnimationController animationController;
  final void Function(double) navigateToNextScreen;

  const RoutineOrderSelectView({
    Key? key,
    required this.animationController,
    required this.navigateToNextScreen,
  }) : super(key: key);

  @override
  State<RoutineOrderSelectView> createState() => _RoutineOrderSelectViewState();
}

class _RoutineOrderSelectViewState extends State<RoutineOrderSelectView> {
  late Animation<Offset> _enterAnimation;
  late Animation<Offset> _exitAnimation;

  List<String> RoutineOrder = List.empty(growable: true);

  void settingAnimation() {
    Tween<Offset> enterTransition =
        Tween<Offset>(begin: const Offset(1, 0), end: const Offset(0, 0));
    _enterAnimation = enterTransition.animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: Interval(
          GlobalVariables.get_loadingScreen_Screen3(),
          GlobalVariables.get_loadingScreen_Screen4(),
          curve: Curves.fastOutSlowIn,
        ),
      ),
    );

    Tween<Offset> exitTransition =
        Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-1, 0));
    _exitAnimation = exitTransition.animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: Interval(
          GlobalVariables.get_loadingScreen_Screen4(),
          GlobalVariables.get_loadingScreen_Screen5(),
          curve: Curves.fastOutSlowIn,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    settingAnimation();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double fullDeviceWidth = MediaQuery.of(context).size.width;
    double heightUnit =
        fullDeviceHeight / GlobalVariables.get_loadingScreen_SizeUnitDivider();
    double topPadding = MediaQuery.of(context).viewPadding.top + 8;

    return SlideTransition(
      position: _enterAnimation,
      child: SlideTransition(
        position: _exitAnimation,
        child: Container(
          color: Colors.blue,
          width: fullDeviceWidth,
          constraints: BoxConstraints(
              maxHeight:
                  heightUnit * GlobalVariables.get_loadingScreen_RatioUpper()),
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, topPadding, 8, 8),
            child: Column(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Text(
                        "운동 순서를 선택해 주세요.",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 30,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Image.asset(
                        "assets/loadingImages/relax_image.png",
                        // g_PreConfigViewList[g_PreConfigViewIdx].imagePath,
                        fit: BoxFit.cover,
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    setRoutineButton("Squat", 0),
                    const SizedBox(width: 10),
                    setRoutineButton("Military Press", 1),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    setRoutineButton("Dead Lift", 2),
                    const SizedBox(width: 10),
                    setRoutineButton("Bench Press", 3),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {
                    findMissingRoutine();

                    List<String> routines = [
                      'Squat',
                      'MilPress',
                      'DeadLift',
                      'BenchPress'
                    ];
                    print(RoutineOrder);

                    List<String> workoutOrder = List.filled(4, '');
                    for (int i = 0; i < 4; i++) {
                      int index = int.parse(RoutineOrder[i]);
                      workoutOrder[index] = routines[i];
                    }
                    print(workoutOrder);
                    SharedPreferenceSingleTon.setStringList(
                        "ROUTINEORDER", workoutOrder);
                    setState(() {});
                    widget.navigateToNextScreen(
                      GlobalVariables.get_loadingScreen_Screen5(),
                      // GlobalVariables.get_loadingScreen_Screen3(),
                    );
                  },
                  child: const IntrinsicWidth(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("입력"),
                        Icon(
                          Icons.navigate_next,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget setRoutineButton(String sButtonText, int nButtonID) {
    int nIdxInOrderList = RoutineOrder.indexOf(nButtonID
        .toString()); // -1 means not in the list, which means not selected.

    return Expanded(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
                color: (nIdxInOrderList == -1) ? Colors.blue : Colors.blueGrey,
                borderRadius: const BorderRadius.all(Radius.circular(24.0)),
                border: Border.all(color: Colors.black)),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                splashColor: Colors.white24,
                borderRadius: const BorderRadius.all(Radius.circular(24.0)),
                onTap: () {
                  print("Button Tapped: $nButtonID");
                  print(RoutineOrder);
                  setState(() {
                    if (nIdxInOrderList == -1) {
                      print(nButtonID);
                      RoutineOrder.add(nButtonID.toString());
                    } else {
                      print(nButtonID);
                      RoutineOrder.remove(nButtonID.toString());
                    }
                    print(RoutineOrder);
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.only(
                      top: 12, bottom: 12, left: 18, right: 18),
                  child: Center(
                    child: Text(
                      sButtonText,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        letterSpacing: 0.27,
                        color: (nIdxInOrderList == -1)
                            ? Colors.white
                            : Colors.blue,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (nIdxInOrderList != -1)
            Text(
              "${nIdxInOrderList + 1}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  void findMissingRoutine() {
    for (int i = 0; i < 4; i++) {
      if (RoutineOrder.contains(i.toString()) == false) {
        RoutineOrder.add(i.toString());
      }
    }
    print(RoutineOrder);
  }
}
