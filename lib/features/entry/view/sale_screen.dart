import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/repositories/goods_repository.dart';
import '../../../data/repositories/journal.dart';
import '../../goods/view/good_form.dart';
import '../../goods/view/widgets/good_tile.dart';
import '../../khata/view/khata_scope.dart';
import '../view_model/sale_cubit.dart';
import 'paid_screen.dart';

/// What was taken: press pictures, or type name, quantity and price.
class SaleScreen extends StatelessWidget {
  const SaleScreen(this.customer, {super.key, this.old});
  final String customer;
  final Entry? old;
  @override
  Widget build(BuildContext context) => KhataScope(
    customer,
    builder: (_, khata) => BlocProvider(
      create: (c) => SaleCubit(customer, c.read<EntryRepository>(), c.read<GoodsRepository>(), c.read<Journal>(), old: old),
      child: _SaleView(khata.customer!, old: old),
    ),
  );
}

class _SaleView extends StatefulWidget {
  const _SaleView(this.customer, {this.old});
  final Customer customer;
  final Entry? old;
  @override
  State<_SaleView> createState() => _SaleViewState();
}

class _SaleViewState extends State<_SaleView> {
  late final _cubit = context.read<SaleCubit>();
  late final _name = TextEditingController(text: _cubit.state.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _add(Good g) async {
    if (_cubit.pick(g)) await _price(0);
  }

  Future<void> _price(int i) async {
    final t = context.readT, l = _cubit.state.lines[i];
    final v = await askNumber(
      context,
      title: '${t.name(l.bn, l.en)}: ${t.priceOfOne(l.unit)}',
      start: l.price == 0 ? '' : '${l.price ~/ 100}',
    );
    if (v != null && mounted) _cubit.setPrice(i, poisha(v));
  }

  Future<void> _qty(int i) async {
    final t = context.readT, l = _cubit.state.lines[i];
    final v = await askNumber(
      context,
      title: t('${t.name(l.bn, l.en)} কত ${t.unit(l.unit)}?', 'How many ${t.unit(l.unit)} of ${t.name(l.bn, l.en)}?'),
      start: const Words(false).qty(l.qty),
      unit: t.unit(l.unit),
    );
    if (v != null && milli(v) > 0 && mounted) _cubit.setQty(i, milli(v));
  }

  Future<void> _newGood() async {
    final g = await push<Good>(context, const GoodForm());
    if (g == null || !mounted) return;
    _cubit.showLastPage();
    await _add(g);
  }

  void _next() {
    _cubit.keep();
    final unpriced = _cubit.state.lines.indexWhere((l) => l.price == 0);
    if (unpriced >= 0) {
      _price(unpriced);
      return;
    }
    push(context, PaidScreen(widget.customer.id, _cubit, old: widget.old));
  }

  List<Widget> _rows(SaleState state) => [
    for (var i = 0; i < state.lines.length; i++)
      _LineRow(line: state.lines[i], onQty: () => _qty(i), onPrice: () => _price(i), onStep: (by) => _cubit.step(i, by)),
  ];

  @override
  Widget build(BuildContext context) => BlocListener<SaleCubit, SaleState>(
    // The text box follows when the app itself changes the name.
    listenWhen: (a, b) => a.nameSet != b.nameSet,
    listener: (_, state) => _name.text = state.name,
    child: BlocBuilder<SaleCubit, SaleState>(builder: _screen),
  );

  Widget _screen(BuildContext context, SaleState state) {
    final t = context.t, c = widget.customer, total = state.total;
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
          onTap: total > 0 || state.lines.isNotEmpty ? _next : null,
        ),
      ),
      children: [
        Choices(
          of: [(false, t('ছবি দেখে', 'Pick pictures')), (true, t('নাম-দাম লিখে', 'Type name, price'))],
          value: state.typing,
          onPick: _cubit.setTyping,
        ),
        if (state.typing) ..._typed(state) else ..._pictures(state),
      ],
    );
  }

  List<Widget> _pictures(SaleState state) {
    const perPage = SaleCubit.perPage;
    final t = context.readT, all = state.selling, pages = (all.length / perPage).ceil().clamp(1, 999);
    final at = state.page.clamp(0, pages - 1);
    final tiles = [
      for (final g in all.skip(at * perPage).take(perPage))
        GoodTile(g, count: state.lines.where((l) => l.good == g.id).firstOrNull?.qty, onTap: () => _add(g)),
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
              onTap: at > 0 ? () => _cubit.showPage(at - 1) : null,
              ink: C.brown,
              width: 112,
              child: IconText('back', t('আগের', 'Before'), size: 18),
            ),
            Expanded(child: Text('${t.digits(at + 1)}/${t.digits(pages)}', textAlign: TextAlign.center, style: ts(18, 700))),
            Tap(
              onTap: at < pages - 1 ? () => _cubit.showPage(at + 1) : null,
              ink: C.brown,
              width: 112,
              child: IconText('fwd', t('আরও মাল', 'More goods'), after: true, size: 18),
            ),
          ],
        ),
      if (state.lines.isEmpty)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            t('মালের ছবিতে চাপ দিন। দুইবার চাপ দিলে দুইটা।', 'Press a picture. Press twice for two.'),
            textAlign: TextAlign.center,
            style: ts(19),
          ),
        )
      else
        Column(children: _rows(state)),
    ];
  }

  List<Widget> _typed(SaleState state) {
    final t = context.readT, shop = context.readShop, n = state.lines.length;
    final known = state.selling.where((g) => g.matches(state.name)).take(8).toList();
    Widget cell(bool qty, String label, String value, [Widget? end]) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: state.onQty == qty ? C.main(shop) : C.field, width: state.onQty == qty ? 3 : 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Tap(
                onTap: () => _cubit.selectField(qty: qty),
                selected: state.onQty == qty,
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
        controller: _name,
        onChanged: _cubit.setName,
        onMic: () => fillByVoice(context, _name, _cubit.setName),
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
                        onTap: () => _cubit.useKnown(g, t.name(g.bn, g.en)),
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
            t.digits(state.qty.isEmpty ? '0' : state.qty),
            Tap(
              onTap: _cubit.nextUnit,
              label: '${t('মাপ বদলান', 'Change unit')}: ${t.unit(state.unit)}',
              color: C.key,
              height: 60,
              width: 58,
              radius: 11,
              child: Text(t.unit(state.unit), style: ts(17, 700)),
            ),
          ),
          const SizedBox(width: 9),
          cell(false, t.priceOfOne(state.unit), '৳${t.group(int.tryParse(state.price) ?? 0)}'),
        ],
      ),
      Pad(
        dot: state.onQty,
        height: 50,
        onKey: (k) => _cubit.key(k, Pad.next),
      ),
      Row(
        children: [
          Expanded(
            child: Tap(
              onTap: n == 0
                  ? null
                  : () => ask<void>(
                      context,
                      (sheet, _) => [
                        Text(t('যা যা লেখা হয়েছে', 'Written so far'), style: ts(22, 700)),
                        BlocBuilder<SaleCubit, SaleState>(
                          bloc: _cubit,
                          builder: (_, now) => Column(mainAxisSize: MainAxisSize.min, spacing: 11, children: _rows(now)),
                        ),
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
              onTap: state.typed == null ? null : _cubit.keepAndType,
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

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line, required this.onQty, required this.onPrice, required this.onStep});
  final Line line;
  final VoidCallback onQty, onPrice;
  final ValueChanged<int> onStep;
  @override
  Widget build(BuildContext context) {
    final t = context.t, name = t.name(line.bn, line.en);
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
