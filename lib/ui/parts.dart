import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../art.dart';
import '../model.dart';

abstract final class C {
  static const red = Color(0xFFB3261E), green = Color(0xFF17683A), amber = Color(0xFF7D4A00);
  static const brown = Color(0xFF53271A), crimson = Color(0xFF8A1426), ink = Color(0xFF2A1A12);
  static const blueInk = Color(0xFF1C2B5A), greyInk = Color(0xFF44506F);
  static const paper = Color(0xFFFCF7EA), ground = Color(0xFFF6ECD8), foot = Color(0xFFFFF8E8);
  static const edge = Color(0xFFD9C7A5), field = Color(0xFFC4AB82), sand = Color(0xFFE6D3AC), key = Color(0xFFECDCB8);
  static const goldInk = Color(0xFF3D2208), gold = Color(0xFFEFC05C), rule = Color(0xFFA9C3D8), quiet = Color(0xFF5C4636);
  static const covers = [
    Color(0xFF6B2F1C), Color(0xFF1F4D3F), Color(0xFF27406E), Color(0xFF7B1F2B), Color(0xFF8A5A1C), Color(0xFF4D3563), //
  ];

  /// The colour of the headers and main buttons.
  static Color main(AppState s) => s.shop.halkhata ? crimson : brown;
  static Color cover(AppState s, int i) => s.shop.halkhata ? const Color(0xFFA3172A) : covers[i % covers.length];
  static Color money(int due) => due > 0 ? red : green;
}

TextStyle ts(double size, [double weight = 500, Color? color, double height = 1.25]) => TextStyle(
  fontFamily: 'Anek',
  fontSize: size,
  height: height,
  color: color,
  fontWeight: FontWeight.values[(weight ~/ 100) - 1],
  fontVariations: [FontVariation('wght', weight)],
);

/// Handwriting, for names and goods only. Money is never written this way.
TextStyle hand(bool bangla, double size, Color color) => TextStyle(
  fontFamily: bangla ? 'Galada' : 'Kalam',
  fontFamilyFallback: const ['Galada', 'Kalam', 'Anek'],
  fontWeight: bangla ? FontWeight.w400 : FontWeight.w700,
  fontSize: size,
  height: 1.2,
  color: color,
);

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
    color: C.main(AppState.of(context)),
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
    final t = AppState.of(context).t;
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
    final t = AppState.of(context).t;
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

class TopBar extends StatelessWidget {
  const TopBar(this.title, {super.key, this.face, this.back = true, this.end});
  final String title;
  final int? face;
  final bool back;
  final Widget? end;
  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context);
    return Material(
      color: C.main(s),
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
                  if (back) RoundIcon('back', label: s.t('পেছনে', 'Back'), onTap: () => Navigator.maybePop(context)),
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
        if (onMic != null) RoundIcon('mic', label: AppState.of(context).t('বলে লিখুন', 'Say it'), onTap: onMic),
      ],
    ),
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

/// The total due, its colour and word, and the button that reads it aloud.
class DueBar extends StatelessWidget {
  const DueBar({super.key, required this.customer});
  final Customer customer;
  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), due = s.due(customer.id);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 3, 6, 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.edge),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: C.ink),
        child: Row(
          children: [
            Text(due < 0 ? s.t('জমা আছে', 'Advance') : s.t('মোট বাকি', 'Total due'), style: ts(18, 700)),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(s.t.taka(due), key: const Key('due'), style: ts(32, 800, C.money(due), 1.2)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            RoundIcon(
              'say',
              label: s.t('শুনুন', 'Listen'),
              size: 48,
              color: const Color(0xFFE8D3A5),
              onTap: () => Voice.of(context).say(context, s.t.spoken(customer.name, due)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Speaking and listening. The phone's own engines are used; tests use a silent one.
abstract class Voice {
  static Voice of(BuildContext context) => context.getInheritedWidgetOfExactType<VoiceScope>()!.voice;

  Future<void> speak(String text, {required bool bangla});

  /// Null if the phone cannot listen now.
  Future<String?> listen({required bool bangla});

  void say(BuildContext context, String text) {
    final s = AppState.read(context);
    s.say(text, icon: 'say');
    if (s.shop.voice) speak(text, bangla: s.shop.bangla);
  }

  Future<void> fill(BuildContext context, TextEditingController into, [ValueChanged<String>? then]) async {
    final s = AppState.read(context);
    s.say(s.t('এখন বলুন…', 'Speak now…'), icon: 'mic');
    final heard = await listen(bangla: s.shop.bangla);
    if (heard == null) return s.warn(s.t('মাইক এখন চলছে না। লিখে দিন।', 'The mic is not working now. Please type.'));
    s.note.value = null;
    if (heard.isEmpty || !context.mounted) return;
    into.text = heard;
    then?.call(heard);
  }
}

class VoiceScope extends InheritedWidget {
  const VoiceScope({super.key, required this.voice, required super.child});
  final Voice voice;
  @override
  bool updateShouldNotify(VoiceScope old) => false;
}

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
  final t = AppState.read(context).t;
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
