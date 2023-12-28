import 'package:flutter/material.dart';

import 'center_next_button.dart';

class SexSelectScreen extends StatefulWidget {
  const SexSelectScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<SexSelectScreen> createState() => _SexSelectScreenState();
}

class _SexSelectScreenState extends State<SexSelectScreen> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Relax",
            style: TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 64, right: 64, top: 16, bottom: 16),
            child: Text(
              "성별을 선택해 주세요             asdasdssssss           ",
              textAlign: TextAlign.center,
            ),
          ),
          Container(
            constraints: const BoxConstraints(maxWidth: 350, maxHeight: 250),
            child: Image.asset(
              'assets/loadingImages/relax_image.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 50),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ElevatedButton(
                onPressed: () {},
                child: Text("남자"),
              ),
              ElevatedButton(
                onPressed: () {},
                child: Text("여자"),
              )
            ],
          ),
          progressButton(1, 5),
          // nextOrFinishButton(true, const WelcomeView()),
          // nextOrFinishButton(true, const RMInputView()),
        ],
      ),
    );
  }
}
