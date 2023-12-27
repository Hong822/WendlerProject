import 'package:flutter/material.dart';

class SexSelectView extends StatefulWidget {

  const SexSelectView({
    Key? key,
  }) : super(key: key);

  @override
  State<SexSelectView> createState() => _SexSelectViewState();
}

class _SexSelectViewState extends State<SexSelectView> {
  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        // mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Text(
          //   "Relax",
          //   style: TextStyle(fontSize: 26.0, fontWeight: FontWeight.bold),
          // ),
          // Padding(
          //   padding:
          //       EdgeInsets.only(left: 64, right: 64, top: 16, bottom: 16),
          //   child: Text(
          //     "성별을 선택해 주세요             asdasdssssss           ",
          //     textAlign: TextAlign.center,
          //   ),
          // ),
          Container(
            color: Colors.red,
            width: 200,
            height: 200,
            constraints: const BoxConstraints(maxWidth: 350, maxHeight: 250),
            // child: Image.asset(
            //   'assets/loadingImages/relax_image.png',
            //   fit: BoxFit.contain,
            // ),
          ),
          // Divider(),
          // SizedBox(height: 50),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceAround,
          //   children: [
          //     ElevatedButton(
          //       onPressed: () {},
          //       child: Text("남자"),
          //     ),
          //     ElevatedButton(
          //       onPressed: () {},
          //       child: Text("여자"),
          //     )
          //   ],
          // )
        ],
      ),
    );
  }
}
