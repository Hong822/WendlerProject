class HistoryData {
  int? id;
  String date;
  String routine;
  double weight;
  int rm4;
  int rm3;
  int routineRM;
  int wh_Week;
  int wh_Day;
  List<bool>? wh_SetInfo_WarmUp = List.filled(3, false);
  List<bool>? wh_SetInfo_Main = List.filled(2, false);
  bool? wh_SetInfo_PR;
  List<bool>? wh_SetInfo_Joker = List.filled(3, false);
  String? wh_Additional_Type;
  List<bool>? wh_Additional_Set = List.filled(10, false);

  HistoryData({
    this.id,
    required this.date,
    required this.routine,
    required this.weight,
    required this.rm4,
    required this.rm3,
    required this.routineRM,
    required this.wh_Week,
    required this.wh_Day,
     this.wh_SetInfo_WarmUp,
     this.wh_SetInfo_Main,
     this.wh_SetInfo_PR,
     this.wh_SetInfo_Joker,
     this.wh_Additional_Type,
     this.wh_Additional_Set,
  });

  Map<String, dynamic> toMap() {
    return {
      // 'id': id,
      'date': date,
      'routine': routine,
      'weight': weight,
      'rm4': rm4,
      'rm3': rm3,
      'routineRM': routineRM,
      'wh_Week': wh_Week,
      'wh_Day': wh_Day,
      'wh_SetInfo_WarmUp1': wh_SetInfo_WarmUp?[0],
      'wh_SetInfo_WarmUp2': wh_SetInfo_WarmUp?[1],
      'wh_SetInfo_WarmUp3': wh_SetInfo_WarmUp?[2],
      'wh_SetInfo_Main1': wh_SetInfo_Main?[0],
      'wh_SetInfo_Main2': wh_SetInfo_Main?[1],
      'wh_SetInfo_PR': wh_SetInfo_PR,
      'wh_SetInfo_Joker1': wh_SetInfo_Joker?[0],
      'wh_SetInfo_Joker2': wh_SetInfo_Joker?[1],
      'wh_SetInfo_Joker3': wh_SetInfo_Joker?[2],
      'wh_Additional_Type': wh_Additional_Type,
      'wh_Additional_Set1': wh_Additional_Set?[0],
      'wh_Additional_Set2': wh_Additional_Set?[1],
      'wh_Additional_Set3': wh_Additional_Set?[2],
      'wh_Additional_Set4': wh_Additional_Set?[3],
      'wh_Additional_Set5': wh_Additional_Set?[4],
      'wh_Additional_Set6': wh_Additional_Set?[5],
      'wh_Additional_Set7': wh_Additional_Set?[6],
      'wh_Additional_Set8': wh_Additional_Set?[7],
      'wh_Additional_Set9': wh_Additional_Set?[8],
      'wh_Additional_Set10': wh_Additional_Set?[9],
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
