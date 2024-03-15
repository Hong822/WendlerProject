import 'package:flutter/material.dart';
import '../../globals/globalPreferenceController.dart';
import '../../globals/globalVariables.dart';

class RMInputView extends StatefulWidget {
  final AnimationController animationController;
  final void Function(double) navigateToNextScreen;

  const RMInputView({
    Key? key,
    required this.animationController,
    required this.navigateToNextScreen,
  }) : super(key: key);

  @override
  State<RMInputView> createState() => _RMInputViewState();
}

class _RMInputViewState extends State<RMInputView> {
  late Animation<Offset> _enterAnimation;
  late Animation<Offset> _exitAnimation;

  TextEditingController squatRMtController = TextEditingController();
  TextEditingController militarypressRMController = TextEditingController();
  TextEditingController deadliftRMController = TextEditingController();
  TextEditingController benchpressRMController = TextEditingController();

  void settingAnimation() {
    Tween<Offset> enterTransition =
        Tween<Offset>(begin: const Offset(1, 0), end: const Offset(0, 0));
    _enterAnimation = enterTransition.animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: Interval(
          GlobalVariables.get_loadingScreen_Screen2(),
          GlobalVariables.get_loadingScreen_Screen3(),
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
          GlobalVariables.get_loadingScreen_Screen3(),
          GlobalVariables.get_loadingScreen_Screen4(),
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
    squatRMtController.dispose();
    militarypressRMController.dispose();
    deadliftRMController.dispose();
    benchpressRMController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double fullDeviceWidth = MediaQuery.of(context).size.width;
    double heightUnit =
        fullDeviceHeight / GlobalVariables.get_loadingScreen_SizeUnitDivider();
    const MainAxisAlignment configColumnAlign = MainAxisAlignment.spaceAround;
    double topPadding = MediaQuery.of(context).viewPadding.top + 8;

    return SlideTransition(
      position: _enterAnimation,
      child: SlideTransition(
        position: _exitAnimation,
        child: SingleChildScrollView(
          child: Container(
            color: Colors.green,
            width: fullDeviceWidth,
            // constraints: BoxConstraints(
            //     maxHeight: heightUnit *
            //         GlobalVariables.get_loadingScreen_RatioUpper()),
            child: Padding(
              padding: EdgeInsets.fromLTRB(8, topPadding, 8, 8),
              child: Column(
                mainAxisAlignment: configColumnAlign,
                children: [
                  const Text(
                    "RM",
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
                  const Text(
                    "RM이란 최대한으로 들 수 있는 무게를 말합니다",
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Text("스쿼트: "),
                      Expanded(
                        child: TextFormField(
                          controller: squatRMtController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: "가능한 최대 무게를 입력해주세요.",
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Text("밀리터리 프레스: "),
                      Expanded(
                        child: TextFormField(
                          controller: militarypressRMController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: "가능한 최대 무게를 입력해주세요.",
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Text("데드리프트: "),
                      Expanded(
                        child: TextFormField(
                          controller: deadliftRMController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: "가능한 최대 무게를 입력해주세요.",
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Text("벤치프레스: "),
                      Expanded(
                        child: TextFormField(
                          controller: benchpressRMController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: "가능한 최대 무게를 입력해주세요.",
                          ),
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {
                      PreferenceController.setString(
                          "SQUAT_RM",
                          (squatRMtController.text == '')
                              ? '0'
                              : squatRMtController.text);
                      PreferenceController.setString(
                          "MILITARYPRESS_RM",
                          (militarypressRMController.text == '')
                              ? '0'
                              : militarypressRMController.text);
                      PreferenceController.setString(
                          "DEADLIFT_RM",
                          (deadliftRMController.text == '')
                              ? '0'
                              : deadliftRMController.text);
                      PreferenceController.setString(
                          "BENCHPRESS_RM",
                          (benchpressRMController.text == '')
                              ? '0'
                              : benchpressRMController.text);

                      widget.navigateToNextScreen(
                          GlobalVariables.get_loadingScreen_Screen4());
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
      ),
    );
  }
}
//
// //
// // class RMInputView extends StatefulWidget {
// //   const RMInputView({
// //     Key? key,
// //   }) : super(key: key);
// //
// //   @override
// //   State<RMInputView> createState() => _RMInputViewState();
// // }
// //
// // class _RMInputViewState extends State<RMInputView> {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       mainAxisAlignment: MainAxisAlignment.center,
// //       children: [
// //         const Text(
// //           "RM을 입력해 주세요",
// //           style: TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
// //         ),
// //         // Container(
// //         //   constraints: const BoxConstraints(maxWidth: 350, maxHeight: 250),
// //         //   child: Image.asset(
// //         //     g_PreConfigViewList[g_PreConfigViewIdx].imagePath,
// //         //     fit: BoxFit.contain,
// //         //   ),
// //         // ),
// //         const Text(
// //           "RM Input",
// //           style: TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
// //         ),
// //         progressButton(
// //           g_PreConfigViewIdx - 1,
// //           g_PreConfigViewList.length - 1,
// //         ),
// //         // nextOrFinishButton(
// //         //   context,
// //         //   true,
// //         // ),
// //       ],
// //     );
// //   }
// // }
