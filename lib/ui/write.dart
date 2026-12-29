import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../model.dart';
import '../words.dart';
import 'forms.dart';
import 'khata.dart';
import 'parts.dart';

/// Whether they paid for the goods.
enum Paid { nothing, some, all }

/// Goods being written, before they are saved.
class Basket {
  Basket({Entry? old}) : lines = [...?old?.lines] {
    if (old == null) return;
    paid = old.paid <= 0
        ? Paid.nothing
        : old.paid >= old.total
        ? Paid.all
        : Paid.some;
    if (paid == Paid.some) typedPaid = '${old.paid ~/ 100}';
  }

  final List<Line> lines;
  Paid? paid;
  String typedPaid = '';

  // The line being typed.
  final name = TextEditingController();
  String qty = '1', price = '';
  Unit unit = Unit.pc;

  Line? typed(AppState s) {
    final q = milli(qty), p = poisha(price), n = name.text.trim();
    if (q <= 0 || p <= 0) return null;
    final g = n.isEmpty ? null : s.goodNamed(n);
    return Line(
      good: g?.id,
      bn: g?.bn ?? n,
      en: g?.en ?? n,
      unit: unit,
      pic: g?.pic ?? picFor(n),
      qty: q,
      price: p,
    );
  }

  int total(AppState s) => sumLines([...lines, ?typed(s)]);

  /// Moves the typed line into the list. A new name also becomes a picture button for next time.
  void keep(AppState s) {
    var l = typed(s);
    if (l != null) {
      if (l.good == null && l.bn.isNotEmpty) {
        final g = s.saveGood(name: l.bn, unit: l.unit, price: l.price, pic: l.pic);
        if (g != null) l = Line.of(g, qty: l.qty);
      }
      lines.insert(0, l);
    }
    name.clear();
    qty = '1';
    price = '';
    unit = Unit.pc;
  }

  int paidOf(int total) => switch (paid) {
    Paid.all => total,
    Paid.some => poisha(typedPaid).clamp(0, total),
    _ => 0,
  };
}

/// What was taken: press pictures, or type name, quantity and price.
class SaleScreen extends StatefulWidget {
  const SaleScreen(this.customer, {super.key, this.old});
  final String customer;
  final Entry? old;
  @override
  State<SaleScreen> createState() => _SaleState();
}

class _SaleState extends State<SaleScreen> {
  late final _b = Basket(old: widget.old);
  bool _typing = false, _onQty = false, _untouched = true;
  int _page = 0;

  static const _perPage = 8;

  @override
  void initState() {
    super.initState();
    // A page with only a price opens where only a price was typed.
    if (widget.old case Entry(lines: [final l]) when l.bn.isEmpty) {
      _typing = true;
      _b
        ..qty = const Words(false).qty(l.qty)
        ..price = '${l.price ~/ 100}'
        ..unit = l.unit
        ..lines.clear();
    }
  }

  @override
  void dispose() {
    _b.name.dispose();
    super.dispose();
  }

  Future<void> _add(Good g) async {
    final i = _b.lines.indexWhere((l) => l.good == g.id);
    if (i >= 0) return setState(() => _b.lines[i] = _b.lines[i].copyWith(qty: _b.lines[i].qty + 1000));
    setState(() => _b.lines.insert(0, Line.of(g)));
    if (g.price == 0) await _price(0);
  }

  Future<void> _price(int i) async {
    final t = AppState.read(context).t, l = _b.lines[i];
    final v = await askNumber(
      context,
      title: '${t.name(l.bn, l.en)}: ${t.priceOfOne(l.unit)}',
      start: l.price == 0 ? '' : '${l.price ~/ 100}',
    );
    if (v != null && mounted) setState(() => _b.lines[i] = _b.lines[i].copyWith(price: poisha(v)));
  }

