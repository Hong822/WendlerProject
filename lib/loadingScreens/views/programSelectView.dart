import 'package:flutter/material.dart';
import '../../globals/globalPreferenceController.dart';
import '../../globals/globalVariables.dart';

class ProgramSelectView extends StatefulWidget {
  final AnimationController animationController;
  final void Function(double) navigateToNextScreen;

  const ProgramSelectView({
    Key? key,
    required this.animationController,
    required this.navigateToNextScreen,
  }) : super(key: key);

  @override
  State<ProgramSelectView> createState() => _ProgramSelectViewState();
}

class _ProgramSelectViewState extends State<ProgramSelectView> {
  late Animation<Offset> _enterAnimation;
  late Animation<Offset> _exitAnimation;

  void settingAnimation() {
    Tween<Offset> enterTransition =
        Tween<Offset>(begin: const Offset(1, 0), end: const Offset(0, 0));
    _enterAnimation = enterTransition.animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: Interval(
          GlobalVariables.get_loadingScreen_Screen4(),
          GlobalVariables.get_loadingScreen_Screen5(),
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
          GlobalVariables.get_loadingScreen_Screen5(),
          GlobalVariables.get_loadingScreen_Screen6(),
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
    double heightUnit = fullDeviceHeight /
        GlobalVariables.get_loadingScreen_SizeUnitDivider();
    double topPadding = MediaQuery.of(context).viewPadding.top + 8;

    return SlideTransition(
      position: _enterAnimation,
      child: SlideTransition(
        position: _exitAnimation,
        child: Container(
          color: Colors.blue,
          width: fullDeviceWidth,
          constraints: BoxConstraints(
              maxHeight: heightUnit *
                  GlobalVariables.get_loadingScreen_RatioUpper()),
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, topPadding, 8, 8),
            child: Column(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Text(
                        "Program을 골라주세요",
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
                    FilledButton(
                      onPressed: () {
                        PreferenceController.setString(
                            'WORKOUTPROGRAM', "F.S.L");
                        widget
                            .navigateToNextScreen(GlobalVariables.get_loadingScreen_Screen6());
                      },
                      child: const Text("F.S.L"),
                    ),
                    FilledButton(
                      onPressed: () {
                        PreferenceController.setString(
                            'WORKOUTPROGRAM', "S.S.L");
                        widget
                            .navigateToNextScreen(GlobalVariables.get_loadingScreen_Screen6());
                      },
                      child: const Text("S.S.L"),
                    ),
                    FilledButton(
                      onPressed: () {
                        PreferenceController.setString(
                            'WORKOUTPROGRAM', "B.B.B");
                        widget
                            .navigateToNextScreen(GlobalVariables.get_loadingScreen_Screen6());
                      },
                      child: const Text("B.B.B"),
                    ),
                    FilledButton(
                      onPressed: () {
                        PreferenceController.setString(
                            'WORKOUTPROGRAM', "D.D.D");
                        widget
                            .navigateToNextScreen(GlobalVariables.get_loadingScreen_Screen6());
                      },
                      child: const Text("D.D.D"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//
// class ProgramSelectView extends StatefulWidget {
//   const ProgramSelectView({
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   State<ProgramSelectView> createState() => _ProgramSelectViewState();
// }
//
// class _ProgramSelectViewState extends State<ProgramSelectView> {
//   @override
//   Widget build(BuildContext context) {
//     // final firstHalfAnimation =
//     //     Tween<Offset>(begin: const Offset(1, 0), end: const Offset(0, 0)).animate(
//     //   CurvedAnimation(
//     //     parent: widget.animationController,
//     //     curve: const Interval(
//     //       0.6,
//     //       0.8,
//     //       curve: Curves.fastOutSlowIn,
//     //     ),
//     //   ),
//     // );
//     // final secondHalfAnimation =
//     //     Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-1, 0)).animate(
//     //   CurvedAnimation(
//     //     parent: widget.animationController,
//     //     curve: const Interval(
//     //       0.8,
//     //       1.0,
//     //       curve: Curves.fastOutSlowIn,
//     //     ),
//     //   ),
//     // );
//     //
//     // final welcomeFirstHalfAnimation =
//     //     Tween<Offset>(begin: const Offset(2, 0), end: const Offset(0, 0))
//     //         .animate(CurvedAnimation(
//     //   parent: widget.animationController,
//     //   curve: const Interval(
//     //     0.6,
//     //     0.8,
//     //     curve: Curves.fastOutSlowIn,
//     //   ),
//     // ));
//     //
//     // final welcomeImageAnimation =
//     //     Tween<Offset>(begin: const Offset(4, 0), end: const Offset(0, 0))
//     //         .animate(CurvedAnimation(
//     //   parent: widget.animationController,
//     //   curve: const Interval(
//     //     0.6,
//     //     0.8,
//     //     curve: Curves.fastOutSlowIn,
//     //   ),
//     // ));
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 100),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           // Container(
//           //   constraints: const BoxConstraints(maxWidth: 350, maxHeight: 350),
//           //   child: Image.asset(
//           //     g_PreConfigViewList[g_PreConfigViewIdx].imagePath,
//           //     fit: BoxFit.contain,
//           //   ),
//           // ),
//           const Text(
//             "Program을 선택해 주세요",
//             style: TextStyle(fontSize: 25.0, fontWeight: FontWeight.bold),
//           ),
//           progressButton(
//             g_PreConfigViewIdx - 1,
//             g_PreConfigViewList.length - 1,
//           ),
//           // nextOrFinishButton(
//           //   context,
//           //   true,
//           // ),
//         ],
//       ),
//     );
//   }
// }
