
import 'package:flutter/material.dart';

class PreviewView extends StatefulWidget {
  final AnimationController animationController;

  const PreviewView({Key? key, required this.animationController})
      : super(key: key);

  @override
  State<PreviewView> createState() => _PreviewViewState();
}

class _PreviewViewState extends State<PreviewView> {
  late Animation<Offset> _exitAnimation;

  @override
  void initState() {
    Tween<Offset> exitTransition =
    Tween<Offset>(begin: const Offset(0, 0), end: const Offset(-1, 0));
    _exitAnimation = exitTransition.animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: const Interval(
          0.0,
          0.2,
          curve: Curves.fastOutSlowIn,
        ),
      ),
    );
    super.initState();
  }

  @override
  void dispose() {
    // _animationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _exitAnimation,
      child: Container(
        color: Colors.green,
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: Icon(Icons.settings),
            ),

            OutlinedButton(
              onPressed: () {
                widget.animationController.animateTo(0.2);
              },
              child: const Text("시작"),
            ),
          ],
        ),
      ),
    );
  }
}
