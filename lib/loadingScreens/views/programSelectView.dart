import 'package:flutter/material.dart';

import '../../globals.dart';
import 'center_next_button.dart';

class ProgramSelectView extends StatefulWidget {
  const ProgramSelectView({
    Key? key,
  }) : super(key: key);

  @override
  State<ProgramSelectView> createState() => _ProgramSelectViewState();
}

class _ProgramSelectViewState extends State<ProgramSelectView> {
  @override
  Widget build(BuildContext context) {
    // final firstHalfAnimation =
    //     Tween<Offset>(begin: const Offset(1, 0), end: const Offset(0, 0)).animate(
    //   CurvedAnimation(
    //     parent: widget.animationController,
    //     curve: const Interval(
    //       0.6,
    //       0.8,
    //       curve: Curves.fastOutSlowIn,
    //     ),
    //   ),
    // );
    // final secondHalfAnimation =
    //     Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-1, 0)).animate(
    //   CurvedAnimation(
    //     parent: widget.animationController,
    //     curve: const Interval(
    //       0.8,
    //       1.0,
    //       curve: Curves.fastOutSlowIn,
    //     ),
    //   ),
    // );
    //
    // final welcomeFirstHalfAnimation =
    //     Tween<Offset>(begin: const Offset(2, 0), end: const Offset(0, 0))
    //         .animate(CurvedAnimation(
    //   parent: widget.animationController,
    //   curve: const Interval(
    //     0.6,
    //     0.8,
    //     curve: Curves.fastOutSlowIn,
    //   ),
    // ));
    //
    // final welcomeImageAnimation =
    //     Tween<Offset>(begin: const Offset(4, 0), end: const Offset(0, 0))
    //         .animate(CurvedAnimation(
    //   parent: widget.animationController,
    //   curve: const Interval(
    //     0.6,
    //     0.8,
    //     curve: Curves.fastOutSlowIn,
    //   ),
    // ));
    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Container(
          //   constraints: const BoxConstraints(maxWidth: 350, maxHeight: 350),
          //   child: Image.asset(
          //     g_PreConfigViewList[g_PreConfigViewIdx].imagePath,
          //     fit: BoxFit.contain,
          //   ),
          // ),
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
            true,
            g_PreConfigViewList[++g_PreConfigViewIdx].navigateScreen!,
          ),
        ],
      ),
    );
  }
}
