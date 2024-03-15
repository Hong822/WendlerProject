import 'package:flutter/material.dart';
import '../../globals/globalPreferenceController.dart';
import '../../globals/globalVariables.dart';

class WeightInputView extends StatefulWidget {
  final AnimationController animationController;
  final void Function(double) navigateToNextScreen;

  const WeightInputView({
    Key? key,
    required this.animationController,
    required this.navigateToNextScreen,
  }) : super(key: key);

  @override
  State<WeightInputView> createState() => _WeightInputViewState();
}

class _WeightInputViewState extends State<WeightInputView> {
  late Animation<Offset> _enterAnimation;
  late Animation<Offset> _exitAnimation;

  TextEditingController weightController = TextEditingController();

  void settingAnimation() {
    Tween<Offset> enterTransition =
        Tween<Offset>(begin: const Offset(1, 0), end: const Offset(0, 0));
    _enterAnimation = enterTransition.animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: Interval(
          GlobalVariables.get_loadingScreen_Screen1(),
          GlobalVariables.get_loadingScreen_Screen2(),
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
          GlobalVariables.get_loadingScreen_Screen2(),
          GlobalVariables.get_loadingScreen_Screen3(),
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
    weightController.dispose();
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
        child: SizedBox(
          // color: Colors.red,
          width: fullDeviceWidth,
          // constraints: BoxConstraints(
          //   maxHeight:
          //       heightUnit * GlobalVariables.get_loadingScreen_RatioUpper(),
          // ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, topPadding, 8, 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const Text(
                  "Weight",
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
                TextFormField(
                  controller: weightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: "몸무게를 입력해 주세요. (kg)",
                  ),
                ),
                ...numberPadButtons(),
                ElevatedButton(
                  onPressed: () {
                    PreferenceController.setString(
                        "WEIGHT",
                        (weightController.text == '')
                            ? '0'
                            : weightController.text);
                    widget.navigateToNextScreen(
                      GlobalVariables.get_loadingScreen_Screen3(),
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

  numberPadButtons() {
    const double nButtonWidth = 100;
    const double nButtonHeight = 20;

    List<Widget> numberRows = [];

    //From 1 to 9
    for (int i = 1; i < 10; i += 3) {
      List<Widget> rowChild = [];
      for (int j = i; j <= i + 2; j++) {
        rowChild.add(
          Padding(
            padding: const EdgeInsets.all(0.5),
            child: TextButton(
              style: ButtonStyle(
                  // fixedSize: MaterialStateProperty.all(
                  //     const Size(nButtonWidth, nButtonHeight)),
                  backgroundColor: MaterialStateProperty.all(Colors.red)),
              onPressed: () {
                weightController.text += j.toString();
              },
              child: Text("$j"),
            ),
          ),
        );
      }
      numberRows.add(
        Container(
          color: Colors.green,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: rowChild,
          ),
        ),
      );
    }

    //for the last row
    numberRows.add(
      Container(
        color: Colors.blue,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Padding(
              padding: const EdgeInsets.all(0.5),
              child: TextButton(
                style: ButtonStyle(
                    // fixedSize: MaterialStateProperty.all(
                    //     const Size(nButtonWidth, nButtonHeight)),
                    backgroundColor: MaterialStateProperty.all(Colors.red)),
                onPressed: () {
                  String curWeight = weightController.text;
                  weightController.text =
                      curWeight.substring(0, curWeight.length - 1);
                },
                child: const Text("삭제"),
              ),
            ),
            TextButton(
              style: ButtonStyle(
                  fixedSize: MaterialStateProperty.all(
                      const Size(nButtonWidth, nButtonHeight)),
                  backgroundColor: MaterialStateProperty.all(Colors.red)),
              onPressed: () {
                weightController.text += 0.toString();
              },
              child: const Text("0"),
            ),
            TextButton(
              style: ButtonStyle(
                  fixedSize: MaterialStateProperty.all(
                      const Size(nButtonWidth, nButtonHeight)),
                  backgroundColor: MaterialStateProperty.all(Colors.red)),
              onPressed: () {
                weightController.text = '';
              },
              child: const Text("전부 삭제"),
            ),
          ],
        ),
      ),
    );
    return numberRows;
  }
}
