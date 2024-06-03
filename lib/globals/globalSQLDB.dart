import 'package:sqflite/sqflite.dart';

import '../sqlData/dataModel.dart';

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

      bool setinfoPr = maps[index]["wh_SetInfo_PR"] != null ? true : false;
      String additionalType = maps[index]["wh_Additional_Type"] ?? "";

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
        wh_SetInfo_PR: setinfoPr,
        wh_SetInfo_Joker: setinfoJoker,
        wh_Additional_Type: additionalType,
        wh_Additional_Set: additionalSet,
      );
    });
    return list;
  }

  static Future<HistoryData?> getLastItem() async {
    final List<Map<String, dynamic>> maps = await database!.query(
      'historyData',
      orderBy: 'id DESC',
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return HistoryData(
        id: maps.first["id"] as int,
        date: maps.first["date"] as String,
        routine: maps.first["routine"] as String,
        weight: maps.first["weight"] as double,
        rm4: maps.first["rm4"] as int,
        rm3: maps.first["rm3"] as int,
        routineRM: maps.first["routineRM"] as int,
        wh_Week: maps.first["wh_Week"] as int,
        wh_Day: maps.first["wh_Day"] as int,
        wh_SetInfo_WarmUp: [],
        wh_SetInfo_Main: [],
        wh_SetInfo_PR: false,
        wh_SetInfo_Joker: [],
        wh_Additional_Type: "",
        wh_Additional_Set: [],
      );
    } else {
      return null;
    }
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
