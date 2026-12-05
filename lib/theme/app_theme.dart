import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 시안 A · Iron Dark (design/app-redesign/spec.md)
/// 다크가 기본 디자인이며, 라이트는 decision.md의 파생 규칙을 따른다.
class AppTheme {
  AppTheme._();

  static const lime = Color(0xFFD4FF3A);

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: lime,
    onPrimary: Color(0xFF0E0F12),
    primaryContainer: Color(0xFF3A4710),
    onPrimaryContainer: lime,
    secondary: Color(0xFFB9C0CC),
    onSecondary: Color(0xFF0E0F12),
    secondaryContainer: Color(0xFF20232A),
    onSecondaryContainer: Color(0xFFF2F3F5),
    tertiary: Color(0xFF7DD3FC),
    onTertiary: Color(0xFF0E0F12),
    error: Color(0xFFFF5A5F),
    onError: Color(0xFF0E0F12),
    errorContainer: Color(0xFF4A1C1E),
    onErrorContainer: Color(0xFFFFB3B5),
    surface: Color(0xFF0E0F12),
    onSurface: Color(0xFFF2F3F5),
    onSurfaceVariant: Color(0xFF8B9099),
    surfaceContainerLowest: Color(0xFF0B0C0E),
    surfaceContainerLow: Color(0xFF131519),
    surfaceContainer: Color(0xFF17191E),
    surfaceContainerHigh: Color(0xFF20232A),
    surfaceContainerHighest: Color(0xFF2A2D35),
    outline: Color(0xFF5A606B),
    outlineVariant: Color(0xFF2C3038),
    inverseSurface: Color(0xFFF2F3F5),
    onInverseSurface: Color(0xFF0E0F12),
    inversePrimary: Color(0xFF4F6F00),
  );

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF4F6F00),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: lime,
    onPrimaryContainer: Color(0xFF151A00),
    secondary: Color(0xFF4B5160),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE6E8E1),
    onSecondaryContainer: Color(0xFF151A23),
    tertiary: Color(0xFF0369A1),
    onTertiary: Color(0xFFFFFFFF),
    error: Color(0xFFD92D33),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD8),
    onErrorContainer: Color(0xFF410003),
    surface: Color(0xFFF5F6F3),
    onSurface: Color(0xFF14161A),
    onSurfaceVariant: Color(0xFF5D636E),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFBFBF9),
    surfaceContainer: Color(0xFFFFFFFF),
    surfaceContainerHigh: Color(0xFFECEEE8),
    surfaceContainerHighest: Color(0xFFE3E5DE),
    outline: Color(0xFF8A909A),
    outlineVariant: Color(0xFFDDE0D8),
    inverseSurface: Color(0xFF14161A),
    onInverseSurface: Color(0xFFF2F3F5),
    inversePrimary: lime,
  );

  static ThemeData get dark => _build(darkScheme);
  static ThemeData get light => _build(lightScheme);

  static ThemeData _build(ColorScheme cs) {
    final isDark = cs.brightness == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      brightness: cs.brightness,
    );
    final text = base.textTheme.apply(
      bodyColor: cs.onSurface,
      displayColor: cs.onSurface,
    );
    final shape16 =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return base.copyWith(
      scaffoldBackgroundColor: cs.surface,
      textTheme: text.copyWith(
        headlineSmall:
            text.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        headlineMedium:
            text.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        labelSmall: text.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
          color: cs.onSurfaceVariant,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: cs.surface,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: cs.surface,
              ),
      ),
      cardTheme: CardThemeData(
        color: cs.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: isDark ? BorderSide.none : BorderSide(color: cs.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: shape16,
          textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: shape16,
          side: BorderSide(color: cs.outlineVariant, width: 1.5),
          foregroundColor: cs.onSurface,
          textStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.primary,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cs.surfaceContainerHigh,
        selectedColor: isDark ? cs.primary : cs.primaryContainer,
        disabledColor: cs.surfaceContainerHigh,
        labelStyle: text.labelLarge?.copyWith(color: cs.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(
          color: isDark ? cs.onPrimary : cs.onPrimaryContainer,
          fontWeight: FontWeight.w800,
        ),
        showCheckmark: false,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainer,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.outlineVariant, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.outlineVariant, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.error, width: 2),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: cs.onSurfaceVariant,
        subtitleTextStyle: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
      ),
      dividerTheme: DividerThemeData(color: cs.outlineVariant, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: cs.primary,
        linearTrackColor: cs.outlineVariant,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cs.surfaceContainer,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cs.surfaceContainer,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme:
          const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      extensions: [isDark ? PlateColors.dark : PlateColors.light],
    );
  }
}

/// 원판 무게별 색 (실제 원판 색 관례)
@immutable
class PlateColors extends ThemeExtension<PlateColors> {
  const PlateColors._(this.isDark);

  final bool isDark;

  static const dark = PlateColors._(true);
  static const light = PlateColors._(false);

  Color colorOf(double plate) {
    if (plate >= 25) return const Color(0xFFE5484D);
    if (plate >= 20) return const Color(0xFF3B82F6);
    if (plate >= 15) return const Color(0xFFF5C518);
    if (plate >= 10) {
      return isDark ? const Color(0xFFF2F3F5) : const Color(0xFF9CA3AF);
    }
    if (plate >= 5) return const Color(0xFF22C55E);
    return isDark ? const Color(0xFF8B9099) : const Color(0xFF6B7280);
  }

  Color onColorOf(double plate) {
    if (plate >= 20) return Colors.white;
    if (plate >= 10 && plate < 15 && !isDark) return Colors.white;
    if (plate < 5) return Colors.white;
    return const Color(0xFF0E0F12);
  }

  @override
  PlateColors copyWith() => this;

  @override
  PlateColors lerp(ThemeExtension<PlateColors>? other, double t) =>
      t < 0.5 ? this : (other as PlateColors? ?? this);
}

/// 숫자용 스타일 (고정폭 숫자)
extension NumStyle on TextStyle? {
  TextStyle? get num =>
      this?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// 섹션 라벨 (작은 대문자 라벨)
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      );
}

/// 세그먼트형 진행 막대
class SegmentBar extends StatelessWidget {
  const SegmentBar({
    super.key,
    required this.count,
    required this.done,
    this.currentFraction = 0.4,
    this.height = 6,
  });

  final int count;
  final int done; // 완료된 세그먼트 수 (그 다음 세그먼트가 '현재')
  final double currentFraction;
  final double height;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Container(
              height: height,
              margin: EdgeInsets.only(right: i == count - 1 ? 0 : 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(height / 2),
                color: cs.outlineVariant,
              ),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: i < done ? 1 : (i == done ? currentFraction : 0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(height / 2),
                    color: cs.primary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
