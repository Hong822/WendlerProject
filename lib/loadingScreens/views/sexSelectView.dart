import 'package:flutter/material.dart';
import '../../globals/globalPreferenceController.dart';
import '../../globals/globalVariables.dart';

class SexSelectView extends StatefulWidget {
  final AnimationController animationController;
  final void Function(double) navigateToNextScreen;

  const SexSelectView({
    Key? key,
    required this.animationController,
    required this.navigateToNextScreen,
  }) : super(key: key);

  @override
  State<SexSelectView> createState() => _SexSelectViewState();
}

class _SexSelectViewState extends State<SexSelectView> {
  late Animation<double> _enterOpaqueAnimation;
  late Animation<Offset> _exitSlideAnimation;

  void settingAnimation() {
    Tween<double> opaqueTransition = Tween<double>(begin: 0.0, end: 1.0);
    _enterOpaqueAnimation = opaqueTransition.animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: Interval(
          GlobalVariables.get_loadingScreen_Screen0(),
          GlobalVariables.get_loadingScreen_Screen1(),
          curve: Curves.easeIn,
        ),
      ),
    );

    Tween<Offset> exitTransition =
        Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-1, 0));
    _exitSlideAnimation = exitTransition.animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: Interval(
          GlobalVariables.get_loadingScreen_Screen1(),
          GlobalVariables.get_loadingScreen_Screen2(),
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
  Widget build(BuildContext context) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double fullDeviceWidth = MediaQuery.of(context).size.width;
    double heightUnit =
        fullDeviceHeight / GlobalVariables.get_loadingScreen_SizeUnitDivider();

    double topPadding = MediaQuery.of(context).viewPadding.top + 8;

    return FadeTransition(
      opacity: _enterOpaqueAnimation,
      child: SlideTransition(
        position: _exitSlideAnimation,
        child: Container(
          color: Colors.blue,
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
                        "성별을 선택해주세요",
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SizedBox(
                      height: heightUnit,
                      width: (fullDeviceWidth - 100 - 10) / 2,
                      child: FilledButton(
                        onPressed: () {
                          PreferenceController.setString('SEX', "male");
                          PreferenceController.setString('WEEKNUMBER', "1");
                          PreferenceController.setString('LASTDAYNUMBER', "0");
                          widget.navigateToNextScreen(
                              GlobalVariables.get_loadingScreen_Screen2());
                        },
                        child: const Text(
                          '남자',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: heightUnit,
                      width: (fullDeviceWidth - 100 - 10) / 2,
                      child: FilledButton(
                        onPressed: () {
                          PreferenceController.setString('SEX', "female");
                          PreferenceController.setString('WEEKNUMBER', "1");
                          PreferenceController.setString('LASTDAYNUMBER', "0");
                          widget.navigateToNextScreen(
                            GlobalVariables.get_loadingScreen_Screen2(),
                          );
                        },
                        child: const Text(
                          '여자',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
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
