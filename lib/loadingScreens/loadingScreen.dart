import 'package:flutter/material.dart';

import 'views/center_next_button.dart';
import 'views/configurationFinishView.dart';
import 'views/programSelectView.dart';
import 'views/rmInputView.dart';
import 'views/sexSelectView.dart';
import 'views/weightInputView.dart';
import 'views/welcomeView.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  AnimationController? _animationController;

  @override
  void initState() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    _animationController?.animateTo(0.0);
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print("Animation Value ${_animationController?.value}");
    return Scaffold(
      backgroundColor: Colors.lightBlue,
      body: ClipRect(
        child: Stack(children: [
          // WelcomeView(
          //   animationController: _animationController!,
          // ),
          // SexSelectView(
          //   animationController: _animationController!,
          // ),
          // WeightInputView(
          //   animationController: _animationController!,
          // ),
          // RMInputView(
          //   animationController: _animationController!,
          // ),
          // ProgramSelectView(
          //   animationController: _animationController!,
          // ),
          // ConfigurationFinishView(
          //   animationController: _animationController!,
          // ),
          // // TopBackSkipView(
          // //   onBackClick: _onBackClick,
          // //   onSkipClick: _onSkipClick,
          // //   animationController: _animationController!,
          // // ),
          // const Divider(),
          // CenterNextButton(
          //   animationController: _animationController!,
          //   onNextClick: _onNextClick,
          // ),
        ]),
      ),
    );
  }

  void _onNextClick() {
    if (_animationController!.value >= 0 &&
        _animationController!.value <= 0.2) {
      _animationController?.animateTo(0.0);
    } else if (_animationController!.value > 0.2 &&
        _animationController!.value <= 0.4) {
      _animationController?.animateTo(0.6);
    } else if (_animationController!.value > 0.4 &&
        _animationController!.value <= 0.6) {
      _animationController?.animateTo(0.8);
    } else if (_animationController!.value > 0.6 &&
        _animationController!.value <= 0.8) {
      _ReadyClickButton();
    }
  }

  void _ReadyClickButton() {
    // Navigator.pop(context);
    _animationController?.animateTo(0.0);
  }
}
