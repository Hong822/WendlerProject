import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/wendler.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = '확인',
  String cancelLabel = '취소',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  foregroundColor: Theme.of(ctx).colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// 선택지 목록 다이얼로그. 선택한 값 또는 null(취소) 반환.
Future<T?> showChoiceDialog<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  T? current,
  String? message,
}) {
  return showDialog<T>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(title),
      children: [
        if (message != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(message, style: Theme.of(ctx).textTheme.bodyMedium),
          ),
        for (final (value, label) in options)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, value),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              children: [
                Expanded(child: Text(label)),
                if (value == current)
                  Icon(Icons.check, color: Theme.of(ctx).colorScheme.primary),
              ],
            ),
          ),
      ],
    ),
  );
}

/// 숫자(무게 등) 입력 다이얼로그
Future<double?> showNumberDialog(
  BuildContext context, {
  required String title,
  required double initial,
  String suffix = 'kg',
  double min = 0,
  double max = 1000,
}) {
  return showDialog<double>(
    context: context,
    builder: (ctx) => _NumberDialog(
      title: title,
      initial: initial,
      suffix: suffix,
      min: min,
      max: max,
    ),
  );
}

class _NumberDialog extends StatefulWidget {
  const _NumberDialog({
    required this.title,
    required this.initial,
    required this.suffix,
    required this.min,
    required this.max,
  });

  final String title;
  final double initial;
  final String suffix;
  final double min;
  final double max;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final TextEditingController _c = TextEditingController(
      text: widget.initial > 0 ? formatKg(widget.initial) : '');
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final v = double.tryParse(_c.text.trim());
    if (v == null || v < widget.min || v > widget.max) {
      setState(() => _error =
          '${formatKg(widget.min)} ~ ${formatKg(widget.max)} 사이의 숫자를 입력하세요');
      return;
    }
    Navigator.pop(context, v);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _c,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d{0,4}(\.\d{0,2})?')),
        ],
        decoration: InputDecoration(
          suffixText: widget.suffix,
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        FilledButton(onPressed: _submit, child: const Text('저장')),
      ],
    );
  }
}