  Future<void> _qty(int i) async {
    final t = AppState.read(context).t, l = _b.lines[i];
    final v = await askNumber(
      context,
      title: t('${t.name(l.bn, l.en)} কত ${t.unit(l.unit)}?', 'How many ${t.unit(l.unit)} of ${t.name(l.bn, l.en)}?'),
      start: const Words(false).qty(l.qty),
      unit: t.unit(l.unit),
    );
    if (v != null && milli(v) > 0 && mounted) setState(() => _b.lines[i] = _b.lines[i].copyWith(qty: milli(v)));
  }

  void _step(int i, int by) => setState(() {
    final q = _b.lines[i].qty + by;
    q <= 0 ? _b.lines.removeAt(i) : _b.lines[i] = _b.lines[i].copyWith(qty: q);
  });

  Future<void> _newGood() async {
    final g = await push<Good>(context, const GoodForm());
    if (g == null || !mounted) return;
    _page = (AppState.read(context).selling.length - 1) ~/ _perPage;
    await _add(g);
  }

  void _next() {
    final s = AppState.read(context);
    setState(() => _b.keep(s));
    if (_b.lines.any((l) => l.price == 0)) {
      _price(_b.lines.indexWhere((l) => l.price == 0));
      return;
    }
    push(context, PaidScreen(widget.customer, _b, old: widget.old));
  }

