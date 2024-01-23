import 'package:flutter/material.dart';
import 'package:wendler_fitness/globals.dart';

class PageIdxNavigator extends StatelessWidget {
  final AnimationController animationController;

  // final VoidCallback onNextClick;

  // final void Function(bool) onNextClick;

  const PageIdxNavigator({
    Key? key,
    required this.animationController,
    // required this.onNextClick,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double heightUnit = fullDeviceHeight /
        GlobalVariables.get_loadingScreen_SizeUnitDivider();

    return Padding(
      padding:
          EdgeInsets.only(bottom: 30 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // nextOrFinishButton(true),
          // const SizedBox(height: 10),
          AnimatedBuilder(
            animation: animationController,
            builder: (BuildContext context, Widget? child) {
              return progressButton();
            },
          ),
        ],
      ),
    );
  }

  Widget progressButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0;
            i < GlobalVariables.get_loadingScreen_Cnt();
            i++)
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 4),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 480),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                color: GlobalVariables.get_loadingScreen_CurIdx() == i
                    ? const Color(0xff132137)
                    : const Color(0xffE3E4E4),
              ),
              width: 25,
              height: 25,
            ),
          )
      ],
    );
  }

  Widget nextOrFinishButton(bool bNext) {
    if (bNext == false) {
      return Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 16.0),
        child: InkWell(
          onTap: () {
            // onNextClick();
          },
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '준비 완료 :-)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: Colors.white),
            ],
          ),
        ),
      );
    } else {
      return InkWell(
        onTap: () {
          // onNextClick();
        },
        child: const Icon(
          Icons.arrow_circle_right,
          size: 30,
        ),
      );
    }
  }
}

//
// class CenterNextButton extends StatelessWidget {
//   final AnimationController animationController;
//   final VoidCallback onNextClick;
//
//   const CenterNextButton(
//       {Key? key, required this.animationController, required this.onNextClick})
//       : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final topMoveAnimation =
//         Tween<Offset>(begin: const Offset(0, 5), end: const Offset(0, 0))
//             .animate(CurvedAnimation(
//       parent: animationController,
//       curve: const Interval(
//         0.0,
//         0.2,
//         curve: Curves.fastOutSlowIn,
//       ),
//     ));
//     final signUpMoveAnimation =
//         Tween<double>(begin: 0, end: 1.0).animate(CurvedAnimation(
//       parent: animationController,
//       curve: const Interval(
//         0.6,
//         0.8,
//         curve: Curves.fastOutSlowIn,
//       ),
//     ));
//     final loginTextMoveAnimation =
//         Tween<Offset>(begin: const Offset(0, 5), end: const Offset(0, 0))
//             .animate(CurvedAnimation(
//       parent: animationController,
//       curve: const Interval(
//         0.6,
//         0.8,
//         curve: Curves.fastOutSlowIn,
//       ),
//     ));
//
//     return Padding(
//       padding:
//           EdgeInsets.only(bottom: 16 + MediaQuery.of(context).padding.bottom),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.end,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           const Divider(),
//           SlideTransition(
//             position: topMoveAnimation,
//             child: AnimatedBuilder(
//               animation: animationController,
//               builder: (context, child) => AnimatedOpacity(
//                 opacity: animationController.value >= 0.2 &&
//                         animationController.value <= 0.6
//                     ? 1
//                     : 0,
//                 duration: const Duration(milliseconds: 480),
//                 child: progressButton(1, 2),
//               ),
//             ),
//           ),
//           SlideTransition(
//             position: topMoveAnimation,
//             child: AnimatedBuilder(
//               animation: animationController,
//               builder: (context, child) => Padding(
//                 padding: EdgeInsets.only(
//                     bottom: 38 - (38 * signUpMoveAnimation.value)),
//                 child: Container(
//                   height: 58,
//                   width: 58 + (200 * signUpMoveAnimation.value),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(
//                         8 + 32 * (1 - signUpMoveAnimation.value)),
//                     color: const Color(0xff132137),
//                   ),
//                   child: PageTransitionSwitcher(
//                     duration: const Duration(milliseconds: 480),
//                     reverse: signUpMoveAnimation.value < 0.7,
//                     transitionBuilder: (
//                       Widget child,
//                       Animation<double> animation,
//                       Animation<double> secondaryAnimation,
//                     ) {
//                       return SharedAxisTransition(
//                         fillColor: Colors.transparent,
//                         animation: animation,
//                         secondaryAnimation: secondaryAnimation,
//                         transitionType: SharedAxisTransitionType.vertical,
//                         child: child,
//                       );
//                     },
//                     child: signUpMoveAnimation.value > 0.7
//                         ? Column(
//                             children: [
//                               const Divider(),
//                               InkWell(
//                                 key: const ValueKey('Ready button'),
//                                 onTap: onNextClick,
//                                 child: const Padding(
//                                   padding:
//                                       EdgeInsets.only(left: 16.0, right: 16.0),
//                                   child: Row(
//                                     mainAxisAlignment:
//                                         MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         '준비 완료 :-)',
//                                         style: TextStyle(
//                                           color: Colors.white,
//                                           fontSize: 18,
//                                           fontWeight: FontWeight.w500,
//                                         ),
//                                       ),
//                                       Icon(Icons.arrow_forward_rounded,
//                                           color: Colors.white),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                               const Divider(),
//                             ],
//                           )
//                         : Column(
//                             children: [
//                               const Divider(),
//                               InkWell(
//                                 key: const ValueKey('next button'),
//                                 onTap: onNextClick,
//                                 child: const Padding(
//                                   padding: EdgeInsets.all(16.0),
//                                   child: Icon(Icons.arrow_forward_ios_rounded,
//                                       color: Colors.white),
//                                 ),
//                               ),
//                               const Divider(),
//                             ],
//                           ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
