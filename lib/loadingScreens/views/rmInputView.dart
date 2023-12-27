import 'package:flutter/material.dart';
import 'package:wendler_fitness/loadingScreens/views/sexSelectView.dart';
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
        Container(
          constraints: const BoxConstraints(maxWidth: 350, maxHeight: 250),
          child: Image.asset(
            'assets/loadingImages/mood_dairy_image.png',
            fit: BoxFit.contain,
          ),
        ),
        const Text(
          "RM Input",
          style: TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
        ),
        progressButton(0, 5),
        nextOrFinishButton(true, const SexSelectView()),
      ],
    );
  }
}
