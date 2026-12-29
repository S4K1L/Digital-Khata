import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../khata/view/khata_scope.dart';
import '../../khata/view/khata_screen.dart';
import '../view_model/money_cubit.dart';
import 'write_new.dart';

/// Money given, or the amount of an earlier due being corrected.
class MoneyScreen extends StatelessWidget {
  const MoneyScreen(this.customer, {super.key, this.old});
  final String customer;
  final Entry? old;

  Future<void> _write(BuildContext context) async {
    final money = context.read<MoneyCubit>(), e = money.draft();
    if (old != null) {
      money.save(e);
      Navigator.popUntil(context, ModalRoute.withName(KhataScreen.route));
      return;
    }
    await writeNew(context, e, money.doubtOf(e), () => money.save(e));
  }

  @override
  Widget build(BuildContext context) => KhataScope(
    customer,
    builder: (_, khata) => BlocProvider(
      create: (c) => MoneyCubit(customer, c.read<EntryRepository>(), old: old),
      child: BlocBuilder<MoneyCubit, MoneyState>(builder: (context, state) => _screen(context, khata.customer!, state)),
    ),
  );

  Widget _screen(BuildContext context, Customer c, MoneyState state) {
    final t = context.t, money = context.read<MoneyCubit>();
    final opening = money.opening, before = money.before, amount = state.amount, after = money.after;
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
          onTap: amount > 0 ? () => _write(context) : null,
        ),
      ),
      children: [
        Typed(state.typed),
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
                  onTap: () => money.quick(value),
                  color: C.sand,
                  radius: 24,
                  pad: const EdgeInsets.symmetric(horizontal: 15),
                  child: Text(label, style: ts(18, 700)),
                ),
            ],
          ),
        Pad(
          onKey: (k) => money.key(k, Pad.next),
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
                    onTap: () => money.choose(m),
                    selected: state.method == m,
                    color: state.method == m ? const Color(0xFFE7F3E6) : Colors.white,
                    border: state.method == m ? C.green : C.edge,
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
