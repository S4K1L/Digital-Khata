import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/models.dart';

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
  static Color main(Shop shop) => shop.halkhata ? crimson : brown;
  static Color cover(Shop shop, int i) => shop.halkhata ? const Color(0xFFA3172A) : covers[i % covers.length];
  static Color money(int due) => due > 0 ? red : green;
}

/// Status bar icons: white over leather and wood, dark over the cream screens.
const lightIcons = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

const darkIcons = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
);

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
