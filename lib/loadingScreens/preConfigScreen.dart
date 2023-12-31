import 'package:flutter/material.dart';

import '../../globals.dart';

class PreConfigScreen extends StatefulWidget {
  const PreConfigScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<PreConfigScreen> createState() => _PreConfigScreenState();
}

class _PreConfigScreenState extends State<PreConfigScreen> {
  @override
  Widget build(BuildContext context) {
    double fullDeviceHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewPadding.top;
    double fullDeviceWidth = MediaQuery.of(context).size.width;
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
            GetUpperWidget(),
            GetLowerWidget(),


          ],
        ),
      ),
    );
  }
}

GetUpperWidget() {
  return null;
  // Container(
  //   constraints: BoxConstraints(maxHeight: heightUnit * 12),
  //   child: g_PreConfigViewList[g_PreConfigViewIdx].UpperWidget,
  // ),
}

GetLowerWidget() {
  return null;
  // Container(
  //   constraints: BoxConstraints(maxHeight: heightUnit * 2),
  //   child: g_PreConfigViewList[g_PreConfigViewIdx].LowerWidget,
  // ),
}