  List<Widget> _rows(VoidCallback changed) => [
    for (var i = 0; i < _b.lines.length; i++)
      _LineRow(
        line: _b.lines[i],
        onQty: () => _qty(i).then((_) => changed()),
        onPrice: () => _price(i).then((_) => changed()),
        onStep: (by) {
          _step(i, by);
          changed();
        },
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, c = s.customer(widget.customer), total = _b.total(s);
    return Sheet(
      top: TopBar(
        widget.old == null ? t('${c.name} কী নিল?', '${c.name} took what?') : t('মাল ঠিক করুন', 'Correct the goods'),
        face: c.face,
      ),
      gap: 9,
      foot: SumFoot(
        label: t('মোট দাম', 'Total price'),
        sum: t.taka(total),
        button: MainButton(
          icon: 'fwd',
          after: true,
          text: t('এরপর', 'Next'),
          onTap: total > 0 || _b.lines.isNotEmpty ? _next : null,
        ),
      ),
      children: [
        Choices(
          of: [(false, t('ছবি দেখে', 'Pick pictures')), (true, t('নাম-দাম লিখে', 'Type name, price'))],
          value: _typing,
          onPick: (v) => setState(() {
            if (!v) _b.keep(s);
            _typing = v;
          }),
        ),
        if (_typing) ..._typed(s) else ..._pictures(s),
      ],
    );
  }

  List<Widget> _pictures(AppState s) {
    final t = s.t, all = s.selling, pages = (all.length / _perPage).ceil().clamp(1, 999);
    final at = _page.clamp(0, pages - 1);
    final tiles = [
      for (final g in all.skip(at * _perPage).take(_perPage))
        GoodTile(g, count: _b.lines.where((l) => l.good == g.id).firstOrNull?.qty, onTap: () => _add(g)),
      Tap(
        onTap: _newGood,
        color: const Color(0xFFFFE9B8),
        border: const Color(0xFFA3701D),
        ink: C.brown,
        height: 80,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [const Ic('plus', color: C.brown), FittedBox(child: Text(t('নতুন মাল', 'New product'), style: ts(17, 700)))],
        ),
      ),
    ];
    return [
      TileGrid(tiles),
      if (pages > 1)
        Row(
          children: [
            Tap(
              onTap: at > 0 ? () => setState(() => _page = at - 1) : null,
              ink: C.brown,
              width: 112,
              child: IconText('back', t('আগের', 'Before'), size: 18),
            ),
            Expanded(child: Text('${t.digits(at + 1)}/${t.digits(pages)}', textAlign: TextAlign.center, style: ts(18, 700))),
            Tap(
              onTap: at < pages - 1 ? () => setState(() => _page = at + 1) : null,
              ink: C.brown,
              width: 112,
              child: IconText('fwd', t('আরও মাল', 'More goods'), after: true, size: 18),
            ),
          ],
        ),
      if (_b.lines.isEmpty)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            t('মালের ছবিতে চাপ দিন। দুইবার চাপ দিলে দুইটা।', 'Press a picture. Press twice for two.'),
            textAlign: TextAlign.center,
            style: ts(19),
          ),
        )
      else
        Column(children: _rows(() {})),
    ];
  }

  List<Widget> _typed(AppState s) {
    final t = s.t, n = _b.lines.length, known = s.selling.where((g) => g.matches(_b.name.text)).take(8).toList();
    Widget cell(bool qty, String label, String value, [Widget? end]) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _onQty == qty ? C.main(s) : C.field, width: _onQty == qty ? 3 : 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Tap(
                onTap: () => setState(() {
                  _onQty = qty;
                  _untouched = true;
                }),
                selected: _onQty == qty,
                height: 62,
                radius: 11,
                pad: const EdgeInsets.symmetric(horizontal: 8),
                align: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: ts(15, 600))),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: ts(28, 800, null, 1.15))),
                  ],
                ),
              ),
            ),
            ?end,
          ],
        ),
      ),
    );
    return [
      Field(
        label: t('মালের নাম (না দিলেও চলবে)', 'Product name (optional)'),
        controller: _b.name,
        onChanged: (_) => setState(() {}),
        onMic: () => Voice.of(context).fill(context, _b.name, (_) => setState(() {})),
      ),
      SizedBox(
        height: 48,
        child: known.isEmpty
            ? Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  t('নতুন মাল। ছবির তাকেও যোগ হবে।', 'New product. It joins your pictures too.'),
                  style: ts(17, 600, C.green),
                ),
              )
            : ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final g in known)
                    Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: Tap(
                        onTap: () => setState(() {
                          _b
                            ..name.text = t.name(g.bn, g.en)
                            ..unit = g.unit
                            ..price = g.price == 0 ? '' : '${g.price ~/ 100}';
                          _onQty = true;
                          _untouched = true;
                        }),
                        color: Colors.white,
                        border: C.edge,
                        radius: 24,
                        pad: const EdgeInsets.only(left: 6, right: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Pic(g.pic, t.name(g.bn, g.en), size: 32),
                            const SizedBox(width: 4),
                            Text(t.name(g.bn, g.en), style: ts(17, 600)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
      Row(
        children: [
          cell(
            true,
            t('কত?', 'How many?'),
            t.digits(_b.qty.isEmpty ? '0' : _b.qty),
            Tap(
              onTap: () => setState(() => _b.unit = Unit.values[(_b.unit.index + 1) % Unit.values.length]),
              label: '${t('মাপ বদলান', 'Change unit')}: ${t.unit(_b.unit)}',
              color: C.key,
              height: 60,
              width: 58,
              radius: 11,
              child: Text(t.unit(_b.unit), style: ts(17, 700)),
            ),
          ),
          const SizedBox(width: 9),
          cell(false, t.priceOfOne(_b.unit), '৳${t.group(int.tryParse(_b.price) ?? 0)}'),
        ],
      ),
      Pad(
        dot: _onQty,
        height: 50,
        onKey: (k) => setState(() {
          final now = _onQty ? _b.qty : _b.price, v = Pad.next(_untouched && k != 'x' ? '' : now, k, dot: _onQty);
          _untouched = false;
          _onQty ? _b.qty = v : _b.price = v;
        }),
      ),
      Row(
        children: [
          Expanded(
            child: Tap(
              onTap: n == 0
                  ? null
                  : () => ask<void>(
                      context,
                      (sheet, set) => [
                        Text(t('যা যা লেখা হয়েছে', 'Written so far'), style: ts(22, 700)),
                        ..._rows(() => set(() {})),
                        MainButton(icon: 'tick', text: t('ঠিক আছে', 'Done'), onTap: () => Navigator.pop(sheet)),
                      ],
                    ),
              color: C.sand,
              height: 50,
              pad: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                child: Text(
                  n == 0 ? t('এখনো ১টাও না', 'None added yet') : t('${t.digits(n)}টি মাল দেখুন', 'See $n added'),
                  style: ts(17, 700),
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Tap(
              onTap: _b.typed(s) == null
                  ? null
                  : () => setState(() {
                      _b.keep(s);
                      _onQty = false;
                      _untouched = true;
                    }),
              color: const Color(0xFFFFE9B8),
              border: const Color(0xFFA3701D),
              height: 50,
              pad: const EdgeInsets.symmetric(horizontal: 6),
              child: IconText('plus', t('আরও মাল', 'Add another'), size: 17),
            ),
          ),
        ],
      ),
    ];
  }
}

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
    final s = AppState.of(context), t = s.t, name = t.name(good.bn, good.en);
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        Tap(
          onTap: onTap,
          label: [name, ?price, if (count != null) t.qty(count!)].join(', '),
          selected: count != null,
          color: Colors.white,
          border: count != null ? C.main(s) : C.edge,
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
                decoration: BoxDecoration(color: C.main(s), borderRadius: BorderRadius.circular(16)),
                child: Text(t.qty(count!), style: ts(18, 800, Colors.white, 1.15), textScaler: TextScaler.noScaling),
              ),
            ),
          ),
      ],
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line, required this.onQty, required this.onPrice, required this.onStep});
  final Line line;
  final VoidCallback onQty, onPrice;
  final ValueChanged<int> onStep;
  @override
  Widget build(BuildContext context) {
    final t = AppState.of(context).t, name = t.name(line.bn, line.en);
    Widget step(Widget child, String label, int by) => Padding(
      padding: const EdgeInsets.only(left: 5),
      child: Tap(onTap: () => onStep(by), label: label, color: C.key, radius: 12, height: 46, width: 46, child: child),
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.edge))),
      child: Row(
        children: [
          Pic(line.pic, name, size: 32),
          const SizedBox(width: 5),
          Expanded(
            child: Tap(
              onTap: onQty,
              label: '$name, ${t.qty(line.qty)} ${t.unit(line.unit)}. ${t('পরিমাণ বদলান', 'Change quantity')}',
              align: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(18, 700, null, 1.2)),
                  FittedBox(child: Text('${t.qty(line.qty)} ${t.unit(line.unit)}', style: ts(16, 500, null, 1.2))),
                ],
              ),
            ),
          ),
          step(const Ic('minus'), t('কমান', 'Less'), -1000),
          step(const Ic('plus'), t('বাড়ান', 'More'), 1000),
          if (line.unit != Unit.pc) step(Text('+½', style: ts(18, 800)), t('আধা যোগ', 'Add half'), 500),
          const SizedBox(width: 5),
          Tap(
            onTap: onPrice,
            label: '${t.taka(line.total)}. ${t('দাম বদলান', 'Change price')}',
            width: 62,
            height: 46,
            radius: 6,
            child: Container(
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF8B6D49), width: 1.5))),
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(t.taka(line.total), style: ts(18, 800))),
            ),
          ),
        ],
      ),
    );
  }
}

