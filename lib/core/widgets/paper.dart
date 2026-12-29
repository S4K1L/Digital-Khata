import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Distance between the rules on the paper, and where the first one is.
const ruleGap = 36.0, ruleStart = 32.0;

/// One ruled line's worth of page: the writing sits on the line, never across it.
class OnLine extends StatelessWidget {
  const OnLine({super.key, required this.child, this.align = Alignment.bottomLeft});
  final Widget child;
  final Alignment align;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: ruleGap,
    child: Align(alignment: align, child: child),
  );
}

/// Ruled paper with a red margin and the shadow of the spine.
class PaperPainter extends CustomPainter {
  const PaperPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, Paint()..color = C.paper);
    final rule = Paint()
      ..color = C.rule.withValues(alpha: .53)
      ..strokeWidth = 1;
    for (var y = ruleStart; y < size.height; y += ruleGap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
    canvas.drawLine(
      const Offset(33.5, 0),
      Offset(33.5, size.height),
      Paint()
        ..color = const Color(0xFFD98A86)
        ..strokeWidth = 1.5,
    );
    canvas.drawRect(
      all,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width * .11, 0),
          const [Color(0x44000000), Color(0x11000000), Color(0x00000000)],
          const [0, .45, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(PaperPainter old) => false;
}
