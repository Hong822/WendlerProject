import 'package:flutter/material.dart';

import '../../globals.dart';
import 'center_next_button.dart';

class ConfigurationFinishScreen extends StatefulWidget {
  const ConfigurationFinishScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<ConfigurationFinishScreen> createState() =>
      _ConfigurationFinishScreenState();
}

class _ConfigurationFinishScreenState extends State<ConfigurationFinishScreen> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 350, maxHeight: 350),
            child: Image.asset(
              g_LoadingScreenList[g_LoadingScreenIdx].imagePath,
              fit: BoxFit.contain,
            ),
          ),
          const Text(
            "Program을 선택해 주세요",
            style: TextStyle(fontSize: 25.0, fontWeight: FontWeight.bold),
          ),
          progressButton(
            g_LoadingScreenIdx - 1,
            g_LoadingScreenList.length - 1,
          ),
          nextOrFinishButton(
            context,
            false,
            null /*HomeScreen*/,
          ),
        ],
      ),
    );
  }
}
