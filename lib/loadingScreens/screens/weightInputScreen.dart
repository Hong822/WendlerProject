import 'package:flutter/material.dart';

import '../../globals.dart';
import 'center_next_button.dart';

class WeightInputScreen extends StatefulWidget {
  const WeightInputScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<WeightInputScreen> createState() => _WeightInputScreenState();
}

class _WeightInputScreenState extends State<WeightInputScreen> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 350, maxHeight: 250),
            child: Image.asset(
              g_LoadingScreenList[g_LoadingScreenIdx].imagePath,
              fit: BoxFit.contain,
            ),
          ),
          const Text(
            "WeightInput",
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
      ),
    );
  }
}
