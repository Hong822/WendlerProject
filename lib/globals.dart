import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:wendler_fitness/sqlData/dataModel.dart';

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
}

class GlobalSQLDB {
  GlobalSQLDB._privateConstructor();

  static final GlobalSQLDB _instance = GlobalSQLDB._privateConstructor();

  // 외부에서 접근할 수 있는 팩토리 메서드
  factory GlobalSQLDB() {
    return _instance;
  }

  static Database? database;

  static openSQFDB() async {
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
            CREATE TABLE historyData(
                id INTEGER PRIMARY KEY AUTOINCREMENT, 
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

  static Future<List<HistoryData>> getDB() async {
    final db = database;
    final List<Map<String, dynamic>> maps = await db!.query('historyData');

    if (maps.isEmpty) return [];

    List<HistoryData> list = List.generate(maps.length, (index) {
      List<bool> setinfoWarmup = List.filled(3, false);
      setinfoWarmup[0] =
          (maps[index]["wh_SetInfo_WarmUp1"] != null) ? true : false;
      setinfoWarmup[1] =
          (maps[index]["wh_SetInfo_WarmUp2"] != null) ? true : false;
      setinfoWarmup[2] =
          (maps[index]["wh_SetInfo_WarmUp3"] != null) ? true : false;

      List<bool> setinfoMain = List.filled(2, false);
      setinfoMain[0] = maps[index]["wh_SetInfo_Main1"] != null ? true : false;
      setinfoMain[1] = maps[index]["wh_SetInfo_Main2"] != null ? true : false;

      List<bool> setinfoJoker = List.filled(3, false);
      setinfoJoker[0] = maps[index]["wh_SetInfo_Joker1"] != null ? true : false;
      setinfoJoker[1] = maps[index]["wh_SetInfo_Joker2"] != null ? true : false;
      setinfoJoker[2] = maps[index]["wh_SetInfo_Joker3"] != null ? true : false;

      List<bool> additionalSet = List.filled(10, false);
      additionalSet[0] =
          maps[index]["wh_Additional_Set1"] != null ? true : false;
      additionalSet[1] =
          maps[index]["wh_Additional_Set2"] != null ? true : false;
      additionalSet[2] =
          maps[index]["wh_Additional_Set3"] != null ? true : false;
      additionalSet[3] =
          maps[index]["wh_Additional_Set4"] != null ? true : false;
      additionalSet[4] =
          maps[index]["wh_Additional_Set5"] != null ? true : false;
      additionalSet[5] =
          maps[index]["wh_Additional_Set6"] != null ? true : false;
      additionalSet[6] =
          maps[index]["wh_Additional_Set7"] != null ? true : false;
      additionalSet[7] =
          maps[index]["wh_Additional_Set8"] != null ? true : false;
      additionalSet[8] =
          maps[index]["wh_Additional_Set9"] != null ? true : false;
      additionalSet[9] =
          maps[index]["wh_Additional_Set10"] != null ? true : false;

      bool setInfo_PR = maps[index]["wh_SetInfo_PR"] != null ? true : false;
      String additional_Type = maps[index]["wh_Additional_Type"] ?? "";

      return HistoryData(
        id: maps[index]["id"] as int,
        date: maps[index]["date"] as String,
        routine: maps[index]["routine"] as String,
        weight: maps[index]["weight"] as double,
        rm4: maps[index]["rm4"] as int,
        rm3: maps[index]["rm3"] as int,
        routineRM: maps[index]["routineRM"] as int,
        wh_Week: maps[index]["wh_Week"] as int,
        wh_Day: maps[index]["wh_Day"] as int,
        wh_SetInfo_WarmUp: setinfoWarmup,
        wh_SetInfo_Main: setinfoMain,
        wh_SetInfo_PR: setInfo_PR,
        wh_SetInfo_Joker: setinfoJoker,
        wh_Additional_Type: additional_Type,
        wh_Additional_Set: additionalSet,
      );
    });
    return list;
  }

  static Future<void> insertHistoryData(HistoryData historyData) async {
    // Get a reference to the database.
    final db = database;

    // Insert the Dog into the correct table. You might also specify the
    // `conflictAlgorithm` to use in case the same dog is inserted twice.
    //
    // In this case, replace any previous data.
    await db?.insert(
      'historyData',
      historyData.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> updateHistoryData(HistoryData historyData) async {
    // Get a reference to the database.
    final db = database;

    // Update the given Dog.
    await db?.update(
      'historyData',
      historyData.toMap(),
      // Ensure that the Dog has a matching id.
      where: 'id = ?',
      // Pass the Dog's id as a whereArg to prevent SQL injection.
      whereArgs: [historyData.id],
    );
  }

  static Future<void> updateSpecificHistoryData(
      int historyDataID, String updateCol, dynamic updateHistoryData) async {
    // Get a reference to the database.
    final db = database;

    await db?.rawUpdate('UPDATE historyData SET $updateCol = ? WHERE id = ?',
        [updateHistoryData, historyDataID]);
  }

  static Future<void> deleteHistoryData(HistoryData historyData) async {
    // Get a reference to the database.
    final db = database;

    // Remove the Dog from the database.
    await db?.delete(
      'historyData',
      // Use a `where` clause to delete a specific dog.
      where: 'id = ?',
      // Pass the Dog's id as a whereArg to prevent SQL injection.
      whereArgs: [historyData.id],
    );
  }

  static Future<void> ClearHistoryData() async {
    // Get a reference to the database.
    final db = database;

    // Remove the Dog from the database.
    await db?.rawDelete("DELETE FROM historyData");
  }

  static Future<void> DeleteHistoryData() async {
    // Get a reference to the database.
    // Remove the Dog from the database.
    String databasePath = await getDatabasesPath();
    String path = "$databasePath/WorkoutHistory.db";
    await databaseFactory.deleteDatabase(path);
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
