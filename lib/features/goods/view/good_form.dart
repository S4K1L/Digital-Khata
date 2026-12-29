import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/goods_repository.dart';
import '../view_model/good_form_cubit.dart';

/// A new product, or changes to one. Pictures are built in; nothing is uploaded.
class GoodForm extends StatefulWidget {
  const GoodForm({super.key, this.old});
  final Good? old;
  @override
  State<GoodForm> createState() => _GoodFormState();
}

class _GoodFormState extends State<GoodForm> {
  late final GoodFormCubit _form;
  late final _name = TextEditingController(
    text: widget.old == null ? '' : context.readT.name(widget.old!.bn, widget.old!.en),
  );
  late Unit _unit = widget.old?.unit ?? Unit.pc;
  late int _price = widget.old?.price ?? 0;
  late String _pic = widget.old?.pic ?? letterPic;
  late bool _picked = widget.old != null;

  @override
  void initState() {
    super.initState();
    _form = GoodFormCubit(context.read<GoodsRepository>());
  }

  @override
  void dispose() {
    _name.dispose();
    _form.close();
    super.dispose();
  }

  void _named(String v) => setState(() {
    if (!_picked) _pic = picFor(v);
  });

  void _save() {
    final t = context.readT, notices = context.notices;
    if (_name.text.trim().isEmpty) return notices.warn(t('আগে মালের নাম লিখুন', 'Write the product name first'));
    final g = _form.save(old: widget.old, name: _name.text, unit: _unit, price: _price, pic: _pic);
    if (g == null) return notices.warn(t('এই নামে মাল আছে', 'You already have a product with this name'));
    Navigator.pop(context, g);
    notices.say(t('মাল রাখা হয়েছে', 'Product saved'));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t, shop = context.shop, old = widget.old;
    return Sheet(
      top: TopBar(old == null ? t('নতুন মাল', 'New product') : t('মাল ঠিক করুন', 'Edit product')),
      foot: MainButton(icon: 'tick', text: t('রাখুন', 'Save'), onTap: _save),
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: C.edge),
              ),
              child: Pic(_pic, _name.text, size: 62),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Field(
                label: t('মালের নাম', 'Product name'),
                controller: _name,
                onChanged: _named,
                onMic: () => fillByVoice(context, _name, _named),
              ),
            ),
          ],
        ),
        Choices(of: [for (final u in Unit.values) (u, t.unit(u))], value: _unit, onPick: (u) => setState(() => _unit = u)),
        RowButton(
          icon: 'cash',
          text: t.priceOfOne(_unit),
          end: Text(_price == 0 ? t('দাম দিন', 'Set price') : t.taka(_price), style: ts(22, 800)),
          onTap: () async {
            final v = await askNumber(context, title: t.priceOfOne(_unit), start: _price == 0 ? '' : '${_price ~/ 100}');
            if (v != null && mounted) setState(() => _price = poisha(v));
          },
        ),
        Text(t('ছবি বেছে নিন', 'Choose a picture')),
        EvenGrid(
          across: 6,
          children: [
            for (final k in [letterPic, ...picNames.keys])
              Tap(
                onTap: () => setState(() {
                  _pic = k;
                  _picked = true;
                }),
                label: k == letterPic ? t('প্রথম অক্ষর', 'First letter') : t(picNames[k]!.$1, picNames[k]!.$2),
                selected: _pic == k,
                border: _pic == k ? C.main(shop) : null,
                color: _pic == k ? Colors.white : Colors.transparent,
                height: 52,
                child: Pic(k, _name.text.trim().isEmpty ? t('অ', 'A') : _name.text, size: 40),
              ),
          ],
        ),
        if (old != null)
          Tap(
            onTap: () {
              Navigator.pop(context);
              _form.stopSelling(old);
            },
            ink: C.brown,
            child: Text(t('এই মাল আর বেচি না', 'I no longer sell this')),
          ),
      ],
    );
  }
}
