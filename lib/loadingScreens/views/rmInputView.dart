import 'package:flutter/material.dart';
import '../../globals.dart';
import 'center_next_button.dart';

class RMInputView extends StatefulWidget {
  const RMInputView({
    Key? key,
  }) : super(key: key);

  @override
  State<RMInputView> createState() => _RMInputViewState();
}

class _RMInputViewState extends State<RMInputView> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "RM을 입력해 주세요",
          style: TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
        ),
        // Container(
        //   constraints: const BoxConstraints(maxWidth: 350, maxHeight: 250),
        //   child: Image.asset(
        //     g_PreConfigViewList[g_PreConfigViewIdx].imagePath,
        //     fit: BoxFit.contain,
        //   ),
        // ),
        const Text(
          "RM Input",
          style: TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
        ),
        progressButton(
          g_PreConfigViewIdx - 1,
          g_PreConfigViewList.length - 1,
        ),
        nextOrFinishButton(
          context,
          true,
          g_PreConfigViewList[++g_PreConfigViewIdx].navigateScreen!,
        ),
      ],
    );
  }
}
