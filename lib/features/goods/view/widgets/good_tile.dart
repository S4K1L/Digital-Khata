import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';

class TileGrid extends StatelessWidget {
  const TileGrid(this.tiles, {super.key});
  final List<Widget> tiles;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = (box.maxWidth / 130).floor().clamp(3, 6), w = (box.maxWidth - 9 * (n - 1)) / n - .01;
      return Wrap(spacing: 9, runSpacing: 9, children: [for (final t in tiles) SizedBox(width: w, child: t)]);
    },
  );
}

class GoodTile extends StatelessWidget {
  const GoodTile(this.good, {super.key, required this.onTap, this.count, this.price});
  final Good good;
  final VoidCallback onTap;
  final int? count;
  final String? price;
  @override
  Widget build(BuildContext context) {
    final shop = context.shop, t = context.t, name = t.name(good.bn, good.en);
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        Tap(
          onTap: onTap,
          label: [name, ?price, if (count != null) t.qty(count!)].join(', '),
          selected: count != null,
          color: Colors.white,
          border: count != null ? C.main(shop) : C.edge,
          height: 80,
          pad: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Pic(good.pic, name),
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(17, 700, null, 1.3)),
              if (price != null) Text(price!, style: ts(15, 700, C.quiet, 1.15)),
              if (price != null) const SizedBox(height: 5),
            ],
          ),
        ),
        if (count != null)
          Positioned(
            top: -5,
            right: -4,
            child: ExcludeSemantics(
              child: Container(
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: C.main(shop), borderRadius: BorderRadius.circular(16)),
                child: Text(t.qty(count!), style: ts(18, 800, Colors.white, 1.15), textScaler: TextScaler.noScaling),
              ),
            ),
          ),
      ],
    );
  }
}
