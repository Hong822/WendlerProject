import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferenceSingleTon {
  static late SharedPreferences _preferences;

  // 싱글톤 인스턴스를 가져오는 메서드
  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
    // await _preferences.clear();
  }

  // SharedPreferences에 값을 저장하는 메서드
  static void setString(String key, String value) {
    // if (value == '') value = '0';
    // print("setString = $key, $value");
    _preferences.setString(key, value);
  }

  static void setStringList(String key, List<String> value) {
    _preferences.setStringList(key, value);
  }

  // SharedPreferences에서 값을 가져오는 메서드
  static String getString(String key, String defaultValue) {
    print("$key = ${_preferences.getString(key)}");
    return _preferences.getString(key) ?? defaultValue;
  }

  static List<String> getStringList(String key) {
    print("$key = ${_preferences.getStringList(key)}");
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

  static String _gSex = "";
  static double _gWeight = 0;
  static int _gDeadLift_RM = 0;
  static int _gBenchPress_RM = 0;
  static int _gSquat_RM = 0;
  static int _gMilitaryPress_RM = 0;
  static int _gWeekNumber = 0;
  static int _gLastDayNumber = 0;
  static String _gWorkoutProgram = "";
  static List<String> _gRoutineOrder = [];

  static setPreferenceData() {
    _gSex = SharedPreferenceSingleTon.getString('SEX', '');
    _gSquat_RM =
        int.parse(SharedPreferenceSingleTon.getString('SQUAT_RM', '0'));
    _gMilitaryPress_RM =
        int.parse(SharedPreferenceSingleTon.getString('MILITARYPRESS_RM', '0'));
    _gDeadLift_RM =
        int.parse(SharedPreferenceSingleTon.getString('DEADLIFT_RM', '0'));
    _gBenchPress_RM =
        int.parse(SharedPreferenceSingleTon.getString('BENCHPRESS_RM', '0'));
    _gWeight = double.parse(SharedPreferenceSingleTon.getString('WEIGHT', '0'));
    _gWeekNumber =
        int.parse(SharedPreferenceSingleTon.getString('WEEKNUMBER', '0'));
    _gLastDayNumber =
        int.parse(SharedPreferenceSingleTon.getString('LASTDAYNUMBER', '0'));
    _gWorkoutProgram =
        SharedPreferenceSingleTon.getString('WORKOUTPROGRAM', '');
    _gRoutineOrder = SharedPreferenceSingleTon.getStringList('ROUTINEORDER');
  }

  static String get_Preference_Sex() => _gSex;

  static int get_Preference_SquatRM() => _gSquat_RM;

  static int get_Preference_MilitaryPressRM() => _gMilitaryPress_RM;

  static int get_Preference_DeadLiftRM() => _gDeadLift_RM;

  static int get_Preference_BenchPressRM() => _gBenchPress_RM;

  static double get_Preference_WeightRM() => _gWeight;

  static int get_Preference_WeekNumber() => _gWeekNumber;

  static int get_Preference_LastDayNumber() => _gLastDayNumber;

  static String get_Preference_WorkoutProgramRM() => _gWorkoutProgram;

  static List<String> get_Preference_RoutineOrder() => _gRoutineOrder;
}
