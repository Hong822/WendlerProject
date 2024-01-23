class Data {
  int? id;
  String? date;
  int? nRound;
  int? nWeek;
  int? nRM;

  Data({
    required this.id,
    required this.date,
    required this.nRound,
    required this.nWeek,
    required this.nRM,
  });

  Map<String, dynamic> toMap(){
    return {
      'ID': id,
      'DATE': date,
      'ROUND': nRound,
      'WEEK': nWeek,
      'RM': nRM,
    };
  }
}
