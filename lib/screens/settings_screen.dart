import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/wendler.dart';
import '../data/app_settings.dart';
import '../data/workout_db.dart';
import '../services/backup_service.dart';
import 'onboarding_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs.dart';
import '../widgets/term_info.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _open(String title, _PageBuilder build) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _SettingsPage(title: title, build: build)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final progress = AppSettings.progress;
    final order = AppSettings.liftOrder;
    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const _InfoLabel([('트레이닝 맥스(TM)', Term.tm), ('1RM', Term.oneRm)]),
          _TmGrid(onChanged: () => setState(() {})),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: SectionLabel('메뉴'),
          ),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.assignment_outlined,
                  title: '프로그램',
                  summary:
                      '${_suppSummary()} · 디로딩 ${AppSettings.useDeload ? '사용' : '안 함'}',
                  onTap: () => _open('프로그램', _programPage),
                ),
                _MenuTile(
                  icon: Icons.calendar_month_outlined,
                  title: '진행 상황',
                  summary:
                      '사이클 ${progress.cycle} · ${WendlerProgram.weekNames[progress.week]} · 다음 ${order[progress.slot].koName}',
                  onTap: () => _open('진행 상황', _progressPage),
                ),
                _MenuTile(
                  icon: Icons.timer_outlined,
                  title: '트레이닝',
                  summary:
                      '휴식 ${_formatSec(AppSettings.restSeconds)} · 바벨 ${formatKg(AppSettings.barWeight)}kg',
                  onTap: () => _open('트레이닝', _trainingPage),
                ),
                _MenuTile(
                  icon: Icons.person_outline,
                  title: '내 정보',
                  summary:
                      '${AppSettings.sex == 'female' ? '여성' : '남성'} · ${formatKg(AppSettings.bodyweight)}kg',
                  onTap: () => _open('내 정보', _profilePage),
                ),
                _MenuTile(
                  icon: Icons.save_outlined,
                  title: '데이터',
                  summary: '백업 · 가져오기 · 초기화',
                  onTap: () => _open('데이터', _dataPage),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ 프로그램
  static List<Widget> _programPage(BuildContext context, _Refresh update) => [
        const _InfoLabel([('보조 세트', Term.supplemental)]),
        _Group(children: [
          for (final l in Lift.values)
            ListTile(
              title: Text(l.koName),
              subtitle: Text(AppSettings.supplementalFor(l).description),
              trailing: _Value(AppSettings.supplementalFor(l).id),
              onTap: () async {
                final v = await showChoiceDialog<Supplemental>(context,
                    title: '${l.koName} 보조 세트',
                    current: AppSettings.supplementalFor(l),
                    options: [
                      for (final s in Supplemental.values)
                        (s, '${s.id}  ·  ${s.description}')
                    ]);
                if (v != null) {
                  update(() => AppSettings.setSupplementalFor(l, v));
                }
              },
            ),
        ]),
        const SizedBox(height: 12),
        _Group(children: [
          SwitchListTile(
            title: const LabelWithInfo('디로딩 주', Term.deload),
            subtitle: Text(AppSettings.useDeload
                ? '4주차는 가볍게 회복'
                : '3주마다 다음 사이클'),
            value: AppSettings.useDeload,
            onChanged: (v) => update(() async {
              await AppSettings.setUseDeload(v);
              // 디로딩을 끄는 시점에 4주차였다면 다음 사이클 1주차로
              final p = AppSettings.progress;
              if (!v && p.week >= 3) {
                await AppSettings.setProgress(
                    Progress(cycle: p.cycle + 1, week: 0, slot: 0));
              }
            }),
          ),
          ListTile(
            title: const Text('운동 순서'),
            subtitle:
                Text(AppSettings.liftOrder.map((l) => l.koName).join(' → ')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => update(() => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const _LiftOrderScreen()))),
          ),
        ]),
        const _InfoLabel([('보조 운동', Term.assistance)]),
        _Group(children: [
          SwitchListTile(
            title: const Text('마무리 체크리스트'),
            subtitle: const Text('운동 마지막에 체크 카드 표시'),
            value: AppSettings.useAssistance,
            onChanged: (v) => update(() => AppSettings.setUseAssistance(v)),
          ),
          if (AppSettings.useAssistance)
            for (var i = 0; i < AppSettings.assistanceCategories.length; i++)
              ListTile(
                title: Text(AppSettings.assistanceCategories[i]),
                subtitle: Text(AppSettings.assistanceNames[i]),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: () async {
                  final v = await _showTextDialog(context,
                      title: '${AppSettings.assistanceCategories[i]} 운동',
                      initial: AppSettings.assistanceNames[i]);
                  if (v != null) {
                    update(() => AppSettings.setAssistanceName(i, v));
                  }
                },
              ),
        ]),
        const _GroupLabel('무게 계산'),
        _Group(children: [
          ListTile(
            title: const LabelWithInfo('TM 비율', Term.tmPercent),
            trailing: _Value('${(AppSettings.tmPercent * 100).round()}%'),
            onTap: () async {
              final v = await showChoiceDialog<double>(context,
                  title: 'TM 비율',
                  current: AppSettings.tmPercent,
                  message: '변경 후 각 종목에서 "1RM 기준 재계산"을 누르면 적용됩니다.',
                  options: const [(0.85, '85% (보수적)'), (0.9, '90% (기본)')]);
              if (v != null) update(() => AppSettings.setTmPercent(v));
            },
          ),
          ListTile(
            title: const Text('반올림 단위'),
            subtitle: const Text('가진 원판에 맞추기'),
            trailing: _Value('${formatKg(AppSettings.roundStep)}kg'),
            onTap: () async {
              final v = await showChoiceDialog<double>(context,
                  title: '반올림 단위',
                  current: AppSettings.roundStep,
                  options: const [
                    (1.0, '1 kg'),
                    (2.5, '2.5 kg'),
                    (5.0, '5 kg')
                  ]);
              if (v != null) update(() => AppSettings.setRoundStep(v));
            },
          ),
        ]),
      ];

  // ------------------------------------------------------------ 진행 상황
  static List<Widget> _progressPage(BuildContext context, _Refresh update) {
    final progress = AppSettings.progress;
    final order = AppSettings.liftOrder;
    return [
      _Group(children: [
        ListTile(
          title: Text(
              '사이클 ${progress.cycle} · ${WendlerProgram.weekNames[progress.week]}'),
          subtitle: Text('다음 운동: ${order[progress.slot].koName}'),
        ),
        ListTile(
          leading: const Icon(Icons.calendar_view_week_outlined),
          title: const Text('주차 변경'),
          subtitle: const Text('선택한 주차의 첫 종목부터 시작합니다'),
          onTap: () async {
            final v = await showChoiceDialog<int>(context,
                title: '주차 선택',
                current: progress.week,
                options: [
                  for (var i = 0; i < AppSettings.weeksPerCycle; i++)
                    (i, WendlerProgram.weekNames[i])
                ]);
            if (v != null) {
              update(() => AppSettings.setProgress(
                  Progress(cycle: progress.cycle, week: v, slot: 0)));
            }
          },
        ),
        ListTile(
          leading: const Icon(Icons.loop),
          title: const Text('사이클 번호 변경'),
          onTap: () async {
            final v = await showNumberDialog(context,
                title: '사이클 번호',
                initial: progress.cycle.toDouble(),
                suffix: '',
                min: 1,
                max: 999);
            if (v != null) {
              update(() => AppSettings.setProgress(Progress(
                  cycle: v.round(), week: progress.week, slot: progress.slot)));
            }
          },
        ),
      ]),
    ];
  }

  // ------------------------------------------------------------ 트레이닝
  static List<Widget> _trainingPage(BuildContext context, _Refresh update) => [
        _Group(children: [
          ListTile(
            title: const Text('휴식 시간'),
            subtitle: const Text('워밍업 세트는 절반'),
            trailing: _Value(_formatSec(AppSettings.restSeconds)),
            onTap: () async {
              final v = await showChoiceDialog<int>(context,
                  title: '휴식 시간',
                  current: AppSettings.restSeconds,
                  options: [
                    for (final s in const [60, 90, 120, 150, 180, 240, 300])
                      (s, _formatSec(s))
                  ]);
              if (v != null) update(() => AppSettings.setRestSeconds(v));
            },
          ),
          ListTile(
            title: const Text('바벨 무게'),
            subtitle: const Text('원판 계산에 사용'),
            trailing: _Value('${formatKg(AppSettings.barWeight)}kg'),
            onTap: () async {
              final v = await showChoiceDialog<double>(context,
                  title: '바벨 무게',
                  current: AppSettings.barWeight,
                  options: const [
                    (10.0, '10 kg'),
                    (15.0, '15 kg'),
                    (20.0, '20 kg')
                  ]);
              if (v != null) update(() => AppSettings.setBarWeight(v));
            },
          ),
        ]),
      ];

  // ------------------------------------------------------------ 내 정보
  static List<Widget> _profilePage(BuildContext context, _Refresh update) => [
        _Group(children: [
          ListTile(
            title: const Text('성별'),
            trailing: _Value(AppSettings.sex == 'female' ? '여성' : '남성'),
            onTap: () async {
              final v = await showChoiceDialog<String>(context,
                  title: '성별',
                  current: AppSettings.sex,
                  options: const [('male', '남성'), ('female', '여성')]);
              if (v != null) update(() => AppSettings.setSex(v));
            },
          ),
          ListTile(
            title: const Text('체중'),
            trailing: _Value('${formatKg(AppSettings.bodyweight)}kg'),
            onTap: () async {
              final v = await showNumberDialog(context,
                  title: '체중',
                  initial: AppSettings.bodyweight,
                  min: 20,
                  max: 300);
              if (v != null) update(() => AppSettings.setBodyweight(v));
            },
          ),
        ]),
      ];

  // ------------------------------------------------------------ 데이터
  static List<Widget> _dataPage(BuildContext context, _Refresh update) {
    final error = Theme.of(context).colorScheme.error;
    return [
      _Group(children: [
        ListTile(
          leading: const Icon(Icons.upload_file_outlined),
          title: const Text('기록 백업 내보내기'),
          subtitle: const Text('설정과 모든 기록을 파일로 저장·공유'),
          onTap: () async {
            try {
              await BackupService.exportBackup();
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text('내보내기에 실패했어요: $e')));
              }
            }
          },
        ),
        ListTile(
          leading: const Icon(Icons.download_outlined),
          title: const Text('백업 가져오기'),
          subtitle: const Text('백업 파일로 설정과 기록을 교체'),
          onTap: () => update(() => _importBackup(context)),
        ),
      ]),
      const _GroupLabel('초기화'),
      _Group(children: [
        ListTile(
          leading: const Icon(Icons.delete_sweep_outlined),
          title: const Text('운동 기록 전체 삭제'),
          onTap: () async {
            final ok = await showConfirmDialog(context,
                title: '기록 전체 삭제',
                message: '모든 운동 기록이 삭제됩니다. 되돌릴 수 없어요.',
                confirmLabel: '삭제',
                destructive: true);
            if (!ok) return;
            await WorkoutDb.clearAll();
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('기록을 삭제했어요')));
            }
          },
        ),
        ListTile(
          leading: Icon(Icons.restart_alt, color: error),
          title: Text('초기 설정 다시 하기', style: TextStyle(color: error)),
          subtitle: const Text('모든 설정과 기록을 지우고 처음부터 시작'),
          onTap: () async {
            final ok = await showConfirmDialog(context,
                title: '전체 초기화',
                message: '모든 설정과 운동 기록이 삭제됩니다.',
                confirmLabel: '초기화',
                destructive: true);
            if (!ok) return;
            await WorkoutDb.clearAll();
            await AppSettings.resetAll();
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const OnboardingScreen()),
              (_) => false,
            );
          },
        ),
      ]),
    ];
  }

  static Future<void> _importBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    String? json;
    try {
      json = await BackupService.pickBackupFile();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('파일을 열 수 없어요: $e')));
      return;
    }
    if (json == null || !context.mounted) return;
    final err = BackupService.validate(json);
    if (err != null) {
      messenger.showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    final ok = await showConfirmDialog(
      context,
      title: '백업 가져오기',
      message: '현재 설정과 모든 운동 기록이 백업 내용으로 바뀝니다. 되돌릴 수 없어요.',
      confirmLabel: '가져오기',
      destructive: true,
    );
    if (!ok) return;
    await BackupService.restore(json);
    messenger.showSnackBar(const SnackBar(content: Text('백업을 가져왔어요')));
  }

  static Future<String?> _showTextDialog(BuildContext context,
      {required String title, required String initial}) {
    final c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLength: 40,
          decoration: const InputDecoration(hintText: '예) 딥스, 푸시업'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text),
              child: const Text('저장')),
        ],
      ),
    );
  }

  /// 모두 같으면 "B.B.B", 다르면 "종목별 보조 세트"
  static String _suppSummary() {
    final ids = {for (final l in Lift.values) AppSettings.supplementalFor(l).id};
    return ids.length == 1 ? ids.first : '종목별 보조 세트';
  }

  static String _formatSec(int s) =>
      s % 60 == 0 ? '${s ~/ 60}분' : '${s ~/ 60}분 ${s % 60}초';
}

