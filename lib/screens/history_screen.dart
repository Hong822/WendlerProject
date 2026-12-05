import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../core/wendler.dart';
import '../data/app_settings.dart';
import '../data/workout_db.dart';
import '../services/backup_service.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs.dart';
import '../widgets/term_info.dart';

final _dateFmt = DateFormat('yyyy.MM.dd (E)', 'ko');
final _shortDateFmt = DateFormat('MM.dd (E)', 'ko');

String _kg(double v) => formatKg(WendlerProgram.roundWeight(v, 0.5));

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<SessionRecord>? _sessions;
  Lift? _filter;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final list = await WorkoutDb.listFinishedSessions();
    if (mounted) setState(() => _sessions = list);
  }

  @override
  Widget build(BuildContext context) {
    final all = _sessions;
    return Scaffold(
      appBar: AppBar(title: const Text('기록')),
      body: all == null
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(context, all),
    );
  }

  Widget _buildBody(BuildContext context, List<SessionRecord> all) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (all.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_note_outlined, size: 48, color: cs.outline),
            const SizedBox(height: 12),
            Text('아직 완료한 운동이 없어요', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('운동을 마치면 여기에 기록이 쌓여요',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant)),
          ],
        ),
      );
    }
    final list =
        _filter == null ? all : all.where((s) => s.lift == _filter).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('전체'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              for (final l in Lift.values) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(l.koName),
                  selected: _filter == l,
                  onSelected: (_) => setState(() => _filter = l),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_filter == null)
          _BestGrid(sessions: all)
        else ...[
          _E1rmChartCard(sessions: list),
          const SizedBox(height: 12),
          _RepTableCard(records: repRecords(list)),
        ],
        const SizedBox(height: 20),
        SectionLabel(_filter == null ? '전체 세션' : '${_filter!.koName} 세션'),
        const SizedBox(height: 8),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text('이 종목의 기록이 없어요',
                  style: TextStyle(color: cs.onSurfaceVariant)),
            ),
          ),
        for (var i = 0; i < list.length; i++) ...[
          _SessionCard(
            session: list[i],
            showLift: _filter == null,
            highlight: i == 0,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => SessionDetailScreen(session: list[i])),
              );
              _reload();
            },
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.session,
    required this.showLift,
    required this.highlight,
    required this.onTap,
  });

  final SessionRecord session;
  final bool showLift;
  final bool highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = session;
    final e = s.estimated1Rm;
    final pr = s.prSet;
    final meta = <String>[
      if (showLift) s.lift.koName,
      'C${s.cycle} · ${WendlerProgram.weekNames[s.week].split(' ·').first}',
      if (pr != null && pr.done) 'PR ${formatKg(pr.weight)}×${pr.actualReps}',
      '${s.doneCount}/${s.sets.length}세트',
    ];
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_shortDateFmt.format(s.startedAt),
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(meta.join(' · '),
                        style: theme.textTheme.bodySmall.num
                            ?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
              if (e != null)
                Text(
                  'e1RM ${_kg(e)}',
                  style: theme.textTheme.titleSmall.num?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: highlight ? cs.primary : null,
                  ),
                )
              else if (s.isDeload)
                Text('디로딩',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: cs.onSurfaceVariant)),
              Icon(Icons.chevron_right, color: cs.outline),
            ],
          ),
        ),
      ),
    );
  }
}

/// 종목별 최고 추정 1RM (2×2)
class _BestGrid extends StatelessWidget {
  const _BestGrid({required this.sessions});

  final List<SessionRecord> sessions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    Widget tile(Lift l) {
      double best = 0;
      for (final s in sessions.where((s) => s.lift == l)) {
        best = math.max(best, s.estimated1Rm ?? 0);
      }
      return Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.koName,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text.rich(TextSpan(children: [
                  TextSpan(
                    text: best == 0 ? '-' : _kg(best),
                    style: theme.textTheme.headlineSmall.num
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (best > 0)
                    TextSpan(
                        text: ' kg',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant)),
                ])),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(children: [
          SectionLabel('종목별 최고 추정 1RM'),
          InfoButton(Term.e1rm, size: 16),
        ]),
        const SizedBox(height: 4),
        Row(children: [
          tile(Lift.squat),
          const SizedBox(width: 8),
          tile(Lift.bench)
        ]),
        const SizedBox(height: 8),
        Row(children: [
          tile(Lift.deadlift),
          const SizedBox(width: 8),
          tile(Lift.milPress)
        ]),
      ],
    );
  }
}

