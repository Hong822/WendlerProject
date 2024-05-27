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

  Future<int?> showPopup(
    BuildContext context,
    String title,
    String content,
  ) {
    return showDialog<int>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(0);
              },
              child: Text('계속 진행'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(1);
              },
              child: Text('건너 뛰기'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(2);
              },
              child: Text('종료'),
            ),
          ],
        );
      },
    );
  }
}