/// One question that covers paid, part-paid and unpaid sales.
class PaidScreen extends StatefulWidget {
  const PaidScreen(this.customer, this.basket, {super.key, this.old});
  final String customer;
  final Basket basket;
  final Entry? old;
  @override
  State<PaidScreen> createState() => _PaidState();
}

class _PaidState extends State<PaidScreen> {
  bool _untouched = true;

  Future<void> _write(int total, int paid) async {
    final s = AppState.read(context), b = widget.basket, old = widget.old;
    if (old != null) {
      s.changeEntry(old.edit(lines: List.of(b.lines), paid: paid, at: s.ms));
      Navigator.popUntil(context, ModalRoute.withName(KhataScreen.route));
      return;
    }
    await writeNew(context, s.newGoods(widget.customer, b.lines, paid));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, b = widget.basket, c = s.customer(widget.customer);
    final total = sumLines(b.lines), paid = b.paidOf(total), left = total - paid;
    final ready = b.paid != null && (b.paid != Paid.some || paid > 0);
    return Sheet(
      top: TopBar(t('টাকা দিয়েছে?', 'Did they pay?'), face: c.face),
      foot: SumFoot(
        label: t('বাকি থাকল', 'Left to pay'),
        sum: b.paid == null ? '—' : t.taka(left),
        color: b.paid == null ? null : C.money(left),
        button: MainButton(
          icon: 'tick',
          text: widget.old == null ? t('খাতায় লিখুন', 'Write it') : t('ঠিক করে রাখুন', 'Save change'),
          onTap: ready ? () => _write(total, paid) : null,
        ),
      ),
      children: [
        Column(
          children: [
            Text(t('মোট দাম', 'Total price')),
            FittedBox(fit: BoxFit.scaleDown, child: Text(t.taka(total), style: ts(44, 800, null, 1.15))),
          ],
        ),
        Row(
          children: [
            for (final (i, (v, icon, text, sub, color)) in [
              (Paid.nothing, 'ban', t('দেয়নি', 'Not now'), t('সব বাকি', 'All on due'), C.red),
              (Paid.some, 'half', t('কিছু দিল', 'Paid some'), t('কিছু বাকি', 'Some on due'), C.amber),
              (Paid.all, 'full', t('সব দিল', 'Paid all'), t('বাকি নেই', 'No due'), C.green),
            ].indexed) ...[
              if (i > 0) const SizedBox(width: 9),
              Expanded(
                child: Tap(
                  onTap: () => setState(() {
                    b.paid = v;
                    _untouched = true;
                  }),
                  selected: b.paid == v,
                  color: b.paid == v ? color : Colors.white,
                  border: color,
                  ink: b.paid == v ? Colors.white : color,
                  radius: 16,
                  height: 118,
                  pad: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Ic(icon, size: 38, color: b.paid == v ? Colors.white : color),
                      FittedBox(child: Text(text, style: ts(20, 700))),
                      FittedBox(child: Text(sub, style: ts(15))),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        if (b.paid == Paid.some) ...[
          Typed(b.typedPaid, lead: t('কত দিল?', 'How much?'), size: 33),
          Pad(
            onKey: (k) => setState(() {
              b.typedPaid = Pad.next(_untouched && k != 'x' ? '' : b.typedPaid, k);
              _untouched = false;
            }),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 16),
            child: Text(
              switch (b.paid) {
                null => t('একটা বেছে নিন।', 'Choose one.'),
                Paid.all => t('খাতায় পরিশোধ লেখা হবে।', 'The page will say paid.'),
                _ => t('পুরো দাম খাতায় বাকি লেখা হবে।', 'The full price will be written as due.'),
              },
              textAlign: TextAlign.center,
              style: ts(20),
            ),
          ),
      ],
    );
  }
}

/// Money given, or the amount of an earlier due being corrected.
class MoneyScreen extends StatefulWidget {
  const MoneyScreen(this.customer, {super.key, this.old});
  final String customer;
  final Entry? old;
  @override
  State<MoneyScreen> createState() => _MoneyState();
}

class _MoneyState extends State<MoneyScreen> {
  late String _typed = widget.old == null ? '' : '${widget.old!.amount ~/ 100}';
  late Method _method = widget.old?.method ?? Method.cash;
  bool _untouched = true;

  Future<void> _write(int amount) async {
    final s = AppState.read(context), old = widget.old;
    if (old != null) {
      s.changeEntry(old.edit(amount: amount, method: _method, at: s.ms));
      Navigator.popUntil(context, ModalRoute.withName(KhataScreen.route));
      return;
    }
    await writeNew(context, s.newMoney(widget.customer, amount, _method));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, c = s.customer(widget.customer), old = widget.old;
    final opening = old?.kind == Kind.opening, before = s.due(c.id) - (old?.left ?? 0);
    final amount = poisha(_typed), after = opening ? before + amount : before - amount;
    return Sheet(
      top: TopBar(
        old == null ? t('${c.name} কত টাকা দিল?', '${c.name} gave how much?') : t('টাকা ঠিক করুন', 'Correct the amount'),
        face: c.face,
      ),
      foot: SumFoot(
        label: after < 0 ? t('জমা থাকবে', 'Kept as advance') : t('এরপর বাকি', 'Due after this'),
        sum: t.taka(after),
        color: C.money(after),
        button: MainButton(
          icon: 'tick',
          text: old == null ? t('খাতায় লিখুন', 'Write it') : t('ঠিক করে রাখুন', 'Save change'),
          onTap: amount > 0 ? () => _write(amount) : null,
        ),
      ),
      children: [
        Typed(_typed),
        if (!opening)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, value) in [
                if (before > 0) (t('পুরো বাকি ${t.taka(before)}', 'Full due ${t.taka(before)}'), before ~/ 100),
                (t.taka(10000), 100),
                (t.taka(50000), 500),
              ])
                Tap(
                  onTap: () => setState(() {
                    _typed = '$value';
                    _untouched = true;
                  }),
                  color: C.sand,
                  radius: 24,
                  pad: const EdgeInsets.symmetric(horizontal: 15),
                  child: Text(label, style: ts(18, 700)),
                ),
            ],
          ),
        Pad(
          onKey: (k) => setState(() {
            _typed = Pad.next(_untouched && k != 'x' ? '' : _typed, k);
            _untouched = false;
          }),
        ),
        if (!opening)
          Row(
            children: [
              for (final (i, (m, color, sign)) in const [
                (Method.cash, C.green, ''),
                (Method.bkash, Color(0xFFC2185B), 'b'),
                (Method.nagad, Color(0xFFC4480C), 'N'),
                (Method.bank, Color(0xFF24528F), ''),
              ].indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Tap(
                    onTap: () => setState(() => _method = m),
                    selected: _method == m,
                    color: _method == m ? const Color(0xFFE7F3E6) : Colors.white,
                    border: _method == m ? C.green : C.edge,
                    height: 78,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                          child: sign.isEmpty
                              ? Ic(m == Method.cash ? 'cash' : 'bank', color: Colors.white)
                              : Text(sign, style: ts(21, 800, Colors.white, 1.1), textScaler: TextScaler.noScaling),
                        ),
                        const SizedBox(height: 3),
                        FittedBox(child: Text(t.method(m), style: ts(15, 700))),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

/// Writes a new page, asking once if it looks like a slip of the finger.
Future<void> writeNew(BuildContext context, Entry e) async {
  final s = AppState.read(context), t = s.t, odd = doubt(e, s.pages(e.customer));
  if (odd != null) {
    final ok = await sure(
      context,
      odd == Doubt.tooBig ? '${t.taka(e.total)}?' : t('একই লেখা আবার?', 'The same entry again?'),
      more: odd == Doubt.tooBig
          ? t('এটা অন্য দিনের চেয়ে অনেক বেশি।', 'This is much more than usual.')
          : t('এইমাত্র ${t.taka(e.total)} লেখা হয়েছে।', '${t.taka(e.total)} was written just now.'),
      yes: t('হ্যাঁ, লিখুন', 'Yes, write it'),
      no: t('না, ফিরে যাই', 'No, go back'),
    );
    if (!ok) return;
  }
  if (!context.mounted) return;
  Navigator.popUntil(context, ModalRoute.withName(KhataScreen.route));
  s.addEntry(e);
}