/// 무게별 최고 반복 표 (종목 선택 시)
class _RepTableCard extends StatelessWidget {
  const _RepTableCard({required this.records});

  final List<RepRecord> records;

  static const _maxRows = 8;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (records.isEmpty) return const SizedBox.shrink();
    final top = records
        .reduce((a, b) => b.e1rm > a.e1rm ? b : a); // 최고 e1RM 행 강조
    final rows = records.take(_maxRows).toList();
    final head = theme.textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant);
    final body = theme.textTheme.bodyMedium.num;
    final date = DateFormat('MM.dd');
    TableRow row(List<Widget> cells, {Decoration? deco}) =>
        TableRow(decoration: deco, children: [
          for (var i = 0; i < cells.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Align(
                alignment:
                    i == 0 ? Alignment.centerLeft : Alignment.centerRight,
                child: cells[i],
              ),
            ),
        ]);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel('무게별 최고 반복'),
            const SizedBox(height: 4),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.3),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
              },
              children: [
                row([
                  Text('무게', style: head),
                  Text('최고', style: head),
                  Text('e1RM', style: head),
                  Text('날짜', style: head),
                ]),
                for (final r in rows)
                  row(
                    [
                      Text('${formatKg(r.weight)}kg', style: body),
                      Text('${r.reps}회',
                          style: r == top
                              ? body?.copyWith(
                                  color: cs.primary, fontWeight: FontWeight.w800)
                              : body),
                      Text(_kg(r.e1rm), style: body),
                      Text(date.format(r.date),
                          style: body?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                    deco: BoxDecoration(
                      border: Border(top: BorderSide(color: cs.outlineVariant)),
                    ),
                  ),
              ],
            ),
            if (records.length > _maxRows)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('무거운 무게 $_maxRows개만 표시',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: cs.onSurfaceVariant)),
              ),
          ],
        ),
      ),
    );
  }
}

class _E1rmChartCard extends StatelessWidget {
  const _E1rmChartCard({required this.sessions});

  final List<SessionRecord> sessions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final values = sessions.reversed
        .map((s) => s.estimated1Rm)
        .whereType<double>()
        .toList();
    final latest = values.isEmpty ? null : values.last;
    final delta = values.length < 2 ? null : values.last - values.first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [
              SectionLabel('추정 1RM'),
              InfoButton(Term.e1rm, size: 16),
            ]),
            Text.rich(TextSpan(children: [
              TextSpan(
                text: latest == null ? '-' : _kg(latest),
                style: theme.textTheme.headlineLarge.num
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (latest != null)
                TextSpan(
                    text: ' kg',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: cs.onSurfaceVariant)),
              if (delta != null && delta != 0)
                TextSpan(
                  text: '  ${delta > 0 ? '▲' : '▼'} ${_kg(delta.abs())}',
                  style: theme.textTheme.titleSmall.num?.copyWith(
                    color: delta > 0 ? cs.primary : cs.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ])),
            const SizedBox(height: 12),
            if (values.length < 2)
              SizedBox(
                height: 80,
                child: Center(
                  child: Text('PR 세트 기록이 2개 이상 쌓이면 그래프가 보여요',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant)),
                ),
              )
            else
              SizedBox(
                height: 140,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _AreaChartPainter(
                    values: values,
                    color: cs.primary,
                    gridColor: cs.outlineVariant,
                    labelStyle: theme.textTheme.bodySmall!
                        .copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  _AreaChartPainter({
    required this.values,
    required this.color,
    required this.gridColor,
    required this.labelStyle,
  });

  final List<double> values;
  final Color color;
  final Color gridColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 36.0, topPad = 8.0, bottomPad = 4.0;
    var minV = values.reduce(math.min), maxV = values.reduce(math.max);
    if (maxV - minV < 5) {
      minV -= 2.5;
      maxV += 2.5;
    }
    final w = size.width - leftPad;
    final h = size.height - topPad - bottomPad;
    double y(double v) => topPad + h - (v - minV) / (maxV - minV) * h;
    double x(int i) => leftPad + i * w / (values.length - 1);

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final v in [minV, (minV + maxV) / 2, maxV]) {
      canvas.drawLine(Offset(leftPad, y(v)), Offset(size.width, y(v)), grid);
      final tp = TextPainter(
        text: TextSpan(text: v.toStringAsFixed(0), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y(v) - tp.height / 2));
    }

    final line = Path();
    for (var i = 0; i < values.length; i++) {
      final o = Offset(x(i), y(values[i]));
      i == 0 ? line.moveTo(o.dx, o.dy) : line.lineTo(o.dx, o.dy);
    }
    final area = Path.from(line)
      ..lineTo(x(values.length - 1), topPad + h)
      ..lineTo(x(0), topPad + h)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.32), color.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(0, topPad, size.width, h)),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(x(values.length - 1), y(values.last)), 4.5,
        Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _AreaChartPainter old) =>
      old.values != values || old.color != color;
}

