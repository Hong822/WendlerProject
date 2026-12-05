import 'package:flutter/material.dart';

import '../core/wendler.dart';
import '../theme/app_theme.dart';

/// 바벨 한쪽에 꽂을 원판 구성 (무게에 따라 높이·색이 다른 막대)
class PlateView extends StatelessWidget {
  const PlateView({
    super.key,
    required this.weight,
    required this.bar,
    this.showCaption = true,
  });

  final double weight;
  final double bar;
  final bool showCaption;

  static double _height(double p) => switch (p) {
        >= 20 => 56,
        >= 15 => 48,
        >= 10 => 40,
        >= 5 => 32,
        _ => 26,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final colors = theme.extension<PlateColors>() ?? PlateColors.dark;
    final r = WendlerProgram.platesPerSide(weight, bar: bar);
    final caption =
        theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    if (r.plates.isEmpty) {
      return Text('빈 바 (${formatKg(bar)}kg)', style: caption);
    }
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 바 끝
              Container(
                width: 18,
                height: 8,
                decoration: BoxDecoration(
                  color: cs.outline,
                  borderRadius:
                      const BorderRadius.horizontal(left: Radius.circular(2)),
                ),
              ),
              for (final p in r.plates)
                Container(
                  width: p >= 10 ? 26 : 22,
                  height: _height(p),
                  margin: const EdgeInsets.only(left: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.colorOf(p),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: RotatedBox(
                    quarterTurns: p < 5 ? 3 : 0,
                    child: Text(
                      formatKg(p),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onColorOf(p),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              Container(
                width: 10,
                height: 8,
                margin: const EdgeInsets.only(left: 2),
                decoration: BoxDecoration(
                  color: cs.outline,
                  borderRadius:
                      const BorderRadius.horizontal(right: Radius.circular(2)),
                ),
              ),
            ],
          ),
        ),
        if (showCaption || r.remainder > 0) ...[
          const SizedBox(height: 6),
          Text(
            '한쪽 기준 · 바 ${formatKg(bar)}kg'
            '${r.remainder > 0 ? ' · ${formatKg(r.remainder * 2)}kg 부족' : ''}',
            style: caption,
          ),
        ],
      ],
    );
  }
}
