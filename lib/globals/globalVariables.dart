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

  static List<List<List<double>>> warmingUpRoutine = [
    [
      // Week1
      [0.4, 5], // warming up1
      [0.5, 5], // warming up2
      [0.6, 3], // warming up3
    ],
    [
      // Week 2
      [0.4, 5], // warming up1
      [0.5, 5], // warming up2
      [0.6, 3], // warming up3
    ],
    [
      // Week 3
      [0.4, 5], // warming up1
      [0.5, 5], // warming up2
      [0.6, 3], // warming up3
    ],
  ];

  static List<List<List<double>>> mainRoutine = [
    [
      // Week1
      [0.65, 5], // main set1
      [0.75, 5], // main set2
    ],
    [
      // Week 2
      [0.7, 3], // main set1
      [0.8, 3], // main set2
    ],
    [
      // Week 3
      [0.75, 5], // main set1
      [0.85, 3], // main set2
    ],
  ];

  static List<List<List<double>>> prRoutine = [
    [
      [0.85, 5], // Week1
      [0.9, 3], // Week2
      [0.95, 1], // Week3
    ]
  ];

  static List<List<List<double>>> jokerRoutine = [
    [
      // Week1
      [0.95, 5], // Joker1
      [1.05, 5], // Joker2
      [1.1, 2], // Joker3
    ],
    [
      // Week 2
      [1.0, 3], // Joker1
      [1.05, 3], // Joker2
      [1.15, 1], // Joker3
    ],
    [
      // Week 3
      [1.05, 1], // Joker1
      [1.15, 1], // Joker2
      [1.20, 1], // Joker3
    ],
  ];
  static List<List<List<double>>> deloadingRoutine = [
    // Week 4
    [
      [0.4, 5], // Deloading1
      [0.5, 5], // Deloading2
      [0.6, 5], // Deloading3
    ]
  ];

  static List<List<List<double>>> extraFSLRoutine = [
    [
      [0.65, 5], // Week1
      [0.7, 5], // Week2
      [0.75, 5], // Week3
    ]
  ];

  static List<List<List<double>>> extraSSLRoutine = [
    [
      [0.75, 5], // Week1
      [0.8, 5], // Week2
      [0.85, 5], // Week3
    ]
  ];

  static List<List<List<double>>> extraBBBRoutine = [
    [
      [0.5, 5], // Week1
      [0.5, 5], // Week2
      [0.5, 5], // Week3
    ]
  ];

  static List<List<List<double>>> extraDDDRoutine = [
    [
      [0.5, 5], // Week1
      [0.5, 5], // Week2
      [0.5, 5], // Week3
    ]
  ];

  static List<List<double>> get_warmingUpRoutine(int nWeek) =>
      warmingUpRoutine[nWeek];

  static List<List<double>> get_mainRoutine(int nWeek) => mainRoutine[nWeek];

  static List<List<double>> get_prRoutine(int nWeek) => prRoutine[nWeek];

  static List<List<double>> get_jokerRoutine(int nWeek) => jokerRoutine[nWeek];

  static List<List<double>> get_deloadingRoutine(int nWeek) => deloadingRoutine[nWeek];

  static List<List<double>> get_extraFSLRoutine(int nWeek) =>
      extraFSLRoutine[nWeek];

  static List<List<double>> get_extraSSLRoutine(int nWeek) =>
      extraSSLRoutine[nWeek];

  static List<List<double>> get_extraBBBRoutine(int nWeek) =>
      extraBBBRoutine[nWeek];

  static List<List<double>> get_extraDDDRoutine(int nWeek) =>
      extraDDDRoutine[nWeek];
}
