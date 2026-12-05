import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 처음 보는 사람이 헷갈리는 5/3/1 용어
enum Term {
  tm(
    'TM · 트레이닝 맥스',
    'Training Max',
    [
      '5/3/1의 모든 세트 무게를 계산하는 기준이에요. 1RM보다 일부러 낮게(보통 90%) 잡아서 무리하지 않고 오래 꾸준히 늘릴 수 있게 해요.',
      '사이클을 마칠 때 PR 세트를 모두 최소 반복 이상 해내면 상체 +2.5kg, 하체 +5kg 올라가요.',
    ],
    '예) 1RM 140kg → TM 125kg\n3주차 PR 세트 95% = 120kg × 1+',
  ),
  oneRm(
    '1RM · 1회 최대 중량',
    'One-Rep Max',
    [
      '한 번만 들 수 있는 가장 무거운 무게예요. 정확히 몰라도 괜찮아요. 최근 3~5회 들었던 무게를 넣어도 돼요.',
      '앱은 1RM이 아니라 TM으로 무게를 정해요. 1RM은 처음 TM을 계산할 때만 써요.',
    ],
    '예) 100kg × 5회를 들 수 있다면 1RM은 약 117kg',
  ),
  tmPercent(
    'TM 비율',
    '1RM 대비 TM',
    [
      '1RM의 몇 %를 TM으로 쓸지 정해요. 기본은 90%예요.',
      '처음 해보거나 1RM이 정확하지 않다면 85%로 더 가볍게 시작해도 좋아요. 바꾼 뒤 각 종목에서 "1RM 기준 재계산"을 눌러야 적용돼요.',
    ],
    null,
  ),
  supplemental(
    '보조 세트',
    'Supplemental',
    [
      '메인 세트를 마친 뒤 같은 종목을 가벼운 무게로 더 하는 운동이에요. 근육량과 기본기를 채워 줘요.',
    ],
    'F.S.L · 첫 메인 세트 무게로 5회 × 5세트\n'
        'S.S.L · 두 번째 메인 세트 무게로 5회 × 5세트\n'
        'B.B.B · TM 50%로 10회 × 5세트 (볼륨 위주)\n'
        'D.D.D · TM 50%로 5회 × 5세트',
  ),
  deload(
    '디로딩',
    'Deload',
    [
      '3주 동안 무게를 올린 뒤 4주차에는 가볍게(TM 40/50/60% × 5회) 해서 몸을 회복시키는 주예요.',
      '끄면 디로딩 없이 3주마다 다음 사이클로 넘어가요. 피로가 쌓이면 다시 켜 주세요.',
    ],
    null,
  ),
  amrap(
    'PR 세트 (5+, 3+, 1+)',
    'AMRAP · 할 수 있는 만큼',
    [
      '각 주의 마지막 메인 세트는 "+"가 붙어 있어요. 적힌 횟수는 최소 목표이고, 자세가 무너지지 않는 선에서 할 수 있는 만큼 더 해요.',
      '최소 횟수를 못 채우면 다음 사이클에 그 종목 TM이 오르지 않아요.',
    ],
    '예) 95kg × 5+ → 8회 성공이면 8로 기록',
  ),
  assistance(
    '보조 운동',
    'Assistance',
    [
      '메인·보조 세트를 마친 뒤 하는 맨몸·가벼운 운동이에요. Wendler는 밀기, 당기기, 한 다리 또는 코어를 각각 50~100회 하라고 권해요.',
      '세트와 무게는 자유예요. 다 했으면 체크만 해 두세요. 운동 이름은 설정 › 프로그램에서 바꿀 수 있어요.',
    ],
    '밀기 · 딥스, 푸시업\n'
        '당기기 · 턱걸이, 로우\n'
        '한 다리 · 코어 · 런지, 행잉 레그레이즈',
  ),
  e1rm(
    'e1RM · 추정 1RM',
    'Estimated 1RM',
    [
      'PR 세트의 무게와 반복 수로 계산한 예상 1RM이에요. 실제로 최대 무게를 들지 않아도 힘이 늘었는지 볼 수 있어요.',
    ],
    '계산식: 무게 × (1 + 반복 ÷ 30)\n예) 100kg × 5회 → 약 117kg',
  );

  const Term(this.title, this.subtitle, this.paragraphs, this.example);

  final String title;
  final String subtitle;
  final List<String> paragraphs;
  final String? example;
}

Future<void> showTermInfo(BuildContext context, Term term) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(Icons.info_outline, color: cs.primary),
      title: Text(term.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(term.subtitle,
                style: theme.textTheme.labelMedium?.copyWith(color: cs.primary)),
            const SizedBox(height: 12),
            for (final p in term.paragraphs) ...[
              Text(p, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
              const SizedBox(height: 10),
            ],
            if (term.example != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  term.example!,
                  style: theme.textTheme.bodySmall.num
                      ?.copyWith(color: cs.onSurfaceVariant, height: 1.6),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('알겠어요'),
        ),
      ],
    ),
  );
}

/// 용어 옆에 붙이는 작은 ⓘ 버튼
class InfoButton extends StatelessWidget {
  const InfoButton(this.term, {super.key, this.size = 18});

  final Term term;
  final double size;

  @override
  Widget build(BuildContext context) => IconButton(
        icon: Icon(Icons.info_outline, size: size),
        color: Theme.of(context).colorScheme.primary,
        tooltip: '${term.title} 설명',
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        onPressed: () => showTermInfo(context, term),
      );
}

/// "텍스트 ⓘ" 한 줄
class LabelWithInfo extends StatelessWidget {
  const LabelWithInfo(this.text, this.term, {super.key, this.style});

  final String text;
  final Term term;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(text, style: style)),
          InfoButton(term),
        ],
      );
}
