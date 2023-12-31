import 'package:flutter/material.dart';
import 'package:wendler_fitness/loadingScreens/views/configurationFinishView.dart';
import 'package:wendler_fitness/loadingScreens/views/programSelectView.dart';
import 'package:wendler_fitness/loadingScreens/views/rmInputView.dart';
import 'package:wendler_fitness/loadingScreens/views/sexSelectView.dart';
import 'package:wendler_fitness/loadingScreens/views/weightInputView.dart';

class PreConfigViewList {
  PreConfigViewList({
    this.navigateScreen,
  });

  Widget? navigateScreen;

  static List<PreConfigViewList> viewList = [
    PreConfigViewList(
      navigateScreen: const SexSelectView(),
    ),
    PreConfigViewList(
      navigateScreen: const WeightInputView(),
    ),
    PreConfigViewList(
      navigateScreen: const RMInputView(),
    ),
    PreConfigViewList(
      navigateScreen: const ProgramSelectView(),
    ),
    PreConfigViewList(
      navigateScreen: const ConfigurationFinishView(),
    ),
  ];
}