typedef _Refresh = void Function(Future<void> Function() action);
typedef _PageBuilder = List<Widget> Function(
    BuildContext context, _Refresh update);

/// 세부 설정 화면. [update]로 값을 바꾸면 화면을 다시 그린다.
class _SettingsPage extends StatefulWidget {
  const _SettingsPage({required this.title, required this.build});

  final String title;
  final _PageBuilder build;

  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsPage> {
  Future<void> _update(Future<void> Function() action) async {
    await action();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: widget.build(context, _update),
        ),
      );
}

/// 종목별 TM(크게) · 1RM(작게) 2×2. 탭하면 수정.
class _TmGrid extends StatelessWidget {
  const _TmGrid({required this.onChanged});

  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    Widget tile(Lift l) => Expanded(
          child: InkWell(
            onTap: () async {
              final changed = await showDialog<bool>(
                context: context,
                builder: (_) => _LiftEditDialog(lift: l),
              );
              if (changed == true) onChanged();
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.koName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text.rich(TextSpan(children: [
                      TextSpan(
                        text: formatKg(AppSettings.tm(l)),
                        style: theme.textTheme.headlineSmall.num
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text: ' kg',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ])),
                  ),
                  Text('1RM ${formatKg(AppSettings.oneRm(l))}',
                      style: theme.textTheme.bodySmall.num
                          ?.copyWith(color: cs.onSurfaceVariant)),
                ],
              ),
            ),
          ),
        );
    final divider = Container(width: 1, color: cs.outlineVariant);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(children: [tile(Lift.squat), divider, tile(Lift.bench)]),
          ),
          Divider(height: 1, color: cs.outlineVariant),
          IntrinsicHeight(
            child: Row(
                children: [tile(Lift.deadlift), divider, tile(Lift.milPress)]),
          ),
        ],
      ),
    );
  }
}

