import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/goods_repository.dart';
import '../../../data/repositories/journal.dart';
import '../../../data/repositories/want_repository.dart';
import '../view_model/buy_bloc.dart';

/// A new item for the list, or changes to one.
class WantForm extends StatefulWidget {
  const WantForm({super.key, this.old});
  final Want? old;
  @override
  State<WantForm> createState() => _WantFormState();
}

class _WantFormState extends State<WantForm> {
  late final BuyBloc _buy;
  late final _name = TextEditingController(text: widget.old?.name);
  late Unit _unit = widget.old?.unit ?? Unit.pc;
  late int _qty = widget.old?.qty ?? 1000;
  late int _cost = widget.old?.cost ?? 0;

  /// The selling price typed here. Until then the product's own price is shown.
  int? _sell;

  @override
  void initState() {
    super.initState();
    _buy = BuyBloc(context.read<WantRepository>(), context.read<GoodsRepository>(), context.read<Journal>());
  }

  @override
  void dispose() {
    _name.dispose();
    _buy.close();
    super.dispose();
  }

  /// A product the shop already sells brings its own unit.
  void _named(String v) => setState(() => _unit = _buy.goodNamed(v)?.unit ?? _unit);

  void _save() {
    final t = context.readT;
    if (_name.text.trim().isEmpty) return context.notices.warn(t('আগে মালের নাম লিখুন', 'Write the product name first'));
    _buy.add(WantSaved(old: widget.old, name: _name.text, unit: _unit, qty: _qty, cost: _cost, sell: _sell ?? 0));
    Navigator.pop(context);
  }

  Future<void> _askQty() async {
    final t = context.readT;
    final v = await askNumber(
      context,
      title: t('কতটা লাগবে?', 'How much is needed?'),
      start: const Words(false).qty(_qty),
      unit: t.unit(_unit),
    );
    if (v != null && milli(v) > 0 && mounted) setState(() => _qty = milli(v));
  }

  Future<int?> _askTaka(String title, int current) async {
    final v = await askNumber(context, title: title, start: current == 0 ? '' : '${current ~/ 100}');
    return v == null || !mounted ? null : poisha(v);
  }

  Future<void> _askCost() async {
    final v = await _askTaka(context.readT('মোট কত দাম?', 'What is the total price?'), _cost);
    if (v != null) setState(() => _cost = v);
  }

  Future<void> _askSell(int now) async {
    final v = await _askTaka(context.readT.priceOfOne(_unit), now);
    if (v != null) setState(() => _sell = v);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t, old = widget.old, typed = _name.text.trim();
    final matches = _buy.goodNamed(typed) != null
        ? const <Good>[]
        : _buy.state.selling.where((g) => g.matches(typed)).take(6).toList();
    final sell = _sell ?? _buy.sellingPrice(typed, _unit);
    final each = _qty <= 0 ? 0 : (_cost * 1000 / _qty).round(), gain = sell - each;
    final per = t.unit(_unit);
    return Sheet(
      top: TopBar(old == null ? t('কিনতে হবে', 'Add to the list') : t('তালিকার মাল ঠিক করুন', 'Edit item')),
      foot: MainButton(icon: 'tick', text: t('রাখুন', 'Save'), onTap: _save),
      children: [
        Field(
          label: t('মালের নাম', 'Product name'),
          controller: _name,
          onChanged: _named,
          onMic: () => fillByVoice(context, _name, _named),
        ),
        if (matches.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in matches)
                Tap(
                  onTap: () {
                    _name.text = t.name(g.bn, g.en);
                    _named(_name.text);
                  },
                  color: Colors.white,
                  border: C.edge,
                  pad: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(t.name(g.bn, g.en), style: ts(18, 700, C.ink)),
                ),
            ],
          ),
        Choices(of: [for (final u in Unit.values) (u, t.unit(u))], value: _unit, onPick: (u) => setState(() => _unit = u)),
        RowButton(
          icon: 'bag',
          text: t('পরিমাণ', 'Quantity'),
          end: Text('${t.qty(_qty)} ${t.unit(_unit)}', style: ts(22, 800)),
          onTap: _askQty,
        ),
        RowButton(
          icon: 'cash',
          text: t('মোট দাম', 'Total price'),
          sub: each == 0 ? t('পুরোটা কিনতে যা লাগে', 'What you pay for all of it') : t('প্রতি $per ${t.taka(each)}', '${t.taka(each)} per $per'),
          end: Text(_cost == 0 ? t('দাম দিন', 'Set price') : t.taka(_cost), style: ts(22, 800)),
          onTap: _askCost,
        ),
        RowButton(
          icon: 'sum',
          text: t('বিক্রির দাম', 'Selling price'),
          sub: sell == 0 || each == 0
              ? t('প্রতি $per, বাকি লিখতে এই দাম বসবে', 'Per $per, used when you sell it')
              : gain >= 0
              ? t('প্রতি $per লাভ ${t.taka(gain)}', 'Profit ${t.taka(gain)} per $per')
              : t('প্রতি $per লোকসান ${t.taka(gain)}', 'Loss ${t.taka(gain)} per $per'),
          end: Text(sell == 0 ? t('দাম দিন', 'Set price') : t.taka(sell), style: ts(22, 800)),
          onTap: () => _askSell(sell),
        ),
        if (old != null)
          Tap(
            onTap: () {
              Navigator.pop(context);
              _buy.add(WantsRemoved([old]));
            },
            ink: C.brown,
            child: Text(t('তালিকা থেকে সরান', 'Remove from the list')),
          ),
      ],
    );
  }
}
