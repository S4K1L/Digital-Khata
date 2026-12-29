import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'buttons.dart';
import 'context.dart';
import 'icons.dart';
import 'paper.dart';

class TopBar extends StatelessWidget {
  const TopBar(this.title, {super.key, this.face, this.back = true, this.end});
  final String title;
  final int? face;
  final bool back;
  final Widget? end;
  @override
  Widget build(BuildContext context) {
    final shop = context.shop, t = context.t;
    return Material(
      color: C.main(shop),
      child: SafeArea(
        bottom: false,
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: EdgeInsets.only(left: back ? 4 : 20, right: 14),
              child: Row(
                children: [
                  if (back) RoundIcon('back', label: t('পেছনে', 'Back'), onTap: () => Navigator.maybePop(context)),
                  if (face != null) ...[Face(face!, size: 42), const SizedBox(width: 9)],
                  Expanded(
                    child: Semantics(header: true, child: Text(title, style: ts(21, 700, Colors.white, 1.2))),
                  ),
                  ?end,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A plain, bright screen: title, content that scrolls only if it must, and a bar at the bottom.
class Sheet extends StatelessWidget {
  const Sheet({super.key, required this.top, required this.children, this.foot, this.gap = 11, this.scroll = true});
  final Widget top;
  final List<Widget> children;
  final Widget? foot;
  final double gap;
  final bool scroll;
  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in children.indexed) ...[if (i > 0) SizedBox(height: gap), c],
      ],
    );
    const pad = EdgeInsets.all(14);
    return Scaffold(
      backgroundColor: C.ground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          top,
          Expanded(
            child: scroll ? SingleChildScrollView(padding: pad, child: body) : Padding(padding: pad, child: body),
          ),
          if (foot != null) Foot(child: foot!),
        ],
      ),
    );
  }
}

class Foot extends StatelessWidget {
  const Foot({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: C.foot,
      border: Border(top: BorderSide(color: C.edge)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(padding: const EdgeInsets.fromLTRB(14, 9, 14, 11), child: child),
    ),
  );
}

/// A sum on the left and the way forward on the right.
class SumFoot extends StatelessWidget {
  const SumFoot({super.key, required this.label, required this.sum, required this.button, this.color});
  final String label, sum;
  final Color? color;
  final Widget button;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: ts(16, 500, null, 1.2))),
            FittedBox(fit: BoxFit.scaleDown, child: Text(sum, style: ts(27, 800, color, 1.15))),
          ],
        ),
      ),
      const SizedBox(width: 10),
      ConstrainedBox(constraints: const BoxConstraints(minWidth: 172, maxWidth: 220), child: button),
    ],
  );
}

/// Leather, drawn with a soft light from the left and the spine's fold.
class Leather extends StatelessWidget {
  const Leather({super.key, required this.color, this.radius = BorderRadius.zero, this.child, this.shadow = const []});
  final Color color;
  final BorderRadius radius;
  final Widget? child;
  final List<BoxShadow> shadow;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: radius,
      boxShadow: shadow,
      image: const DecorationImage(image: AssetImage('assets/textures/leather.png'), repeat: ImageRepeat.repeat),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          colors: [Color(0x70000000), Color(0x20000000), Color(0x30FFFFFF), Color(0x00000000), Color(0x10FFFFFF), Color(0x44000000)],
          stops: [0, .07, .09, .13, .55, 1],
        ),
      ),
      child: child,
    ),
  );
}

class Wood extends StatelessWidget {
  const Wood({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF6A3A1E), Color(0xFF4C2512)],
      ),
      image: DecorationImage(image: AssetImage('assets/textures/wood.png'), repeat: ImageRepeat.repeat),
    ),
    child: DefaultTextStyle.merge(style: const TextStyle(color: Colors.white), child: child),
  );
}

/// A row on ruled paper with its number written left of the red margin, so nobody has to count.
/// The page must pad its writing 42 from the left edge.
class Numbered extends StatelessWidget {
  const Numbered(this.number, {super.key, required this.child});
  final int number;
  final Widget child;
  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      Positioned(
        left: -42,
        width: 33,
        top: 0,
        child: OnLine(
          align: Alignment.bottomCenter,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(context.t.digits(number), style: ts(17, 700, C.greyInk)),
          ),
        ),
      ),
    ],
  );
}

/// Rows of equal cells.
class EvenGrid extends StatelessWidget {
  const EvenGrid({super.key, required this.across, required this.children});
  final int across;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < children.length; i += across)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
          child: Row(
            children: [
              for (var k = i; k < i + across; k++) ...[
                if (k > i) const SizedBox(width: 6),
                Expanded(child: k < children.length ? children[k] : const SizedBox()),
              ],
            ],
          ),
        ),
    ],
  );
}
