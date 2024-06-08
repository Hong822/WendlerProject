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
            var textButton = TextButton(
              onPressed: () {
                Navigator.of(context).pop(index);
              },
              child: Text(buttons[index]),
            );
            return textButton;
          }),
        );
      },
    );
  }

  Widget loadingScreen(String sPageTitle, String sContext) {
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.contain,
          child: Text(sPageTitle),
        ),
      ),
      body: Center(
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Text(sContext),
              const CircularProgressIndicator(),
            ],
          )),
    );
  }

}
