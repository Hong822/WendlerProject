import 'package:flutter/material.dart';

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
    // final firstHalfAnimation =
    // Tween<Offset>(begin: const Offset(1, 0), end: const Offset(0, 0))
    //     .animate(CurvedAnimation(
    //   parent: widget.animationController,
    //   curve: const Interval(
    //     0.2,
    //     0.4,
    //     curve: Curves.fastOutSlowIn,
    //   ),
    // ));
    // final secondHalfAnimation =
    // Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-1, 0))
    //     .animate(CurvedAnimation(
    //   parent: widget.animationController,
    //   curve: const Interval(
    //     0.4,
    //     0.6,
    //     curve: Curves.fastOutSlowIn,
    //   ),
    // ));
    // final relaxFirstHalfAnimation =
    // Tween<Offset>(begin: const Offset(2, 0), end: const Offset(0, 0))
    //     .animate(CurvedAnimation(
    //   parent: widget.animationController,
    //   curve: const Interval(
    //     0.2,
    //     0.4,
    //     curve: Curves.fastOutSlowIn,
    //   ),
    // ));
    // final relaxSecondHalfAnimation =
    // Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-2, 0))
    //     .animate(CurvedAnimation(
    //   parent: widget.animationController,
    //   curve: const Interval(
    //     0.4,
    //     0.6,
    //     curve: Curves.fastOutSlowIn,
    //   ),
    // ));
    //
    // final imageFirstHalfAnimation =
    // Tween<Offset>(begin: const Offset(4, 0), end: const Offset(0, 0))
    //     .animate(CurvedAnimation(
    //   parent: widget.animationController,
    //   curve: const Interval(
    //     0.2,
    //     0.4,
    //     curve: Curves.fastOutSlowIn,
    //   ),
    // ));
    // final imageSecondHalfAnimation =
    // Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-4, 0))
    //     .animate(CurvedAnimation(
    //   parent: widget.animationController,
    //   curve: const Interval(
    //     0.4,
    //     0.6,
    //     curve: Curves.fastOutSlowIn,
    //   ),
    // ));

    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 350, maxHeight: 250),
            child: Image.asset(
              'assets/loadingImages/care_image.png',
              fit: BoxFit.contain,
            ),
          ),
          const Text(
            "WeightInput",
            style:
            TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
          ),
          const Padding(
            padding:
            EdgeInsets.only(left: 64, right: 64, bottom: 16, top: 16),
            child: Text(
              "Lorem ipsum dolor sit amet,consectetur adipiscing elit,sed do eiusmod tempor incididunt ut labore",
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
