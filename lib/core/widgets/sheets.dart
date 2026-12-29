import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'buttons.dart';
import 'context.dart';
import 'inputs.dart';

Future<T?> push<T>(BuildContext context, Widget screen) => Navigator.push<T>(
  context,
  PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 160),
    reverseTransitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (_, _, _) => screen,
    transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
  ),
);

/// A panel from the bottom, for one small question.
Future<T?> ask<T>(BuildContext context, List<Widget> Function(BuildContext, StateSetter) build) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  backgroundColor: C.ground,
  barrierColor: const Color(0x991A0B04),
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
  builder: (context) => StatefulBuilder(
    builder: (context, set) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
        child: DefaultTextStyle.merge(
          style: ts(18, 500, C.ink),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, c) in build(context, set).indexed) ...[if (i > 0) const SizedBox(height: 11), c],
            ],
          ),
        ),
      ),
    ),
  ),
);

/// Yes or no, in large buttons. No is the safe answer.
Future<bool> sure(BuildContext context, String question, {String? more, required String yes, required String no}) async =>
    await ask<bool>(
      context,
      (context, _) => [
        Text(question, style: ts(23, 700)),
        if (more != null) Text(more),
        MainButton(icon: 'tick', text: yes, onTap: () => Navigator.pop(context, true)),
        RowButton(icon: 'back', text: no, onTap: () => Navigator.pop(context, false)),
      ],
    ) ??
    false;

/// Opens the number pad for one number. Null if closed without pressing Done.
Future<String?> askNumber(BuildContext context, {required String title, String start = '', String? unit}) {
  var v = start, untouched = true;
  final t = context.readT;
  return ask<String>(
    context,
    (context, set) => [
      Text(title, style: ts(22, 700)),
      unit == null ? Typed(v) : Typed(v, sign: unit, raw: true),
      Pad(
        dot: unit != null,
        onKey: (k) => set(() {
          v = Pad.next(untouched && k != 'x' ? '' : v, k, dot: unit != null);
          untouched = false;
        }),
      ),
      MainButton(icon: 'tick', text: t('ঠিক আছে', 'Done'), onTap: () => Navigator.pop(context, v)),
    ],
  );
}
