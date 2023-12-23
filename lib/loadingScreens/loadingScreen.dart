import 'package:flutter/material.dart';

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
          // @ToDo: Change the stack depending on Preset.
          WelcomeView(
            animationController: _animationController!,
          ),
        ]),
      ),
    );
  }
}
