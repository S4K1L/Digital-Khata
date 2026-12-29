import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'buttons.dart';
import 'context.dart';
import 'icons.dart';

/// The app's own number pad, so the phone keyboard rarely opens.
class Pad extends StatelessWidget {
  const Pad({super.key, required this.onKey, this.dot = false, this.height = 56});
  final ValueChanged<String> onKey;
  final bool dot;
  final double height;

  /// What the typed text becomes after a key.
  static String next(String now, String key, {bool dot = false}) {
    if (key == 'x') return now.isEmpty ? '' : now.substring(0, now.length - 1);
    if (key == '.' && (!dot || now.contains('.'))) return now;
    var v = '$now$key';
    if (v.startsWith('.')) v = '0$v';
    v = v.replaceFirst(RegExp(dot ? r'^0+(?=\d)' : r'^0+'), '');
    if (RegExp(r'\.\d{4}').hasMatch(v)) return now;
    return v.length > (dot ? 7 : 6) ? now : v;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      children: [
        for (final row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          [dot ? '.' : '00', '0', 'x'],
        ])
          Padding(
            padding: EdgeInsets.only(top: row.first == '1' ? 0 : 7),
            child: Row(
              children: [
                for (final (i, k) in row.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Tap(
                      onTap: () => onKey(k),
                      label: k == 'x' ? t('মুছুন', 'Delete') : t.digits(k),
                      color: Colors.white,
                      border: C.edge,
                      ink: C.ink,
                      height: height,
                      child: k == 'x' ? const Ic('del', color: C.ink) : Text(t.digits(k), style: ts(28, 700, C.ink, 1.1)),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// The number being typed.
class Typed extends StatelessWidget {
  const Typed(this.value, {super.key, this.sign = '৳', this.lead, this.size = 44, this.raw = false});
  final String value, sign;
  final String? lead;
  final double size;
  final bool raw;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.field, width: 2),
      ),
      child: Row(
        children: [
          if (lead != null) Text('$lead  ', style: ts(18, 700)),
          Text(sign, style: ts(raw ? 24 : size, 800, null, 1.15)),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value.isEmpty
                      ? t.digits(0)
                      : raw
                      ? t.digits(value)
                      : t.group(int.parse(value)),
                  style: ts(size, 800, value.isEmpty ? const Color(0xFF8C7A68) : C.ink, 1.15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Field extends StatelessWidget {
  const Field({super.key, required this.label, required this.controller, this.onChanged, this.onMic, this.keyboard, this.hint, this.formats});
  final String label;
  final String? hint;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onMic;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? formats;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: C.field, width: 2),
    ),
    padding: const EdgeInsets.only(left: 14),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: keyboard,
            inputFormatters: formats,
            textCapitalization: TextCapitalization.words,
            style: ts(20, 600, C.ink),
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              labelStyle: ts(18, 600, C.quiet),
              floatingLabelStyle: ts(18, 600, C.quiet),
              hintStyle: ts(19, 500, const Color(0xFF75614F)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 7),
            ),
          ),
        ),
        if (onMic != null) RoundIcon('mic', label: context.t('বলে লিখুন', 'Say it'), onTap: onMic),
      ],
    ),
  );
}
