import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../../../khata/view/khata_screen.dart';

/// The edges of a closed book's pages, then its shadow.
const _pageEdges = [
  BoxShadow(color: Color(0xAA000000), offset: Offset(9, 4), blurRadius: 8),
  BoxShadow(color: Color(0xFF6B5636), offset: Offset(6, 2)),
  BoxShadow(color: Color(0xFFEFE2C4), offset: Offset(5, 1)),
  BoxShadow(color: Color(0xFFB9A67F), offset: Offset(3, 1)),
  BoxShadow(color: Color(0xFFEFE2C4), offset: Offset(2, 0)),
];

class BookCover extends StatelessWidget {
  const BookCover(this.customer, {super.key, required this.due});
  final Customer customer;
  final int due;

  @override
  Widget build(BuildContext context) {
    final t = context.t, shop = context.shop;
    return Semantics(
      button: true,
      label: '${customer.name}, ${due == 0 ? '' : t.taka(due)} ${t.dueWord(due)}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => openKhata(context, customer),
        child: Opacity(
          opacity: customer.hidden ? .6 : 1,
          child: BookFace(
            face: customer.face,
            color: C.cover(shop, customer.cover),
            name: customer.name,
            foot: Text.rich(
              TextSpan(
                style: ts(22, 800, C.money(due), 1.15),
                children: [
                  if (due == 0)
                    const WidgetSpan(alignment: PlaceholderAlignment.middle, child: Ic('tick', size: 20, color: C.green))
                  else
                    TextSpan(text: '${t.taka(due)} '),
                  TextSpan(text: t.dueWord(due), style: ts(15, 700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BookFace extends StatelessWidget {
  const BookFace({super.key, required this.face, required this.color, required this.name, this.foot, this.height = 174, this.faceSize = 54});
  final int face;
  final Color color;
  final String name;
  final Widget? foot;
  final double height, faceSize;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Leather(
      color: color,
      radius: const BorderRadius.horizontal(left: Radius.circular(4), right: Radius.circular(9)),
      shadow: _pageEdges,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 13, 10, 10),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: C.paper,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: C.field),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Face(face, size: faceSize, ring: C.field),
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(20, 700, C.ink)),
            if (foot != null) FittedBox(fit: BoxFit.scaleDown, child: foot),
          ],
        ),
      ),
    ),
  );
}

/// Takes the book from where it stands, or simply opens it if it is not on screen.
void openKhata(BuildContext context, Customer c) {
  final box = context.findRenderObject() as RenderBox?;
  final from = box == null || !box.attached ? Rect.zero : box.localToGlobal(Offset.zero) & box.size;
  FocusManager.instance.primaryFocus?.unfocus();
  Navigator.push(
    context,
    OpenBook<void>(
      screen: KhataScreen(c.id),
      from: from,
      cover: C.cover(context.readShop, c.cover),
      settings: const RouteSettings(name: KhataScreen.route),
    ),
  );
}
