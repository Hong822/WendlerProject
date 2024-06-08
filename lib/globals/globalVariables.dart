class GlobalVariables {
  GlobalVariables._privateConstructor();

  static final GlobalVariables _instance =
      GlobalVariables._privateConstructor();

  // 외부에서 접근할 수 있는 팩토리 메서드
  factory GlobalVariables() {
    return _instance;
  }

  static int _curDay = 0, _curWkTurn = 0;

  static int getCurDay() => _curDay;

  static int getCurWkTurn() => _curWkTurn;

  static void setCurDay(int curDay) => _curDay = curDay;

  static void setCurWkTurn(int curWkTurn) => _curWkTurn = curWkTurn;

  static bool _gFirstWorkout = true;

  static bool isFirstWorkout() => _gFirstWorkout;

  static void setFirstWorkout(bool isFirstWorkout) =>
      _gFirstWorkout = isFirstWorkout;

  static int _gIdxForResume = 0;

  static int getIdxOfResume() => _gIdxForResume;

  static void setIdxForResume(int idx) => _gIdxForResume = idx;

  static const int _gLoadingScreenSizeUnitDivider = 10;
  static const int _gLoadingScreenRatioUpper = 9;
  static const int _gLoadingScreenRatioLower =
      _gLoadingScreenSizeUnitDivider - _gLoadingScreenRatioUpper;

  static int getLoadingScreenSizeUnitDivider() =>
      _gLoadingScreenSizeUnitDivider;

  static int getLoadingScreenRatioUpper() => _gLoadingScreenRatioUpper;

  static int getLoadingScreenRatioLower() => _gLoadingScreenRatioLower;
  static const int _gLoadingScreenCnt = 6;
  static const double _animationStep = 1 / _gLoadingScreenCnt;

  static const double _gLoadingScreen_Screen0 = 0.0;
  static const double _gLoadingScreen_Screen1 = _animationStep;
  static const double _gLoadingScreen_Screen2 = _animationStep * 2;
  static const double _gLoadingScreen_Screen3 = _animationStep * 3;
  static const double _gLoadingScreen_Screen4 = _animationStep * 4;
  static const double _gLoadingScreen_Screen5 = _animationStep * 5;
  static const double _gLoadingScreen_Screen6 = 1.0;

  static int _gLoadingScreen_CurIdx = 0;

  static int get_loadingScreen_Cnt() => _gLoadingScreenCnt;

  static double get_loadingScreen_Screen0() => _gLoadingScreen_Screen0;

  static double get_loadingScreen_Screen1() => _gLoadingScreen_Screen1;

  static double get_loadingScreen_Screen2() => _gLoadingScreen_Screen2;

  static double get_loadingScreen_Screen3() => _gLoadingScreen_Screen3;

  static double get_loadingScreen_Screen4() => _gLoadingScreen_Screen4;

  static double get_loadingScreen_Screen5() => _gLoadingScreen_Screen5;

  static double get_loadingScreen_Screen6() => _gLoadingScreen_Screen6;

  static int get_loadingScreen_CurIdx() => _gLoadingScreen_CurIdx;

  static void set_loadingScreenIdx(int nIdx) => _gLoadingScreen_CurIdx = nIdx;

  static List<List<List<dynamic>>> warmingUpRoutine = [
    [
      // Week1
      ["워밍업 1세트", 0.4, 5], // warming up1
      ["워밍업 2세트", 0.5, 5], // warming up2
      ["워밍업 3세트", 0.6, 3], // warming up3
    ],
    [
      // Week 2
      ["워밍업 1세트", 0.4, 5], // warming up1
      ["워밍업 2세트", 0.5, 5], // warming up2
      ["워밍업 3세트", 0.6, 3], // warming up3
    ],
    [
      // Week 3
      ["워밍업 1세트", 0.4, 5], // warming up1
      ["워밍업 2세트", 0.5, 5], // warming up2
      ["워밍업 3세트", 0.6, 3], // warming up3
    ],
  ];

  static List<List<List<dynamic>>> mainRoutine = [
    [
      // Week1
      ["메인 1세트", 0.65, 5], // main set1
      ["메인 2세트", 0.75, 5], // main set2
    ],
    [
      // Week 2
      ["메인 1세트", 0.7, 3], // main set1
      ["메인 2세트", 0.8, 3], // main set2
    ],
    [
      // Week 3
      ["메인 1세트", 0.75, 5], // main set1
      ["메인 2세트", 0.85, 3], // main set2
    ],
  ];

  static List<List<dynamic>> prRoutine = [
    ["PR 세트", 0.85, 5], // Week1
    ["PR 세트", 0.9, 3], // Week2
    ["PR 세트", 0.95, 1], // Week3
  ];

  static List<List<List<dynamic>>> jokerRoutine = [
    [
      // Week1
      ["조커 1세트", 0.95, 5], // Joker1
      ["조커 2세트", 1.05, 5], // Joker2
      ["조커 3세트", 1.1, 2], // Joker3
    ],
    [
      // Week 2
      ["조커 1세트", 1.0, 3], // Joker1
      ["조커 2세트", 1.05, 3], // Joker2
      ["조커 3세트", 1.15, 1], // Joker3
    ],
    [
      // Week 3
      ["조커 1세트", 1.05, 1], // Joker1
      ["조커 2세트", 1.15, 1], // Joker2
      ["조커 3세트", 1.20, 1], // Joker3
    ],
  ];
  static List<List<List<dynamic>>> deloadingRoutine = [
    // Week 4
    [
      ["디로딩 1세트", 0.4, 5], // Deloading1
      ["디로딩 2세트", 0.5, 5], // Deloading2
      ["디로딩 3세트", 0.6, 5], // Deloading3
    ]
  ];

  static List<List<List<dynamic>>> extraFSLRoutine = [
    [
      // Week1
      ["F.S.L 1세트", 0.65, 5],
      ["F.S.L 2세트", 0.65, 5],
      ["F.S.L 3세트", 0.65, 5],
      ["F.S.L 4세트", 0.65, 5],
      ["F.S.L 5세트", 0.65, 5],
    ],
    [
      // Week2
      ["F.S.L 1세트", 0.7, 5],
      ["F.S.L 2세트", 0.7, 5],
      ["F.S.L 3세트", 0.7, 5],
      ["F.S.L 4세트", 0.7, 5],
      ["F.S.L 5세트", 0.7, 5],
    ],
    [
      // Week3
      ["F.S.L 1세트", 0.75, 5],
      ["F.S.L 2세트", 0.75, 5],
      ["F.S.L 3세트", 0.75, 5],
      ["F.S.L 4세트", 0.75, 5],
      ["F.S.L 5세트", 0.75, 5],
    ],
  ];

  static List<List<List<dynamic>>> extraSSLRoutine = [
    [
      // Week1
      ["S.S.L 1세트", 0.75, 5],
      ["S.S.L 2세트", 0.75, 5],
      ["S.S.L 3세트", 0.75, 5],
      ["S.S.L 4세트", 0.75, 5],
      ["S.S.L 5세트", 0.75, 5],
    ],
    [
      // Week2
      ["S.S.L 1세트", 0.8, 5],
      ["S.S.L 2세트", 0.8, 5],
      ["S.S.L 3세트", 0.8, 5],
      ["S.S.L 4세트", 0.8, 5],
      ["S.S.L 5세트", 0.8, 5],
    ],
    [
      // Week3
      ["S.S.L 1세트", 0.85, 5],
      ["S.S.L 2세트", 0.85, 5],
      ["S.S.L 3세트", 0.85, 5],
      ["S.S.L 4세트", 0.85, 5],
      ["S.S.L 5세트", 0.85, 5],
    ],
  ];

  static List<List<List<dynamic>>> extraBBBRoutine = [
    [
      // Week1
      ["B.B.B 1세트", 0.5, 5],
      ["B.B.B 2세트", 0.5, 5],
      ["B.B.B 3세트", 0.5, 5],
      ["B.B.B 4세트", 0.5, 5],
      ["B.B.B 5세트", 0.5, 5],
    ],
    [
      // Week2
      ["B.B.B 1세트", 0.5, 5],
      ["B.B.B 2세트", 0.5, 5],
      ["B.B.B 3세트", 0.5, 5],
      ["B.B.B 4세트", 0.5, 5],
      ["B.B.B 5세트", 0.5, 5],
    ],
    [
      // Week3
      ["B.B.B 1세트", 0.5, 5],
      ["B.B.B 2세트", 0.5, 5],
      ["B.B.B 3세트", 0.5, 5],
      ["B.B.B 4세트", 0.5, 5],
      ["B.B.B 5세트", 0.5, 5],
    ],
  ];

  static List<List<List<dynamic>>> extraDDDRoutine = [
    [
      // Week1
      ["D.D.D 1세트", 0.5, 5],
      ["D.D.D 2세트", 0.5, 5],
      ["D.D.D 3세트", 0.5, 5],
      ["D.D.D 4세트", 0.5, 5],
      ["D.D.D 5세트", 0.5, 5],
    ],
    [
      // Week2
      ["D.D.D 1세트", 0.5, 5],
      ["D.D.D 2세트", 0.5, 5],
      ["D.D.D 3세트", 0.5, 5],
      ["D.D.D 4세트", 0.5, 5],
      ["D.D.D 5세트", 0.5, 5],
    ],
    [
      // Week3
      ["D.D.D 1세트", 0.5, 5],
      ["D.D.D 2세트", 0.5, 5],
      ["D.D.D 3세트", 0.5, 5],
      ["D.D.D 4세트", 0.5, 5],
      ["D.D.D 5세트", 0.5, 5],
    ],
  ];

  static List<List<dynamic>> get_warmingUpRoutine(int nWeek) =>
      warmingUpRoutine[nWeek];

  static List<List<dynamic>> get_mainRoutine(int nWeek) => mainRoutine[nWeek];

  static List<dynamic> get_prRoutine(int nWeek) => prRoutine[nWeek];

  static List<List<dynamic>> get_jokerRoutine(int nWeek) => jokerRoutine[nWeek];

  static List<List<dynamic>> get_deloadingRoutine(int nWeek) =>
      deloadingRoutine[nWeek];

  static List<dynamic> get_extraFSLRoutine(int nWeek) => extraFSLRoutine[nWeek];

  static List<dynamic> get_extraSSLRoutine(int nWeek) => extraSSLRoutine[nWeek];

  static List<dynamic> get_extraBBBRoutine(int nWeek) => extraBBBRoutine[nWeek];

  static List<dynamic> get_extraDDDRoutine(int nWeek) => extraDDDRoutine[nWeek];
}
