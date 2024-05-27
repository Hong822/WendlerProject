import 'package:flutter/material.dart';

class Util {
  int mRound(num input, int diff) {
    return (input / diff).floor() * diff;
  }

  void printCallStack() {
    try {
      throw Exception('Printing call stack');
    } catch (e, stack) {
      print('Call Stack:\n$stack');
    }
  }

  Future<int?> showButtonPopup(
    BuildContext context,
    String title,
    String content,
    List<String> buttons,
  ) {
    return showDialog<int>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(
            content,
            textAlign: TextAlign.center,
          ),
          actions: List<Widget>.generate(buttons.length, (int index) {
            return TextButton(
              onPressed: () {
                Navigator.of(context).pop(index);
              },
              child: Text(buttons[index]),
            );
          }),
        );
      },
    );
  }
//
// Future<int?> showThreeButtonPopup(
//   BuildContext context,
//   String title,
//   String content,
//   String bt1,
//   String bt2,
//   String bt3,
// ) {
//   return showDialog<int>(
//     context: context,
//     builder: (BuildContext context) {
//       return AlertDialog(
//         title: Text(title),
//         content: Text(content),
//         actions: <Widget>[
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop(0);
//             },
//             child: Text(bt1),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop(1);
//             },
//             child: Text(bt2),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop(2);
//             },
//             child: Text(bt3),
//           ),
//         ],
//       );
//     },
//   );
// }
//
// Future<int?> showTwoButtonPopup(
//     BuildContext context,
//     String title,
//     String content,
//     String bt1,
//     String bt2,
//     ) {
//   return showDialog<int>(
//     context: context,
//     builder: (BuildContext context) {
//       return AlertDialog(
//         title: Text(title),
//         content: Text(content),
//         actions: <Widget>[
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop(0);
//             },
//             child: Text(bt1),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop(1);
//             },
//             child: Text(bt2),
//           ),
//         ],
//       );
//     },
//   );
// }
}
