import 'package:flutter/material.dart';

import '../core/input_validation.dart';
import '../core/wendler.dart';
import '../data/app_settings.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

/// 초기 설정 6단계: 성별 → 체중 → 1RM → 운동 순서 → 보조 프로그램 → 완료
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _stepCount = 6;

  final _page = PageController();
  int _step = 0;
  bool _finishing = false;

  // 입력 상태
  String? _sex;
  final _weight = TextEditingController();
  String? _weightError;
  final Map<Lift, TextEditingController> _rm = {
    for (final l in Lift.values) l: TextEditingController(),
  };
  final Map<Lift, String?> _rmError = {};
  final List<Lift> _order = [];
  Supplemental? _supplemental;

  // 1RM 입력 순서 (화면 표시 순)
  static const _rmLifts = [
    Lift.squat,
    Lift.bench,
    Lift.deadlift,
    Lift.milPress
  ];

  @override
  void initState() {
    super.initState();
    if (AppSettings.sex.isNotEmpty) _sex = AppSettings.sex;
    if (AppSettings.bodyweight > 0) {
      _weight.text = formatKg(AppSettings.bodyweight);
    }
    for (final l in Lift.values) {
      if (AppSettings.oneRm(l) > 0) {
        _rm[l]!.text = formatKg(AppSettings.oneRm(l));
      }
    }
  }

  @override
  void dispose() {
    _page.dispose();
    _weight.dispose();
    for (final c in _rm.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _goTo(int step) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
    _page.animateToPage(step,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic);
  }

  bool get _canNext => switch (_step) {
        0 => _sex != null,
        4 => _supplemental != null,
        _ => true,
      };

  Future<void> _next() async {
    switch (_step) {
      case 0:
        await AppSettings.setSex(_sex!);
      case 1:
        final err = validateKg(_weight.text, min: 20, max: 300);
        setState(() => _weightError = err);
        if (err != null) return;
        await AppSettings.setBodyweight(double.parse(_weight.text));
      case 2:
        _rmError.clear();
        for (final l in Lift.values) {
          final e = validateKg(_rm[l]!.text, min: 5, max: 500);
          if (e != null) _rmError[l] = e;
        }
        setState(() {});
        if (_rmError.isNotEmpty) return;
        for (final l in Lift.values) {
          await AppSettings.setOneRm(l, double.parse(_rm[l]!.text));
        }
      case 3:
        // 선택하지 않은 종목은 기본 순서대로 뒤에 추가
        final order = [
          ..._order,
          ...Lift.values.where((l) => !_order.contains(l))
        ];
        await AppSettings.setLiftOrder(order);
        setState(() => _order
          ..clear()
          ..addAll(order));
      case 4:
        await AppSettings.setSupplemental(_supplemental!);
      case 5:
        await _finish();
        return;
    }
    _goTo(_step + 1);
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    await AppSettings.completeSetup();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_step - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: _step == 0
              ? null
              : IconButton(
                  tooltip: '이전',
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => _goTo(_step - 1),
                ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Center(
                child: Text('${_step + 1} / $_stepCount',
                    style: theme.textTheme.labelLarge.num
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(14),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: SegmentBar(count: _stepCount, done: _step + 1),
            ),
          ),
        ),
        body: PageView(
          controller: _page,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _sexStep(),
            _weightStep(),
            _rmStep(),
            _orderStep(),
            _programStep(),
            _doneStep(),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _canNext ? _next : null,
            child: Text(_step == _stepCount - 1 ? '트레이닝 시작' : '다음'),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ steps
  Widget _stepFrame({
    required String title,
    String? subtitle,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Text(title,
            style: theme.textTheme.headlineMedium?.copyWith(height: 1.25)),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(subtitle,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
        const SizedBox(height: 28),
        ...children,
      ],
    );
  }

  Widget _sexStep() => _stepFrame(
        title: '성별을\n선택해 주세요',
        children: [
          _ChoiceCard(
            title: '남성',
            icon: Icons.male,
            selected: _sex == 'male',
            onTap: () => setState(() => _sex = 'male'),
          ),
          const SizedBox(height: 12),
          _ChoiceCard(
            title: '여성',
            icon: Icons.female,
            selected: _sex == 'female',
            onTap: () => setState(() => _sex = 'female'),
          ),
        ],
      );

  Widget _weightStep() => _stepFrame(
        title: '체중을\n알려주세요',
        subtitle: '기록에 함께 저장돼요. 나중에 설정에서 바꿀 수 있어요.',
        children: [
          TextField(
            controller: _weight,
            autofocus: false,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [kgInputFormatter],
            style: Theme.of(context).textTheme.headlineSmall.num,
            onChanged: (_) {
              if (_weightError != null) setState(() => _weightError = null);
            },
            onSubmitted: (_) => _next(),
            decoration: InputDecoration(
              hintText: '70',
              suffixText: 'kg',
              errorText: _weightError,
            ),
          ),
        ],
      );

  Widget _rmStep() => _stepFrame(
        title: '종목별\n최대 중량을 알려주세요',
        subtitle: '1회 들 수 있는 최대 무게(1RM)예요. 모르면 대략적인 값도 괜찮아요.',
        children: [
          for (final l in _rmLifts) ...[
            TextField(
              controller: _rm[l],
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [kgInputFormatter],
              textInputAction: l == _rmLifts.last
                  ? TextInputAction.done
                  : TextInputAction.next,
              style: Theme.of(context).textTheme.titleMedium.num,
              onChanged: (_) {
                if (_rmError.remove(l) != null) setState(() {});
              },
              decoration: InputDecoration(
                labelText: l.koName,
                suffixText: 'kg',
                errorText: _rmError[l],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      );

  Widget _orderStep() {
    final cs = Theme.of(context).colorScheme;
    return _stepFrame(
      title: '운동 순서를\n정해 주세요',
      subtitle: '탭한 순서대로 한 주에 진행해요. 고르지 않은 종목은 뒤에 붙어요.',
      children: [
        for (final l in const [
          Lift.squat,
          Lift.bench,
          Lift.deadlift,
          Lift.milPress
        ]) ...[
          _ChoiceCard(
            title: l.koName,
            selected: _order.contains(l),
            leading: CircleAvatar(
              radius: 16,
              backgroundColor:
                  _order.contains(l) ? cs.primary : cs.surfaceContainerHigh,
              foregroundColor:
                  _order.contains(l) ? cs.onPrimary : cs.onSurfaceVariant,
              child: Text(_order.contains(l) ? '${_order.indexOf(l) + 1}' : '',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            onTap: () => setState(
                () => _order.contains(l) ? _order.remove(l) : _order.add(l)),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  static const _programDesc = {
    Supplemental.fsl: '첫 번째 메인 세트 무게로 5×5',
    Supplemental.ssl: '두 번째 메인 세트 무게로 5×5',
    Supplemental.bbb: 'TM의 50%로 5×10 · 볼륨 위주',
    Supplemental.ddd: 'TM의 50%로 5×5',
  };

  Widget _programStep() => _stepFrame(
        title: '보조 세트를\n골라 주세요',
        subtitle: '메인 세트 뒤에 하는 볼륨 운동이에요.',
        children: [
          for (final s in Supplemental.values) ...[
            _ChoiceCard(
              title: s.id,
              subtitle: '${s.description} · ${_programDesc[s]}',
              selected: _supplemental == s,
              onTap: () => setState(() => _supplemental = s),
            ),
            const SizedBox(height: 10),
          ],
        ],
      );

  Widget _doneStep() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return _stepFrame(
      title: '준비 완료!',
      subtitle:
          '트레이닝 맥스(TM)는 1RM의 ${(AppSettings.tmPercent * 100).round()}%를 원판 단위로 내림해서 시작해요.',
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('종목 · 1RM → TM'),
                const SizedBox(height: 8),
                for (final l in _order.isEmpty ? Lift.values : _order)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Expanded(child: Text(l.koName)),
                        Text(
                          '${formatKg(AppSettings.oneRm(l))} → ',
                          style: theme.textTheme.bodyMedium.num
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                        Text(
                            '${formatKg(WendlerProgram.initialTm(AppSettings.oneRm(l), AppSettings.tmPercent, AppSettings.roundStep))} kg',
                            style: theme.textTheme.titleSmall.num
                                ?.copyWith(color: cs.primary)),
                      ],
                    ),
                  ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Expanded(child: SectionLabel('보조 세트')),
                    Text(_supplemental?.id ?? '-',
                        style: theme.textTheme.titleSmall),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Material(
      color: cs.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? cs.primary : cs.outlineVariant,
          width: selected ? 2 : 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 14)],
              if (icon != null) ...[
                Icon(icon,
                    size: 28,
                    color: selected ? cs.primary : cs.onSurfaceVariant),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? cs.primary : cs.outlineVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
