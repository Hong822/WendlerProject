import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class PreferenceController {
  static late SharedPreferences _preferences;

  // 싱글톤 인스턴스를 가져오는 메서드
  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
    // await _preferences.clear();
  }

  // KEY List for Preference
  // 'SEX',   - String
  // 'WEIGHT',  - String
  // 'SQUAT_RM', 'MILITARYPRESS_RM', 'DEADLIFT_RM', 'BENCHPRESS_RM',   - String
  // 'WEEKNUMBER',  - String
  // 'LASTDAYNUMBER', - String
  // 'WORKOUTPROGRAM',  - String
  // 'ROUTINEORDER';   - List<String>

  // SharedPreferences에 값을 저장하는 메서드
  static void setString(String key, String value) {
    // if (value == '') value = '0';
    // print("setString = $key, $value");
    _preferences.setString(key, value);
  }

  static void setStringList(String key, List<String> value) {
    _preferences.setStringList(key, value);
    // print("inSetStingList = $value");
  }

  // SharedPreferences에서 값을 가져오는 메서드
  static String getString(String key, String defaultValue) {
    // print("InGetString : $key = ${_preferences.getString(key)}");
    return _preferences.getString(key) ?? defaultValue;
  }

  static List<String> getStringList(String key) {
    // print("inGetStringList: $key = ${_preferences.getStringList(key)}");
    return _preferences.getStringList(key) ?? [];
  }
}

class GlobalVariables {
  GlobalVariables._privateConstructor();

  static final GlobalVariables _instance =
      GlobalVariables._privateConstructor();

  // 외부에서 접근할 수 있는 팩토리 메서드
  factory GlobalVariables() {
    return _instance;
  }

  static const int _gLoadingScreen_SizeUnitDivider = 10;
  static const int _gLoadingScreen_RatioUpper = 9;
  static const int _gLoadingScreen_RatioLower =
      _gLoadingScreen_SizeUnitDivider - _gLoadingScreen_RatioUpper;

  static int get_loadingScreen_SizeUnitDivider() =>
      _gLoadingScreen_SizeUnitDivider;

  static int get_loadingScreen_RatioUpper() => _gLoadingScreen_RatioUpper;

  static int get_loadingScreen_RatioLower() => _gLoadingScreen_RatioLower;
  static const int _gLoadingScreen_Cnt = 6;
  static const double _animationStep = 1 / _gLoadingScreen_Cnt;

  static const double _gLoadingScreen_Screen0 = 0.0;
  static const double _gLoadingScreen_Screen1 = _animationStep;
  static const double _gLoadingScreen_Screen2 = _animationStep * 2;
  static const double _gLoadingScreen_Screen3 = _animationStep * 3;
  static const double _gLoadingScreen_Screen4 = _animationStep * 4;
  static const double _gLoadingScreen_Screen5 = _animationStep * 5;
  static const double _gLoadingScreen_Screen6 = 1.0;

  static int _gLoadingScreen_CurIdx = 0;

  static int get_loadingScreen_Cnt() => _gLoadingScreen_Cnt;

  static double get_loadingScreen_Screen0() => _gLoadingScreen_Screen0;

  static double get_loadingScreen_Screen1() => _gLoadingScreen_Screen1;

  static double get_loadingScreen_Screen2() => _gLoadingScreen_Screen2;

  static double get_loadingScreen_Screen3() => _gLoadingScreen_Screen3;

  static double get_loadingScreen_Screen4() => _gLoadingScreen_Screen4;

  static double get_loadingScreen_Screen5() => _gLoadingScreen_Screen5;

  static double get_loadingScreen_Screen6() => _gLoadingScreen_Screen6;

  static int get_loadingScreen_CurIdx() => _gLoadingScreen_CurIdx;

  static void set_loadingScreenIdx(int nIdx) => _gLoadingScreen_CurIdx = nIdx;