/// "라벨 ⓘ   라벨 ⓘ" 섹션 머리
class _InfoLabel extends StatelessWidget {
  const _InfoLabel(this.items);

  final List<(String, Term)> items;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 0, 2),
        child: Row(
          children: [
            for (final (i, (text, term)) in items.indexed) ...[
              if (i > 0) const Spacer(),
              SectionLabel(text),
              InfoButton(term),
            ],
          ],
        ),
      );
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.summary,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: cs.onSurface),
      ),
      title: Text(title),
      subtitle: Text(summary, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      );
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
        child: SectionLabel(text),
      );
}

class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium.num?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant),
      );
}

class _LiftEditDialog extends StatefulWidget {
  const _LiftEditDialog({required this.lift});

  final Lift lift;

  @override
  State<_LiftEditDialog> createState() => _LiftEditDialogState();
}

class _LiftEditDialogState extends State<_LiftEditDialog> {
  late final _rm =
      TextEditingController(text: formatKg(AppSettings.oneRm(widget.lift)));
  late final _tm =
      TextEditingController(text: formatKg(AppSettings.tm(widget.lift)));
  String? _error;

  @override
  void dispose() {
    _rm.dispose();
    _tm.dispose();
    super.dispose();
  }

  void _recalc() {
    final rm = double.tryParse(_rm.text);
    if (rm == null) return;
    setState(() => _tm.text = formatKg(WendlerProgram.initialTm(
        rm, AppSettings.tmPercent, AppSettings.roundStep)));
  }

