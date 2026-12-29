import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'context.dart';
import 'icons.dart';

/// Every button in the app. At least 46 high, with an ink splash and a spoken label.
class Tap extends StatelessWidget {
  const Tap({
    super.key,
    required this.onTap,
    required this.child,
    this.color = Colors.transparent,
    this.ink,
    this.radius = 14,
    this.border,
    this.height = 48,
    this.width,
    this.pad = EdgeInsets.zero,
    this.label,
    this.selected,
    this.align = Alignment.center,
    this.shadow = 0,
  });

  final VoidCallback? onTap;
  final Widget child;
  final Color color;
  final Color? ink, border;
  final double radius, height, shadow;
  final double? width;
  final EdgeInsets pad;
  final String? label;
  final bool? selected;
  final AlignmentGeometry align;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    selected: selected,
    label: label,
    excludeSemantics: label != null,
    onTap: label != null ? onTap : null,
    child: Opacity(
      opacity: onTap == null ? .42 : 1,
      child: Material(
        color: color,
        elevation: shadow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: border == null ? BorderSide.none : BorderSide(color: border!, width: selected == true ? 3 : 1),
        ),
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height, minWidth: width ?? 0, maxWidth: width ?? double.infinity),
            child: Padding(
              padding: pad,
              child: DefaultTextStyle.merge(
                style: ts(18, 600, ink ?? DefaultTextStyle.of(context).style.color),
                child: Align(alignment: align, widthFactor: 1, heightFactor: 1, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Picture and words side by side, shrinking a little rather than wrapping.
class IconText extends StatelessWidget {
  const IconText(this.icon, this.text, {super.key, this.after = false, this.size = 20, this.weight = 700, this.iconSize = 26});
  final String icon, text;
  final bool after;
  final double size, weight, iconSize;
  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color;
    final parts = [
      Ic(icon, size: iconSize, color: color),
      const SizedBox(width: 7),
      Text(text, style: ts(size, weight, color)),
    ];
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(mainAxisSize: MainAxisSize.min, children: after ? parts.reversed.toList() : parts),
    );
  }
}

class MainButton extends StatelessWidget {
  const MainButton({super.key, required this.icon, required this.text, required this.onTap, this.after = false});
  final String icon, text;
  final VoidCallback? onTap;
  final bool after;
  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    color: C.main(context.shop),
    ink: Colors.white,
    radius: 16,
    height: 60,
    pad: const EdgeInsets.symmetric(horizontal: 16),
    child: IconText(icon, text, after: after),
  );
}

class GoldButton extends StatelessWidget {
  const GoldButton({super.key, this.icon, required this.text, required this.onTap});
  final String? icon;
  final String text;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    color: C.gold,
    ink: C.goldInk,
    radius: 30,
    height: 58,
    shadow: 4,
    pad: const EdgeInsets.symmetric(horizontal: 28),
    child: icon == null ? Text(text, style: ts(21, 700)) : IconText(icon!, text, size: 21),
  );
}

/// A wide white row: picture, words, and something at the end.
class RowButton extends StatelessWidget {
  const RowButton({super.key, required this.icon, required this.text, required this.onTap, this.end, this.ink, this.sub});
  final String icon, text;
  final String? sub;
  final VoidCallback? onTap;
  final Widget? end;
  final Color? ink;
  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    color: Colors.white,
    border: C.edge,
    ink: ink ?? C.ink,
    height: 60,
    pad: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      children: [
        Ic(icon, color: ink ?? C.ink),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(text), if (sub != null) Text(sub!, style: ts(16, 500, C.quiet))],
          ),
        ),
        ?end,
      ],
    ),
  );
}

class RoundIcon extends StatelessWidget {
  const RoundIcon(this.icon, {super.key, required this.label, required this.onTap, this.color = Colors.transparent, this.size = 50});
  final String icon, label;
  final VoidCallback? onTap;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) =>
      Tap(onTap: onTap, label: label, color: color, radius: size / 2, height: size, width: size, child: Ic(icon));
}

/// Two or three choices, one of them on.
class Choices<T> extends StatelessWidget {
  const Choices({super.key, required this.of, required this.value, required this.onPick});
  final List<(T, String)> of;
  final T value;
  final ValueChanged<T> onPick;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: C.sand, borderRadius: BorderRadius.circular(14)),
    child: Row(
      children: [
        for (final (v, text) in of)
          Expanded(
            child: Tap(
              onTap: () => onPick(v),
              selected: v == value,
              color: v == value ? Colors.white : Colors.transparent,
              ink: C.ink,
              radius: 11,
              height: 48,
              pad: const EdgeInsets.symmetric(horizontal: 4),
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, style: ts(18, 700))),
            ),
          ),
      ],
    ),
  );
}