class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({super.key, required this.session});

  final SessionRecord session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = session;
    final e = s.estimated1Rm;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.lift.koName),
        actions: [
          IconButton(
            tooltip: '기록 공유',
            icon: const Icon(Icons.ios_share),
            onPressed: () => BackupService.shareSession(s),
          ),
          IconButton(
            tooltip: '기록 삭제',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showConfirmDialog(
                context,
                title: '기록 삭제',
                message: '이 운동 기록을 삭제할까요?',
                confirmLabel: '삭제',
                destructive: true,
              );
              if (!ok) return;
              await WorkoutDb.deleteSession(s.id!);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionLabel(_dateFmt.format(s.startedAt)),
                  const SizedBox(height: 2),
                  Text('사이클 ${s.cycle} · ${WendlerProgram.weekNames[s.week]}',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _Stat(label: 'TM', value: '${formatKg(s.tm)}kg'),
                      _Stat(label: '볼륨', value: '${formatKg(s.totalVolume)}kg'),
                      _Stat(
                        label: 'e1RM',
                        value: e == null ? '-' : '${_kg(e)}kg',
                        highlight: e != null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SectionLabel('세트 · 보조 ${s.supplemental.id}'),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                for (final set in s.sets)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        Icon(
                          set.done
                              ? Icons.check_circle
                              : Icons.remove_circle_outline,
                          size: 20,
                          color: set.done ? cs.primary : cs.outlineVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(set.label,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color:
                                      set.done ? null : cs.onSurfaceVariant)),
                        ),
                        Text(
                          set.done
                              ? '${formatKg(set.weight)}kg × ${set.actualReps ?? set.targetReps}'
                              : '건너뜀',
                          style: theme.textTheme.bodyMedium.num?.copyWith(
                            color: set.done ? null : cs.onSurfaceVariant,
                            fontWeight:
                                set.amrap && set.done ? FontWeight.w800 : null,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (s.assistanceDone.isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionLabel('보조 운동'),
            const SizedBox(height: 6),
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final i in s.assistanceDone.toList()..sort())
                      if (i < AppSettings.assistanceCategories.length)
                        Chip(
                          avatar: Icon(Icons.check, size: 16, color: cs.primary),
                          label: Text(AppSettings.assistanceCategories[i]),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
      {required this.label, required this.value, this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: cs.onSurfaceVariant)),
          Text(value,
              style: theme.textTheme.titleMedium.num?.copyWith(
                fontWeight: FontWeight.w800,
                color: highlight ? cs.primary : null,
              )),
        ],
      ),
    );
  }
}
