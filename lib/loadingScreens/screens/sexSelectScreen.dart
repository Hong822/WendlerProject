import 'package:flutter/material.dart';

import '../../globals.dart';
import 'center_next_button.dart';

class SexSelectScreen extends StatefulWidget {
  const SexSelectScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<SexSelectScreen> createState() => _SexSelectScreenState();
}

class _SexSelectScreenState extends State<SexSelectScreen> {
  @override
  Widget build(BuildContext context) {
    double _fullDeviceHeight = MediaQuery.of(context).size.height - MediaQuery.of(context).viewPadding.top;
    double _fullDeviceWidth = MediaQuery.of(context).size.width;
    double _heightUnit = _fullDeviceHeight * 0.07;

    print(" ${_fullDeviceHeight} / ${_fullDeviceWidth} ");
    print(" ${_heightUnit}  ");

    return Scaffold(
      backgroundColor: const Color(0xffF7EBE1),
      // backgroundColor: Colors.red,
      body: Padding(
        padding: EdgeInsets.only(
          top: _heightUnit,
          bottom: _heightUnit,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Divider(color: Colors.red),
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
            const Divider(),
            SizedBox(
              width: _fullDeviceWidth,
              height: _heightUnit * 5,
              child: Image.asset(
                g_LoadingScreenList[g_LoadingScreenIdx].imagePath,
                fit: BoxFit.cover,
              ),
            ),
            const Divider(),
            Container(
              constraints: BoxConstraints(
                maxWidth: _fullDeviceWidth,
                maxHeight: _heightUnit * 2,
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: 50,
                  right: 50,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: _heightUnit,
                      width: (_fullDeviceWidth - 100 - 10) / 2,
                      child: ElevatedButton(
                        onPressed: () {},
                        child: Text(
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
                      height: _heightUnit,
                      width: (_fullDeviceWidth - 100 - 10) / 2,
                      child: ElevatedButton(
                        onPressed: () {},
                        child: Text(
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
            ),
            Divider(),
            Container(
              constraints: BoxConstraints(
                maxHeight: _heightUnit * 4,
              ),
              child: SizedBox(
                height: _heightUnit,
                child: Column(children: [
                  progressButton(
                    g_LoadingScreenIdx - 1,
                    g_LoadingScreenList.length - 1,
                  ),
                  Divider(),
                  nextOrFinishButton(
                    context,
                    true,
                    g_LoadingScreenList[++g_LoadingScreenIdx].navigateScreen!,
                    // g_LoadingScreenList[g_LoadingScreenIdx].navigateScreen!,
                  ),
                  Divider(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
