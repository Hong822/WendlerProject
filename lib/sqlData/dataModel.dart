class HistoryData {
  int id;
  String date;
  String routine;
  double weight;
  int rm4;
  int rm3;
  int routineRM;
  int wh_Week;
  int wh_Day;
  List<bool> wh_SetInfo_WarmUp = List.filled(3, false);
  List<bool> wh_SetInfo_Main = List.filled(2, false);
  bool wh_SetInfo_PR;
  List<bool> wh_SetInfo_Joker = List.filled(3, false);
  String wh_Additional_Type;
  List<bool> wh_Additional_Set = List.filled(10, false);

  HistoryData({
    required this.id,
    required this.date,
    required this.routine,
    required this.weight,
    required this.rm4,
    required this.rm3,
    required this.routineRM,
    required this.wh_Week,
    required this.wh_Day,
    required this.wh_SetInfo_WarmUp,
    required this.wh_SetInfo_Main,
    required this.wh_SetInfo_PR,
    required this.wh_SetInfo_Joker,
    required this.wh_Additional_Type,
    required this.wh_Additional_Set,
  });

  Map<String, dynamic> toMap() {
    return {
      'ID': id,
      'DATE': date,
      'ROUTINE': routine,
      'WEIGHT': weight,
      'RM4': rm4,
      'RM3': rm3,
      'ROUTINERM': routineRM,
      'WH_WEEK': wh_Week,
      'WH_DAY': wh_Day,
      'WH_SETINFO_WARMUP': wh_SetInfo_WarmUp,
      'WH_SETINFO_MAIN': wh_SetInfo_Main,
      'WH_SETINFO_PR': wh_SetInfo_PR,
      'WH_SETINFO_JOKER': wh_SetInfo_Joker,
      'WH_ADDITIONAL_TYPE': wh_Additional_Type,
      'WH_ADDITIONAL_SET': wh_Additional_Set,
    };
  }
}
//
// class WorkoutHistory {
//   int week;
//   int day;
//   MainSetInfo setInfo;
//   AdditionalSetInfo additionalSet;
//
//   WorkoutHistory({
//     required this.week,
//     required this.day,
//     required this.setInfo,
//     required this.additionalSet,
//   });
//
//   Map<String, dynamic> toMap() {
//     return {
//       'week': week,
//       'day': day,
//       'setInfo': setInfo,
//       'additionalSet': additionalSet,
//     };
//   }
// }
//
// class MainSetInfo {
//   List<bool> setInfo;
//
//   MainSetInfo({
//     required this.setInfo,
//   });
//
//   Map<String, dynamic> toMap() {
//     return {
//       'SETINFO': setInfo,
//     };
//   }
// }
//
// class AdditionalSetInfo {
//   String routineType;
//   List<bool> additionalSetInfo;
//
//   AdditionalSetInfo({
//     required this.routineType,
//     required this.additionalSetInfo,
//   });
//
//   Map<String, dynamic> toMap() {
//     return {
//       'ROUTINETYPE': routineType,
//       'ADDITIONALSETINFO': additionalSetInfo,
//     };
//   }
// }
