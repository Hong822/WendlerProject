import 'package:flutter/material.dart';

class RMInputView extends StatefulWidget {
  final AnimationController animationController;

  const RMInputView({
    Key? key,
    required this.animationController,
  }) : super(key: key);

  @override
  State<RMInputView> createState() => _RMInputViewState();
}

class _RMInputViewState extends State<RMInputView> {
  @override
  Widget build(BuildContext context) {
    final firstHalfAnimation =
    Tween<Offset>(begin: const Offset(1, 0), end: const Offset(0, 0))
        .animate(CurvedAnimation(
      parent: widget.animationController,
      curve: const Interval(
        0.4,
        0.6,
        curve: Curves.fastOutSlowIn,
      ),
    ));
    final secondHalfAnimation =
    Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-1, 0))
        .animate(CurvedAnimation(
      parent: widget.animationController,
      curve: const Interval(
        0.6,
        0.8,
        curve: Curves.fastOutSlowIn,
      ),
    ));
    final rmFirstHalfAnimation =
    Tween<Offset>(begin: const Offset(2, 0), end: const Offset(0, 0))
        .animate(CurvedAnimation(
      parent: widget.animationController,
      curve: const Interval(
        0.4,
        0.6,
        curve: Curves.fastOutSlowIn,
      ),
    ));
    final rmSecondHalfAnimation =
    Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-2, 0))
        .animate(CurvedAnimation(
      parent: widget.animationController,
      curve: const Interval(
        0.6,
        0.8,
        curve: Curves.fastOutSlowIn,
      ),
    ));

    final imageFirstHalfAnimation =
    Tween<Offset>(begin: const Offset(4, 0), end: const Offset(0, 0))
        .animate(CurvedAnimation(
      parent: widget.animationController,
      curve: const Interval(
        0.4,
        0.6,
        curve: Curves.fastOutSlowIn,
      ),
    ));
    final imageSecondHalfAnimation =
    Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-4, 0))
        .animate(CurvedAnimation(
      parent: widget.animationController,
      curve: const Interval(
        0.6,
        0.8,
        curve: Curves.fastOutSlowIn,
      ),
    ));

    return SlideTransition(
      position: firstHalfAnimation,
      child: SlideTransition(
        position: secondHalfAnimation,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "RM을 입력해 주세요",
                style: TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
              ),
              SlideTransition(
                position: imageFirstHalfAnimation,
                child: SlideTransition(
                  position: imageSecondHalfAnimation,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 350, maxHeight: 250),
                    child: Image.asset(
                      'assets/loadingImages/mood_dairy_image.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              SlideTransition(
                position: rmFirstHalfAnimation,
                child: SlideTransition(
                  position: rmSecondHalfAnimation,
                  child: const Text(
                    "RM Input",
                    style:
                    TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
                  ),
                ),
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
        ),
      ),
    );
  }
}
