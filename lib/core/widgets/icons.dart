import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/art.dart';
import '../theme/app_theme.dart';

class Ic extends StatelessWidget {
  const Ic(this.name, {super.key, this.size = 26, this.color});
  final String name;
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? C.ink;
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="2.2" '
      'stroke-linecap="round" stroke-linejoin="round">${iconArt[name]}</g></svg>',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
  }
}

/// A product's picture, or its first letter.
class Pic extends StatelessWidget {
  const Pic(this.pic, this.name, {super.key, this.size = 44});
  final String pic, name;
  final double size;
  static const _inks = [0xFF1D6350, 0xFF7A3B8F, 0xFFA3502A, 0xFF27568F, 0xFF8A2F4D, 0xFF5D5A1E];
  @override
  Widget build(BuildContext context) {
    final art = goodsArt[pic];
    if (art != null) {
      return SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">$art</svg>',
        width: size,
        height: size,
        excludeFromSemantics: true,
      );
    }
    final n = name.trim();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * .08),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color(_inks[n.codeUnits.fold(0, (a, c) => a + c) % 6]),
            borderRadius: BorderRadius.circular(size * .2),
          ),
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Text(
                n.isEmpty ? '?' : n.characters.first.toUpperCase(),
                style: ts(24, 800, Colors.white, 1.1),
                textScaler: TextScaler.noScaling,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Face extends StatelessWidget {
  const Face(this.index, {super.key, this.size = 48, this.ring = Colors.white});
  final int index;
  final double size;
  final Color ring;

  static const order = [0, 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 6];

  static String _svg(int i) {
    final f = i >= 0 && i < faceArt.length ? faceArt[i] : null;
    final body = f == null
        ? '<circle cx="24" cy="19" r="9" fill="#5f7a82"/><path d="M6 48q2-17 18-17t18 17z" fill="#5f7a82"/>'
        : '<path d="M4 48q2-13 20-13t20 13z" fill="${f.$2}"/><rect x="20" y="29" width="8" height="9" fill="${f.$1}"/>'
              '<ellipse cx="24" cy="22" rx="10.5" ry="12.5" fill="${f.$1}"/><circle cx="19.5" cy="21" r="1.4"/>'
              '<circle cx="28.5" cy="21" r="1.4"/><path d="M20.5 27.5q3.5 2.6 7 0" fill="none" stroke="#5a2416" '
              'stroke-width="1.5"/>${f.$3}';
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><rect width="48" height="48" fill="#cfdde0"/>$body</svg>';
  }

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(shape: BoxShape.circle, color: ring),
    child: ClipOval(child: SvgPicture.string(_svg(index), excludeFromSemantics: true)),
  );
}
