import 'package:flutter/material.dart';

import '../../globals.dart';
import 'center_next_button.dart';

class SexSelectView extends StatefulWidget {
  const SexSelectView({
    Key? key,
  }) : super(key: key);

  @override
  State<SexSelectView> createState() => _SexSelectViewState();

  getUpperWidget(){
    return Null;
  }
}



class _SexSelectViewState extends State<SexSelectView> {

  @override
  Widget build(BuildContext context) {
    double fullDeviceHeight = MediaQuery
        .of(context)
        .size
        .height -
        MediaQuery
            .of(context)
            .viewPadding
            .top;
    double fullDeviceWidth = MediaQuery
        .of(context)
        .size
        .width;
    double heightUnit = fullDeviceHeight / 17;

    const MainAxisAlignment configColumnAlign = MainAxisAlignment.spaceAround;

    return Scaffold(
      backgroundColor: const Color(0xffF7EBE1),
      // backgroundColor: Colors.red,
      body: Padding(
        padding: EdgeInsets.only(
          top: heightUnit * 2,
          bottom: heightUnit,
        ),
        child: Column(
          mainAxisAlignment: configColumnAlign,
          children: [
            Container(
              constraints: BoxConstraints(maxHeight: heightUnit * 12),
              child: Column(
                mainAxisAlignment: configColumnAlign,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(
                      left: 50,
                      right: 50,
                    ),
                    child: Text(
                      "성별을 선택해 주세요",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 30,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // Image.asset(
                  //   g_PreConfigViewList[g_PreConfigViewIdx].imagePath,
                  //   fit: BoxFit.cover,
                  // ),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 50,
                      right: 50,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          height: heightUnit,
                          width: (fullDeviceWidth - 100 - 10) / 2,
                          child: FilledButton(
                            onPressed: () {},
                            child: const Text(
                              '남자',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: heightUnit,
                          width: (fullDeviceWidth - 100 - 10) / 2,
                          child: FilledButton(
                            onPressed: () {},
                            child: const Text(
                              '여자',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              constraints: BoxConstraints(maxHeight: heightUnit * 2),
              child:
              Column(
                mainAxisAlignment: configColumnAlign,
                children: [
                  nextOrFinishButton(
                    context,
                    true,
                    g_PreConfigViewList[++g_PreConfigViewIdx].navigateScreen!,
                  ),
                  const SizedBox(height: 10),
                  progressButton(
                    g_PreConfigViewIdx - 1, g_PreConfigViewList.length - 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
