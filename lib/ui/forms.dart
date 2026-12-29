import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../model.dart';
import '../words.dart';
import 'khata.dart';
import 'page_turn.dart';
import 'parts.dart';
import 'shelf.dart';
import 'write.dart';

/// A new khata, or changes to one.
class CustomerForm extends StatefulWidget {
  const CustomerForm({super.key, this.old, this.name = ''});
  final Customer? old;
  final String name;
  @override
  State<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<CustomerForm> {
  late final _name = TextEditingController(text: widget.old?.name ?? widget.name.trim());
  late final _tel = TextEditingController(text: widget.old?.tel);
  late int _face = widget.old?.face ?? 6;
  late int _cover = widget.old?.cover ?? AppState.read(context).customers.length % C.covers.length;
  String _opening = '';

  @override
  void dispose() {
    _name.dispose();
    _tel.dispose();
    super.dispose();
  }

  void _save() {
    final s = AppState.read(context), old = widget.old, name = _name.text.trim(), tel = latinDigits(_tel.text.trim());
    if (name.isEmpty) return s.warn(s.t('আগে নাম লিখুন বা বলুন', 'Write or say the name first'));
    if (old != null) {
      Navigator.pop(context);
      return s.changeCustomer(old.copyWith(name: name, tel: tel, face: _face, cover: _cover));
    }
    final id = s.addCustomer(name: name, tel: tel, face: _face, cover: _cover, opening: poisha(_opening));
    Navigator.pushReplacement(
      context,
      OpenBook<void>(
        screen: KhataScreen(id),
        from: Rect.fromCenter(center: MediaQuery.sizeOf(context).center(Offset.zero), width: 140, height: 174),
        cover: C.cover(s, _cover),
        settings: const RouteSettings(name: KhataScreen.route),
      ),
    );
  }

  Future<void> _putAway(Customer c) async {
    final s = AppState.read(context), t = s.t, due = s.due(c.id);
    if (due != 0) {
      final ok = await sure(
        context,
        t('${c.name}: ${t.taka(due)} ${t.dueWord(due)}। তবু সরাবেন?', '${c.name}: ${t.taka(due)} ${t.dueWord(due)}. Put away anyway?'),
        more: t('নাম দিয়ে খুঁজলে খাতা আবার পাবেন।', 'You can find it again by searching the name.'),
        yes: t('হ্যাঁ, সরান', 'Yes, put away'),
        no: t('না, থাক', 'No, keep it'),
      );
      if (!ok) return;
    }
    if (!mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
    s.putAway(c, true);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, old = widget.old;
    return Sheet(
      top: TopBar(old == null ? t('নতুন খাতা', 'New khata') : t('খাতা ঠিক করুন', 'Edit this khata')),
      foot: MainButton(
        icon: 'tick',
        text: old == null ? t('খাতা বানান', 'Make khata') : t('ঠিক করে রাখুন', 'Save change'),
        onTap: _save,
      ),
      children: [
        Row(
          children: [
            SizedBox(
              width: 122,
              child: ValueListenableBuilder(
                valueListenable: _name,
                builder: (_, v, _) => BookFace(
                  face: _face,
                  color: C.cover(s, _cover),
                  name: v.text.trim().isEmpty ? t('নাম', 'Name') : v.text,
                  height: 126,
                  faceSize: 44,
                ),
              ),
            ),
            const SizedBox(width: 22),
            Expanded(
              child: Text(t('চেহারা আর রং বেছে নিন। তাকে দেখেই চিনবেন।', 'Pick a face and a colour, so you know the book at a glance.')),
            ),
          ],
        ),
        Field(label: t('নাম', 'Name'), controller: _name, onMic: () => Voice.of(context).fill(context, _name)),
        Field(
          label: t('মোবাইল (না দিলেও চলবে)', 'Mobile (optional)'),
          controller: _tel,
          keyboard: TextInputType.phone,
          formats: [FilteringTextInputFormatter.allow(RegExp(r'[0-9০-৯+\- ]')), LengthLimitingTextInputFormatter(18)],
        ),
        if (old == null)
          RowButton(
            icon: 'book',
            text: t('কাগজের খাতার আগের বাকি', 'Earlier due on paper'),
            end: Text(
              _opening.isEmpty ? t('নেই', 'None') : t.taka(poisha(_opening)),
              style: ts(20, 800, _opening.isEmpty ? C.quiet : C.red),
            ),
            onTap: () async {
              final v = await askNumber(context, title: t('আগের বাকি কত?', 'How much is the earlier due?'), start: _opening);
              if (v != null && mounted) setState(() => _opening = v);
            },
          ),
        _Grid(
          across: 6,
          children: [
            for (final i in Face.order)
              Tap(
                onTap: () => setState(() => _face = i),
                label: '${t('চেহারা', 'Face')} ${t.digits(Face.order.indexOf(i) + 1)}',
                selected: _face == i,
                border: _face == i ? C.main(s) : null,
                color: _face == i ? Colors.white : Colors.transparent,
                height: 52,
                child: Face(i, size: 44),
              ),
          ],
        ),
        _Grid(
          across: 6,
          children: [
            for (final (i, color) in C.covers.indexed)
              Tap(
                onTap: () => setState(() => _cover = i),
                label: '${t('রং', 'Colour')} ${t.digits(i + 1)}',
                selected: _cover == i,
                color: color,
                ink: Colors.white,
                radius: 24,
                child: _cover == i ? const Ic('tick', color: Colors.white) : const SizedBox(),
              ),
          ],
        ),
        if (old != null)
          Tap(
            onTap: () {
              if (!old.hidden) {
                _putAway(old);
                return;
              }
              Navigator.pop(context);
              s.putAway(old, false);
            },
            ink: C.brown,
            child: Text(old.hidden ? t('খাতা তাকে ফিরিয়ে আনুন', 'Put back on the shelf') : t('খাতা তাক থেকে সরান', 'Take off the shelf')),
          ),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.across, required this.children});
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

/// All products, to change or add.
class GoodsScreen extends StatelessWidget {
  const GoodsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t;
    return Sheet(
      top: TopBar(t('আমার মাল', 'My goods')),
      foot: MainButton(icon: 'plus', text: t('নতুন মাল', 'New product'), onTap: () => push(context, const GoodForm())),
      children: [
        Text(t('নাম, দাম বা ছবি বদলাতে মালে চাপ দিন।', 'Press a product to change its name, price or picture.')),
        TileGrid([
          for (final g in s.selling)
            GoodTile(
              g,
              price: g.price == 0 ? t('দাম দিন', 'Set price') : t.taka(g.price),
              onTap: () => push(context, GoodForm(old: g)),
            ),
        ]),
      ],
    );
  }
}

/// A new product, or changes to one. Pictures are built in; nothing is uploaded.
class GoodForm extends StatefulWidget {
  const GoodForm({super.key, this.old});
  final Good? old;
  @override
  State<GoodForm> createState() => _GoodFormState();
}

class _GoodFormState extends State<GoodForm> {
  late final _name = TextEditingController(
    text: widget.old == null ? '' : AppState.read(context).t.name(widget.old!.bn, widget.old!.en),
  );
  late Unit _unit = widget.old?.unit ?? Unit.pc;
  late int _price = widget.old?.price ?? 0;
  late String _pic = widget.old?.pic ?? letterPic;
  late bool _picked = widget.old != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _named(String v) => setState(() {
    if (!_picked) _pic = picFor(v);
  });

  void _save() {
    final s = AppState.read(context), t = s.t;
    if (_name.text.trim().isEmpty) return s.warn(t('আগে মালের নাম লিখুন', 'Write the product name first'));
    final g = s.saveGood(old: widget.old, name: _name.text, unit: _unit, price: _price, pic: _pic);
    if (g == null) return s.warn(t('এই নামে মাল আছে', 'You already have a product with this name'));
    Navigator.pop(context, g);
    s.say(t('মাল রাখা হয়েছে', 'Product saved'));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, old = widget.old;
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
                onMic: () => Voice.of(context).fill(context, _name, _named),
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
        _Grid(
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
                border: _pic == k ? C.main(s) : null,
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
              s.stopSelling(old);
            },
            ink: C.brown,
            child: Text(t('এই মাল আর বেচি না', 'I no longer sell this')),
          ),
      ],
    );
  }
}
