import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/goods_repository.dart';
import '../../../data/repositories/journal.dart';
import '../../../data/repositories/want_repository.dart';
import '../view_model/buy_bloc.dart';
import 'want_form.dart';

/// What the shop needs to buy, written on ruled paper like a customer's khata.
class BuyTab extends StatelessWidget {
  const BuyTab({super.key});

  static const _corners = BorderRadius.horizontal(left: Radius.circular(4), right: Radius.circular(8));

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => BuyBloc(c.read<WantRepository>(), c.read<GoodsRepository>(), c.read<Journal>()),
      child: BlocBuilder<BuyBloc, BuyState>(builder: _screen),
    );
  }

  Widget _screen(BuildContext context, BuyState state) {
    final t = context.t, need = state.need, got = state.bought;
    return Wood(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 58),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Ic('cart', size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(header: true, child: Text(t('কিনতে হবে', 'To buy'), style: ts(21, 700))),
                    ),
                    Text(t.day(state.today), style: ts(17)),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(10, 2, 18, 10),
                decoration: const BoxDecoration(
                  color: Color(0xFFE9DCBD),
                  borderRadius: _corners,
                  boxShadow: [
                    BoxShadow(color: Color(0x88000000), offset: Offset(0, 14), blurRadius: 16),
                    BoxShadow(color: Color(0xFFB9A67F), offset: Offset(7, 6)),
                    BoxShadow(color: Color(0xFFF1E6CB), offset: Offset(5, 4)),
                    BoxShadow(color: Color(0xFFCDBB92), offset: Offset(3, 2)),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: _corners,
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
                        // The paper scrolls with the writing, so words stay on their lines.
                        child: CustomPaint(
                          painter: const PaperPainter(),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(42, ruleStart, 12, ruleGap),
                            child: DefaultTextStyle.merge(
                              style: const TextStyle(color: C.blueInk),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  OnLine(
                                    align: Alignment.bottomRight,
                                    child: Text('${t.digits(need.length)} ${t('টি মাল', 'to buy')}', style: ts(16, 500, C.greyInk)),
                                  ),
                                  if (state.empty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: ruleGap),
                                      // Each line of this message is exactly one ruled line high.
                                      child: Text(
                                        t('তালিকা খালি। যে মাল আনতে হবে তা যোগ করুন।', 'The list is empty. Add the goods you need to bring in.'),
                                        textScaler: TextScaler.noScaling,
                                        style: ts(20, 600, C.blueInk, ruleGap / 20),
                                      ),
                                    ),
                                  for (final (i, w) in need.indexed) Numbered(i + 1, child: _WantRow(w, sell: state.sells[w.id] ?? 0)),
                                  if (got.isNotEmpty) ...[
                                    OnLine(child: Text(t('কেনা হয়েছে', 'Bought'), style: ts(20, 800, C.green))),
                                    for (final (i, w) in got.indexed) Numbered(i + 1, child: _WantRow(w, sell: state.sells[w.id] ?? 0)),
                                    Tap(
                                      onTap: () => context.read<BuyBloc>().add(WantsRemoved(got)),
                                      ink: C.greyInk,
                                      height: ruleGap * 2,
                                      align: Alignment.bottomCenter,
                                      pad: const EdgeInsets.only(bottom: 4),
                                      child: IconText('del', t('কেনা মালগুলো সরান', 'Clear bought items'), size: 17, weight: 600, iconSize: 22),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
              constraints: const BoxConstraints(minHeight: 56),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3D6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: C.edge),
              ),
              child: Row(
                children: [
                  Text(t('আনুমানিক খরচ', 'Likely cost'), style: ts(18, 700, C.ink)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(t.taka(state.cost), style: ts(32, 800, C.ink, 1.2)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: Tap(
                  onTap: () => push(context, const WantForm()),
                  color: C.gold,
                  ink: C.goldInk,
                  radius: 18,
                  height: 64,
                  shadow: 5,
                  child: IconText('plus', t('মাল যোগ', 'Add item'), weight: 800, iconSize: 30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One written item, two ruled lines high. A press marks it bought; a second press asks before unmarking.
class _WantRow extends StatelessWidget {
  const _WantRow(this.want, {required this.sell});
  final Want want;

  /// Selling price of one unit, 0 if none is set.
  final int sell;

  Future<void> _press(BuildContext context) async {
    final bloc = context.read<BuyBloc>(), t = context.readT, w = want;
    if (w.bought) {
      final unmark = await sure(
        context,
        t('${w.name}: দাগ তুলবেন?', 'Do you want to unmark ${w.name}?'),
        more: t('তখন এটা আবার কিনতে হবে তালিকায় যাবে।', 'It goes back to the list of things to buy.'),
        yes: t('হ্যাঁ, দাগ তুলুন', 'Yes, unmark it'),
        no: t('না, থাক', 'No, keep it'),
      );
      if (!unmark) return;
    }
    bloc.add(WantTicked(w));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t, w = want;
    final line = TextStyle(
      decoration: w.bought ? TextDecoration.lineThrough : null,
      decorationColor: C.red,
      decorationThickness: 2,
    );
    final bought = '${t.qty(w.qty)} ${t.unit(w.unit)}';
    final each = w.cost == 0 ? '' : ' · ${t.taka(w.each)}/${t.unit(w.unit)}';
    final selling = sell == 0 ? '' : t('বিক্রি ${t.taka(sell)}', 'Sell ${t.taka(sell)}');
    final state = w.bought ? t('কেনা হয়েছে', 'bought') : t('কিনতে হবে', 'to buy');
    final label = [w.name, '$bought$each', if (w.cost > 0) t.taka(w.cost), if (sell > 0) selling, state].join(', ');
    // Two ruled lines: the name and total price, then quantity, cost of one and selling price.
    return SizedBox(
      height: ruleGap * 2,
      child: Row(
        children: [
          Expanded(
            child: Tap(
              onTap: () => _press(context),
              label: label,
              radius: 8,
              height: ruleGap * 2,
              child: Column(
                children: [
                  OnLine(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Small enough to stay between two lines.
                        Pic(w.pic, w.name, size: 28),
                        const SizedBox(width: 6),
                        Expanded(
                          // A long name is written smaller, never cut off.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.bottomLeft,
                            child: Text(w.name, style: hand(t.bangla, 22, C.blueInk).merge(line)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (w.cost > 0) Text(t.taka(w.cost), style: ts(19, 700, C.blueInk).merge(line)),
                      ],
                    ),
                  ),
                  OnLine(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.bottomLeft,
                            child: Text('$bought$each', style: ts(16, 500, C.greyInk).merge(line)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (sell > 0) Text(selling, style: ts(16, 700, C.green).merge(line)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Tap(
            onTap: () => push(context, WantForm(old: w)),
            label: t('${w.name} ঠিক করুন', 'Edit ${w.name}'),
            ink: C.greyInk,
            height: ruleGap * 2,
            width: 40,
            align: Alignment.topCenter,
            pad: const EdgeInsets.only(top: ruleGap - 23),
            child: const Ic('pen', size: 20),
          ),
        ],
      ),
    );
  }
}