  static List<List<double>> weightPercentages = [
    [
      // Week1
      0.4, // warming up
      0, // warming up
      0.5, // warming up
      0, // warming up
      0.6, // warming up
      0, // warming up
      0.65, // main set
      0, // main set
      0.75, // main set
      0, // main set
      0.85, // PR set
      0, // PR set
      0.95, // Joker
      0, // Joker
      1.05, // Joker
      0, // Joker
      1.1, // Joker
      0, // Joker
      0.65, // F.S.L
      0.75, // S.S.L
      0.5, // B.B.B
    ],
    [
      // Week 2
      0.4, // warming up
      0, // warming up
      0.5, // warming up
      0, // warming up
      0.6, // warming up
      0, // warming up
      0.7, // main set
      0, // main set
      0.8, // main set
      0, // main set
      0.9, // PR set
      0, // PR set
      1.0, // Joker
      0, // Joker
      1.05, // Joker
      0, // Joker
      1.15, // Joker
      0, // Joker
      0.7, // F.S.L
      0.8, // S.S.L
      0.5, // B.B.B
    ],
    [
      // Week 3
      0.4, // warming up
      0, // warming up
      0.5, // warming up
      0, // warming up
      0.6, // warming up
      0, // warming up
      0.75, // main set
      0, // main set
      0.85, // main set
      0, // main set
      0.95, // PR set
      0, // PR set
      1.05, // Joker
      0, // Joker
      1.15, // Joker
      0, // Joker
      1.20, // Joker
      0, // Joker
      0.75, // F.S.L
      0.85, // S.S.L
      0.5, // B.B.B
    ],
    [
      // Week 4
      0.4, // Deloading
      0, // Deloading
      0.5, // Deloading
      0, // Deloading
      0.6, // Deloading
    ]
  ];

  static List<List<int>> setCounter = [
    [
      // Week1
      5, // warming up
      0, // warming up
      5, // warming up
      0, // warming up
      3, // warming up
      0, // warming up
      5, // main set
      0, // main set
      5, // main set
      0, // main set
      5, // PR set
      0, // PR set
      5, // Joker
      0, // Joker
      5, // Joker
      0, // Joker
      2, // Joker
      0, // Joker
      5, // F.S.L
      5, // S.S.L
      10, // B.B.B
    ],
    [
      // Week 2
      5, // warming up
      0, // warming up
      5, // warming up
      0, // warming up
      3, // warming up
      0, // warming up
      3, // main set
      0, // main set
      3, // main set
      0, // main set
      3, // PR set
      0, // PR set
      3, // Joker
      0, // Joker
      3, // Joker
      0, // Joker
      1, // Joker
      0, // Joker
      5, // F.S.L
      5, // S.S.L
      10, // B.B.B
    ],
    [
      // Week 3
      5, // warming up
      0, // warming up
      5, // warming up
      0, // warming up
      3, // warming up
      0, // warming up
      5, // main set
      0, // main set
      3, // main set
      0, // main set
      1, // PR set
      0, // PR set
      1, // Joker
      0, // Joker
      1, // Joker
      0, // Joker
      1, // Joker
      0, // Joker
      5, // F.S.L
      5, // S.S.L
      10, // B.B.B
    ],
    [
      // Week 4
      5, // Deloading
      0, // Deloading
      5, // Deloading
      0, // Deloading
      5, // Deloading
    ]
  ];

  static List<List<double>> get_weightPercentage() => weightPercentages;

  static List<List<int>> get_setCounter() => setCounter;

  static Database? database;

  openSQFDB() async {
    // 데이터베이스 경로 설정
    String databasePath = await getDatabasesPath();
    String path = "$databasePath/WorkoutHistory.db";
    print(path);
    // 데이터베이스 열기
    database = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        // 테이블 생성
        await db.execute('''
            CREATE TABLE my_table(
                id INTEGER PRIMARY KEY, 
                date TEXT, 
                routine TEXT,
                weight REAL,
                rm4 INTEGER,
                rm3 INTEGER,
                routineRM INTEGER,
                wh_Week INTEGER,
                wh_Day INTEGER,
                wh_SetInfo_WarmUp1 INTEGER,
                wh_SetInfo_WarmUp2 INTEGER,
                wh_SetInfo_WarmUp3 INTEGER,
                wh_SetInfo_Main1 INTEGER,
                wh_SetInfo_Main2 INTEGER,
                wh_SetInfo_PR INTEGER,
                wh_SetInfo_Joker1 INTEGER,
                wh_SetInfo_Joker2 INTEGER,
                wh_SetInfo_Joker3 INTEGER,
                wh_Additional_Type TEXT,
                wh_Additional_Set1 INTEGER,
                wh_Additional_Set2 INTEGER,
                wh_Additional_Set3 INTEGER,
                wh_Additional_Set4 INTEGER,
                wh_Additional_Set5 INTEGER,
                wh_Additional_Set6 INTEGER,
                wh_Additional_Set7 INTEGER,
                wh_Additional_Set8 INTEGER,
                wh_Additional_Set9 INTEGER,
                wh_Additional_Set10 INTEGER            
                )
            ''');
      },
      onUpgrade: (db, oldVersion, newVersion) {},
    );
  }
}

class Util {
  int mRound(double input, int diff) {
    return (input / diff).floor() * diff;
  }

  void printCallStack() {
    try {
      throw Exception('Printing call stack');
    } catch (e, stack) {
      print('Call Stack:\n$stack');
    }
  }
}
