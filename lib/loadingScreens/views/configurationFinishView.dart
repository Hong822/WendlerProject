import 'package:flutter/material.dart';

import '../../globals.dart';
import 'center_next_button.dart';

class ConfigurationFinishView extends StatefulWidget {
  const ConfigurationFinishView({
    Key? key,
  }) : super(key: key);

  @override
  State<ConfigurationFinishView> createState() =>
      _ConfigurationFinishViewState();
}

class _ConfigurationFinishViewState extends State<ConfigurationFinishView> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 350, maxHeight: 350),
            // child: Image.asset(
            //   g_PreConfigViewList[g_PreConfigViewIdx].imagePath,
            //   fit: BoxFit.contain,
            // ),
          ),
          const Text(
            "Program을 선택해 주세요",
            style: TextStyle(fontSize: 25.0, fontWeight: FontWeight.bold),
          ),
          progressButton(
            g_PreConfigViewIdx - 1,
            g_PreConfigViewList.length - 1,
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
