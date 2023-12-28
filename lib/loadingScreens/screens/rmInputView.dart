import 'package:flutter/material.dart';
import '../../globals.dart';
import 'center_next_button.dart';

class RMInputScreen extends StatefulWidget {
  const RMInputScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<RMInputScreen> createState() => _RMInputScreenState();
}

class _RMInputScreenState extends State<RMInputScreen> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "RM을 입력해 주세요",
          style: TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
        ),
        Container(
          constraints: const BoxConstraints(maxWidth: 350, maxHeight: 250),
          child: Image.asset(
            g_LoadingScreenList[g_LoadingScreenIdx].imagePath,
            fit: BoxFit.contain,
          ),
        ),
        const Text(
          "RM Input",
          style: TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
        ),
        progressButton(
          g_LoadingScreenIdx - 1,
          g_LoadingScreenList.length - 1,
        ),
        nextOrFinishButton(
          context,
          true,
          g_LoadingScreenList[++g_LoadingScreenIdx].navigateScreen!,
        ),
      ],
    );
  }
}
