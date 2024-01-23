import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:wendler_fitness/loadingScreens/preConfigScreen.dart';
import 'package:wendler_fitness/globals.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _transAnimation;

  bool bLoadingFinish = false;
  DateTime? startTick;

  loadPref() async {
    print("in");
    await SharedPreferenceSingleTon.init(); // SharedPreferences 초기화
    print("out");
    GlobalVariables.setPreferenceData();
    bLoadingFinish = true;
    print("bLoadingFinish = $bLoadingFinish");
  }

  void settingAnimation() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animationController.addListener(() {
      print(
          "Splash Value ${_animationController.value} / Status ${_animationController.status}");

      // Check if the animation has completed
      if (_animationController.status == AnimationStatus.completed) {
        DateTime endTick = DateTime.now();
        int diff = endTick.difference(startTick!).inMilliseconds;
        print("TimeGap = $diff");
        // Navigation to PreConfigScreen when animation is complete
        Navigator.push<dynamic>(
          context,
          MaterialPageRoute<dynamic>(
            builder: (BuildContext context) =>
                // (sex == '') ? const PreConfigScreen() : const HomeScreen(),
                const PreConfigScreen(),
            // const HomeScreen(),
          ),
        );
      }
    });

    Tween<Offset> exitTransition =
        Tween<Offset>(begin: const Offset(0, 0), end: const Offset(0, -1));
    _transAnimation = exitTransition.animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.fastOutSlowIn,
      ),
    );
  }

  openSQFDB() async {
    // 데이터베이스 경로 설정
    String databasePath = await getDatabasesPath();
    String path = "$databasePath/example.db";

    print(path);
    // 데이터베이스 열기
    Database database = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        // 테이블 생성
        await db.execute(
            "CREATE TABLE my_table(id INTEGER PRIMARY KEY, name TEXT, age INTEGER)");
      },
      onUpgrade: (db, oldVersion, newVersion) {},
    );
  }

  @override
  void initState() {
    super.initState();
    loadPref();
    settingAnimation();
    openSQFDB();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print("build");
    return Scaffold(
      // backgroundColor: const Color(0xffF7EBE1),
      body: SlideTransition(
        position: _transAnimation,
        child: Column(
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              height: (MediaQuery.of(context).size.height) * 0.7,
              child: Image.asset(
                'assets/loadingImages/splashScreen.png',
                fit: BoxFit.cover,
              ),
            ),
            AddStartButton(),
          ],
        ),
      ),
    );
  }

  AddStartButton() {
    print("AddStartButton / bLoadingFinish = $bLoadingFinish");
    if (bLoadingFinish) {
      return Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
        child: InkWell(
          onTap: () {
            startTick = DateTime.now();
            setState(() {
              _animationController.reset();
              _animationController.forward();
              // _animationController.animateTo(0.4);
            });
          },
          child: Container(
            height: 58,
            padding: const EdgeInsets.only(
              left: 56.0,
              right: 56.0,
              top: 16,
              bottom: 16,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38.0),
              color: const Color(0xff132137),
            ),
            child: Text(
              (GlobalVariables.get_Preference_Sex() == '')
                  ? "초기 설정화면으로 이동"
                  : "운동 시작",
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ),
        ),
      );
    } else {
      return Stack(
        alignment: Alignment.center,
        children: [
          Text("로딩 중..."),
          CircularProgressIndicator(),
        ],
      );
    }
  }
}
