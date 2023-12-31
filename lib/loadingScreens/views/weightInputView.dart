import 'package:flutter/material.dart';

import '../../globals.dart';
import 'center_next_button.dart';

class WeightInputView extends StatefulWidget {
  const WeightInputView({
    Key? key,
  }) : super(key: key);

  @override
  State<WeightInputView> createState() => _WeightInputViewState();
}

class _WeightInputViewState extends State<WeightInputView> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Container(
          //   constraints: const BoxConstraints(maxWidth: 350, maxHeight: 250),
          //   child: Image.asset(
          //     g_PreConfigViewList[g_PreConfigViewIdx].imagePath,
          //     fit: BoxFit.contain,
          //   ),
          // ),
          const Text(
            "WeightInput",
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
      ),
    );
  }
}
