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
  //
  // String _getRoutineContent(bool isPage1) {
  //   return (isPage1)? "1번째 페이지": "2번째 페이지";
  //   // String contentOfPage = "${widget.workoutOfToday}\n";
  //   // // contentOfPage +=
  //   // //     setContentOfPage(isPage1, (isPage1) ? curRoutineIdx : ++curRoutineIdx);
  //   // if (isPage1) {
  //   //   contentOfPage1 = contentOfPage;
  //   // } else {
  //   //   contentOfPage2 = contentOfPage;
  //   // }
  //   // if (isPage1) {
  //   //   return contentOfPage1;
  //   // } else {
  //   //   return contentOfPage2;
  //   // }
  //   // // return addRoutineCompleteMessage(contentOfPage, isPage1);
  //   // // } else {
  //   // //   print("오늘의 운동을 완료하였습니다. 오늘도 더 강해졌습니다.");
  //   // //   return "오늘의 운동을 완료하였습니다. 오늘도 더 강해졌습니다.";
  //   // // }
  // }
//
// String setContentOfPage(bool isPage1, int targetRoutineIdx) {
//   String contentOfPage = "";
//   String tempStr = "\n";
//   if (isPage1) {
//     tempStr += "첫번째 페이지";
//     tempStr += (bP1Visible) ? " (보임)" : " (안 보임)";
//   } else {
//     tempStr += "두번째 페이지";
//     tempStr += (bP1Visible) ? " (안 보임)" : " (보임)";
//   }
//   // tempStr += "\ncurRoutineIdx: $curRoutineIdx";
//   tempStr += "\n\n";
//   contentOfPage += tempStr;
//   contentOfPage += "${widget.totalSet[targetRoutineIdx][0]}입니다.\n";
//   contentOfPage +=
//   "${widget.totalSet[targetRoutineIdx][1]}kg, ${widget.totalSet[targetRoutineIdx][2]}번";
//
//   print("============");
//   print(contentOfPage);
//   print("============");
//
//   return contentOfPage;
// }
}
