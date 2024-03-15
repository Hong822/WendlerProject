import 'package:shared_preferences/shared_preferences.dart';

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
