import 'package:flutter/material.dart';

abstract class views {
  Widget getUpperLayer(
    double fullDeviceWidth,
    double heightUnit,
    MainAxisAlignment configColumnAlign,
  ) {
    return Container(); // Replace this with your actual widget
  }

  Widget getLowerLayer(
    context,
    double fullDeviceWidth,
    double heightUnit,
    MainAxisAlignment configColumnAlign,
    VoidCallback onNextClick,
  ) {
    return Container(); // Replace this with your actual widget
  }
}