  Future<void> _save() async {
    final rm = double.tryParse(_rm.text);
    final tm = double.tryParse(_tm.text);
    if (rm == null ||
        tm == null ||
        rm <= 0 ||
        tm <= 0 ||
        rm > 1000 ||
        tm > 1000) {
      setState(() => _error = '올바른 무게를 입력하세요');
      return;
    }
    await AppSettings.setOneRm(widget.lift, rm);
    await AppSettings.setTm(widget.lift, tm);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = [
      FilteringTextInputFormatter.allow(RegExp(r'^\d{0,4}(\.\d{0,2})?'))
    ];
    const kb = TextInputType.numberWithOptions(decimal: true);
    return AlertDialog(
      title: Text(widget.lift.koName),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _rm,
            keyboardType: kb,
            inputFormatters: fmt,
            decoration:
                const InputDecoration(labelText: '1RM', suffixText: 'kg'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _tm,
            keyboardType: kb,
            inputFormatters: fmt,
            decoration: InputDecoration(
              labelText: '트레이닝 맥스 (TM)',
              suffixText: 'kg',
              errorText: _error,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _recalc,
              child: Text(
                  '1RM 기준 재계산 (${(AppSettings.tmPercent * 100).round()}%)'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('취소')),
        FilledButton(onPressed: _save, child: const Text('저장')),
      ],
    );
  }
}

class _LiftOrderScreen extends StatefulWidget {
  const _LiftOrderScreen();

  @override
  State<_LiftOrderScreen> createState() => _LiftOrderScreenState();
}

class _LiftOrderScreenState extends State<_LiftOrderScreen> {
  late final List<Lift> _order = [...AppSettings.liftOrder];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('운동 순서')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('길게 눌러 끌어서 순서를 바꾸세요. 한 주에 이 순서대로 진행합니다.'),
          ),
          Expanded(
            child: ReorderableListView(
              onReorderItem: (oldIdx, newIdx) {
                setState(() => _order.insert(newIdx, _order.removeAt(oldIdx)));
                AppSettings.setLiftOrder(_order);
              },
              children: [
                for (var i = 0; i < _order.length; i++)
                  ListTile(
                    key: ValueKey(_order[i]),
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(_order[i].koName),
                    trailing: const Icon(Icons.drag_handle),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
