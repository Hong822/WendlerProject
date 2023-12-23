import 'package:flutter/material.dart';

import 'loadingScreens/loadingScreen.dart';

class HomeList {
  HomeList({
    this.navigateScreen,
    this.imagePath = '',
  });

  Widget? navigateScreen;
  String imagePath;

  static List<HomeList> homeList = [
    HomeList(
      imagePath: 'assets/loadingImages/initialScreen.png',
      navigateScreen: const LoadingScreen(),
    ),
    // HomeList(
    //   imagePath: 'assets/hotel/hotel_booking.png',
    //   navigateScreen: HotelHomeScreen(),
    // ),
    // HomeList(
    //   imagePath: 'assets/fitness_app/fitness_app.png',
    //   navigateScreen: FitnessAppHomeScreen(),
    // ),
    // HomeList(
    //   imagePath: 'assets/design_course/design_course.png',
    //   navigateScreen: DesignCourseHomeScreen(),
    // ),
  ];
}

