import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'parts.dart';

/// Distance between the rules on the paper, and where the first one is.
const ruleGap = 36.0, ruleStart = 32.0;

/// A sheet of paper lifting, bending and falling to the left. [p] goes from 0 (flat) to 1 (turned over).
///
/// The page's picture is cut into upright strips, each hinged on the one before it.
class SheetPainter extends CustomPainter {
  SheetPainter({required this.image, required this.p, required this.scale});
  final ui.Image image;
  final double p, scale;

  static const _strips = 22, _rows = 8, _eye = 1300.0;

  @override
  void paint(Canvas canvas, Size size) {
    final bend = sin(pi * p), w = size.width / _strips;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(size.width * .85, 0), [
          const Color(0xFF1A0B04).withValues(alpha: .7 * bend * (1 - p)),
          const Color(0x001A0B04),
        ]),
    );

    var angle = (-180 * p + 40 * bend) * pi / 180;
    final step = -80 * bend / (_strips - 1) * pi / 180;
    final edges = [(0.0, 0.0)];
    final angles = <double>[];
    for (var i = 0; i < _strips; i++) {
      if (i > 0) angle += step;
      angles.add(angle);
      final (x, z) = edges.last;
      edges.add((x + w * cos(angle), z - w * sin(angle)));
    }

    final cx = size.width / 2, cy = size.height * .45;
    Offset see(int edge, double y) {
      final (x, z) = edges[edge];
      final s = _eye / (_eye - z);
      return Offset(cx + (x - cx) * s, cy + (y - cy) * s);
    }

    final order = [for (var i = 0; i < _strips; i++) i]
      ..sort((a, b) => (edges[a].$2 + edges[a + 1].$2).compareTo(edges[b].$2 + edges[b + 1].$2));
    final paper = Paint()
      ..shader = ui.ImageShader(
        image,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
        filterQuality: FilterQuality.medium,
      );
    for (final i in order) {
      final front = see(i + 1, cy).dx > see(i, cy).dx;
      final light = 1 - min(.42, sin(angles[i]).abs() * .38).toDouble();
      final tone = Color.from(alpha: 1, red: light, green: light * .985, blue: light * .95);
      final at = <Offset>[], from = <Offset>[], join = <int>[];
      for (var r = 0; r <= _rows; r++) {
        final y = size.height * r / _rows;
        at.addAll([see(i, y), see(i + 1, y)]);
        from.addAll([Offset(w * i * scale, y * scale), Offset(w * (i + 1) * scale, y * scale)]);
        if (r > 0) {
          final n = r * 2;
          join.addAll([n - 2, n - 1, n, n - 1, n + 1, n]);
        }
      }
      if (front) {
        canvas.drawVertices(
          ui.Vertices(VertexMode.triangles, at, textureCoordinates: from, colors: List.filled(at.length, tone), indices: join),
          BlendMode.modulate,
          paper,
        );
      } else {
        final back = Color.lerp(const Color(0xFFE6D9B9), const Color(0xFFF7EFDA), i / _strips)!;
        canvas.drawVertices(
          ui.Vertices(
            VertexMode.triangles,
            at,
            colors: List.filled(at.length, Color.from(alpha: 1, red: back.r * light, green: back.g * light, blue: back.b * light)),
            indices: join,
          ),
          BlendMode.dst,
          Paint(),
        );
        final rule = Paint()
          ..color = C.rule.withValues(alpha: .5)
          ..strokeWidth = 1;
        for (var y = ruleStart; y < size.height; y += ruleGap) {
          canvas.drawLine(see(i, y), see(i + 1, y), rule);
        }
      }
    }
  }

  @override
  bool shouldRepaint(SheetPainter old) => old.p != p || old.image != image;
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

/// A book taken from the shelf: it comes forward from [from], then its cover swings open.
class OpenBook<T> extends PageRouteBuilder<T> {
  OpenBook({required Widget screen, required Rect from, required Color cover, super.settings})
    : super(
        transitionDuration: const Duration(milliseconds: 660),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        opaque: false,
        pageBuilder: (_, _, _) => screen,
        transitionsBuilder: (context, a, _, child) {
          if (a.status == AnimationStatus.reverse || MediaQuery.disableAnimationsOf(context)) {
            return FadeTransition(opacity: a, child: child);
          }
          if (a.isCompleted) return child;
          final full = Offset.zero & MediaQuery.sizeOf(context);
          final come = Curves.easeInOut.transform((a.value / .4).clamp(0, 1));
          final open = Curves.easeInOut.transform(((a.value - .4) / .6).clamp(0, 1));
          return Stack(
            children: [
              if (come == 1) Positioned.fill(child: child) else Offstage(child: child),
              Positioned.fromRect(
                rect: Rect.lerp(from, full, come)!,
                child: Transform(
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, .0008)
                    ..rotateY(open * 118 * pi / 180),
                  child: Leather(
                    color: cover,
                    radius: BorderRadius.circular(8),
                    child: FractionallySizedBox(
                      widthFactor: .62,
                      heightFactor: .36,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: C.paper, borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
}
