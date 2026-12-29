import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../khata/view/khata_scope.dart';
import '../../khata/view/khata_screen.dart';
import '../view_model/sale_cubit.dart';
import 'write_new.dart';

/// One question that covers paid, part-paid and unpaid sales.
class PaidScreen extends StatelessWidget {
  const PaidScreen(this.customer, this.sale, {super.key, this.old});
  final String customer;

  /// The goods just written, carried over from the screen before.
  final SaleCubit sale;
  final Entry? old;

  Future<void> _write(BuildContext context) async {
    final e = sale.draft();
    if (old != null) {
      sale.save(e);
      Navigator.popUntil(context, ModalRoute.withName(KhataScreen.route));
      return;
    }
    await writeNew(context, e, sale.doubtOf(e), () => sale.save(e));
  }

  @override
  Widget build(BuildContext context) => KhataScope(
    customer,
    builder: (_, khata) => BlocBuilder<SaleCubit, SaleState>(bloc: sale, builder: (context, state) => _screen(context, khata.customer!, state)),
  );

  Widget _screen(BuildContext context, Customer c, SaleState b) {
    final t = context.t, total = b.linesTotal, paid = b.paidNow, left = total - paid;
    final ready = b.paid != null && (b.paid != Paid.some || paid > 0);
    return Sheet(
      top: TopBar(t('টাকা দিয়েছে?', 'Did they pay?'), face: c.face),
      foot: SumFoot(
        label: t('বাকি থাকল', 'Left to pay'),
        sum: b.paid == null ? '—' : t.taka(left),
        color: b.paid == null ? null : C.money(left),
        button: MainButton(
          icon: 'tick',
          text: old == null ? t('খাতায় লিখুন', 'Write it') : t('ঠিক করে রাখুন', 'Save change'),
          onTap: ready ? () => _write(context) : null,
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
                  onTap: () => sale.choosePaid(v),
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
          Pad(onKey: (k) => sale.paidKey(k, Pad.next)),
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
