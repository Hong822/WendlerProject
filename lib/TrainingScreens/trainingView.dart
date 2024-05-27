import 'package:flutter/material.dart';

class TrainingView extends StatefulWidget {
  final Animation<Offset> offsetAnimation;
  final bool isPage1;
  final String content;

  const TrainingView({
    Key? key,
    required this.offsetAnimation,
    required this.isPage1,
    required this.content,
  }) : super(key: key);

  @override
  State<TrainingView> createState() => _TrainingViewState();
}

class _TrainingViewState extends State<TrainingView> {
  @override
  Widget build(BuildContext context) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double fullDeviceWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      width: fullDeviceWidth,
      child: SlideTransition(
        position: widget.offsetAnimation,
        child: Container(
          color: (widget.isPage1 == true) ? Colors.green : Colors.blue,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.content,
                textAlign: TextAlign.center,
              ),
              // const Text("25KG"),
            ],
          ),
        ),
      ),
    );
  }
}
