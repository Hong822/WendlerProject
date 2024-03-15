import 'package:flutter/material.dart';
import '../../globals/globalVariables.dart';

class ConfigurationFinishView extends StatefulWidget {
  final AnimationController animationController;
  final void Function() navigateToNextScreen;

  const ConfigurationFinishView({
    Key? key,
    required this.animationController,
    required this.navigateToNextScreen,
  }) : super(key: key);

  @override
  State<ConfigurationFinishView> createState() =>
      _ConfigurationFinishViewState();
}

class _ConfigurationFinishViewState extends State<ConfigurationFinishView> {
  late Animation<Offset> _enterAnimation;

  void settingAnimation() {
    Tween<Offset> enterTransition =
        Tween<Offset>(begin: const Offset(1, 0), end: const Offset(0, 0));

    _enterAnimation = enterTransition.animate(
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
    double heightUnit = fullDeviceHeight / GlobalVariables.get_loadingScreen_SizeUnitDivider();

    double topPadding = MediaQuery.of(context).viewPadding.top + 8;

    return SlideTransition(
      position: _enterAnimation,
      child: Container(
        alignment: Alignment.center,
        color: Colors.purple,
        constraints:
            BoxConstraints(maxHeight: heightUnit * GlobalVariables.get_loadingScreen_RatioUpper()),
        child: Padding(
          padding: EdgeInsets.fromLTRB(8, topPadding, 8, 8),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const Text(
                      "설정을 끝 맞췄습니다.",
                      // g_PreConfigViewList[g_PreConfigViewIdx].introText,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 30,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Image.asset(
                      "assets/loadingImages/relax_image.png",
                      fit: BoxFit.cover,
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  widget.navigateToNextScreen();
                },
                child: const IntrinsicWidth(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("트레이닝 시작"),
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
    );
  }
}

//
// class ConfigurationFinishView extends StatefulWidget {
//   const ConfigurationFinishView({
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   State<ConfigurationFinishView> createState() =>
//       _ConfigurationFinishViewState();
// }
//
// class _ConfigurationFinishViewState extends State<ConfigurationFinishView> {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 100),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             constraints: const BoxConstraints(maxWidth: 350, maxHeight: 350),
//             // child: Image.asset(
//             //   g_PreConfigViewList[g_PreConfigViewIdx].imagePath,
//             //   fit: BoxFit.contain,
//             // ),
//           ),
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
//           //   false,
//           // ),
//         ],
//       ),
//     );
//   }
// }
