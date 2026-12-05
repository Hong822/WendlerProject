import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/wendler.dart';
import '../data/app_settings.dart';
import '../data/workout_db.dart';
import '../services/backup_service.dart';
import 'onboarding_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _update(Future<void> Function() action) async {
    await action();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final progress = AppSettings.progress;
    final order = AppSettings.liftOrder;
    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const _Section('내 정보'),
          ListTile(
            title: const Text('성별'),
            trailing: Text(AppSettings.sex == 'female' ? '여성' : '남성'),
            onTap: () async {
              final v = await showChoiceDialog<String>(context,
                  title: '성별',
                  current: AppSettings.sex,
                  options: const [('male', '남성'), ('female', '여성')]);
              if (v != null) _update(() => AppSettings.setSex(v));
            },
          ),
          ListTile(
            title: const Text('체중'),
            trailing: Text('${formatKg(AppSettings.bodyweight)} kg'),
            onTap: () async {
              final v = await showNumberDialog(context,
                  title: '체중',
                  initial: AppSettings.bodyweight,
                  min: 20,
                  max: 300);
              if (v != null) _update(() => AppSettings.setBodyweight(v));
            },
          ),
          const _Section('1RM / 트레이닝 맥스(TM)'),
          for (final l in Lift.values)
            ListTile(
              title: Text(l.koName),
              subtitle: Text(
                  '1RM ${formatKg(AppSettings.oneRm(l))}kg · TM ${formatKg(AppSettings.tm(l))}kg'),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () async {
                final changed = await showDialog<bool>(
                  context: context,
                  builder: (_) => _LiftEditDialog(lift: l),
                );
                if (changed == true) setState(() {});
              },
            ),
          ListTile(
            title: const Text('TM 비율'),
            subtitle: const Text('1RM 대비 트레이닝 맥스 비율'),
            trailing: Text('${(AppSettings.tmPercent * 100).round()}%'),
            onTap: () async {
              final v = await showChoiceDialog<double>(context,
                  title: 'TM 비율',
                  current: AppSettings.tmPercent,
                  message: '변경 후 각 종목에서 "1RM 기준 재계산"을 누르면 적용됩니다.',
                  options: const [(0.85, '85% (보수적)'), (0.9, '90% (기본)')]);
              if (v != null) _update(() => AppSettings.setTmPercent(v));
            },
          ),
          ListTile(
            title: const Text('무게 반올림 단위'),
            trailing: Text('${formatKg(AppSettings.roundStep)} kg'),
            onTap: () async {
              final v = await showChoiceDialog<double>(context,
                  title: '반올림 단위',
                  current: AppSettings.roundStep,
                  options: const [
                    (1.0, '1 kg'),
                    (2.5, '2.5 kg'),
                    (5.0, '5 kg')
                  ]);
              if (v != null) _update(() => AppSettings.setRoundStep(v));
            },
          ),
          const _Section('프로그램'),
          ListTile(
            title: const Text('보조 운동'),
            subtitle: Text(AppSettings.supplemental.description),
            trailing: Text(AppSettings.supplemental.id),
            onTap: () async {
              final v = await showChoiceDialog<Supplemental>(context,
                  title: '보조 운동',
                  current: AppSettings.supplemental,
                  options: [
                    for (final s in Supplemental.values)
                      (s, '${s.id}  ·  ${s.description}')
                  ]);
              if (v != null) _update(() => AppSettings.setSupplemental(v));
            },
          ),
          ListTile(
            title: const Text('운동 순서'),
            subtitle: Text(order.map((l) => l.koName).join(' → ')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const _LiftOrderScreen()));
              setState(() {});
            },
          ),
          SwitchListTile(
            title: const Text('디로딩 주 사용'),
            subtitle: Text(AppSettings.useDeload
                ? '4주차는 디로딩 (40/50/60% × 5)'
                : '디로딩 없이 3주마다 사이클 종료'),
            value: AppSettings.useDeload,
            onChanged: (v) => _update(() async {
              await AppSettings.setUseDeload(v);
              // 디로딩을 끄는 시점에 4주차였다면 다음 사이클 1주차로
              final p = AppSettings.progress;
              if (!v && p.week >= 3) {
                await AppSettings.setProgress(
                    Progress(cycle: p.cycle + 1, week: 0, slot: 0));
              }
            }),
          ),
          const _Section('진행 상황'),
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
                _update(() => AppSettings.setProgress(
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
                _update(() => AppSettings.setProgress(Progress(
                    cycle: v.round(),
                    week: progress.week,
                    slot: progress.slot)));
              }
            },
          ),
          const _Section('트레이닝'),
          ListTile(
            title: const Text('휴식 시간'),
            subtitle: const Text('워밍업 세트는 절반'),
            trailing: Text(_formatSec(AppSettings.restSeconds)),
            onTap: () async {
              final v = await showChoiceDialog<int>(context,
                  title: '휴식 시간',
                  current: AppSettings.restSeconds,
                  options: [
                    for (final s in const [60, 90, 120, 150, 180, 240, 300])
                      (s, _formatSec(s))
                  ]);
              if (v != null) _update(() => AppSettings.setRestSeconds(v));
            },
          ),
          ListTile(
            title: const Text('바벨 무게'),
            subtitle: const Text('원판 계산에 사용'),
            trailing: Text('${formatKg(AppSettings.barWeight)} kg'),
            onTap: () async {
              final v = await showChoiceDialog<double>(context,
                  title: '바벨 무게',
                  current: AppSettings.barWeight,
                  options: const [
                    (10.0, '10 kg'),
                    (15.0, '15 kg'),
                    (20.0, '20 kg')
                  ]);
              if (v != null) _update(() => AppSettings.setBarWeight(v));
            },
          ),
          const _Section('데이터'),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('기록 백업 내보내기'),
            subtitle: const Text('설정과 모든 기록을 JSON 파일로 저장·공유'),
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
            onTap: () => _importBackup(context),
          ),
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
            leading: Icon(Icons.restart_alt,
                color: Theme.of(context).colorScheme.error),
            title: Text('초기 설정 다시 하기',
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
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
        ],
      ),
    );
  }

  Future<void> _importBackup(BuildContext context) async {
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
    if (!mounted) return;
    setState(() {});
    messenger.showSnackBar(const SnackBar(content: Text('백업을 가져왔어요')));
  }

  static String _formatSec(int s) =>
      s % 60 == 0 ? '${s ~/ 60}분' : '${s ~/ 60}분 ${s % 60}초';
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 28, 16, 6),
        child: SectionLabel(title),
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
