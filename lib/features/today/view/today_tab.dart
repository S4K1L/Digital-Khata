import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/customer_repository.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/repositories/journal.dart';
import '../../khata/view/remind_screen.dart';
import '../view_model/today_bloc.dart';

class TodayTab extends StatelessWidget {
  const TodayTab({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => TodayBloc(c.read<CustomerRepository>(), c.read<EntryRepository>(), c.read<Journal>()),
      child: BlocBuilder<TodayBloc, TodayState>(builder: _screen),
    );
  }

  Widget _screen(BuildContext context, TodayState state) {
    final t = context.t, sums = state.sums, slow = state.slow;
    Widget figure(String icon, String label, int value, [Color? color]) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color ?? C.edge),
      ),
      child: DefaultTextStyle.merge(
        style: ts(18, 700, color == null ? C.ink : Colors.white),
        child: Row(
          children: [
            Ic(icon, size: 30, color: color == null ? C.ink : Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(label)),
            const SizedBox(width: 8),
            Text(t.taka(value), style: ts(30, 800, null, 1.2)),
          ],
        ),
      ),
    );
    return Sheet(
      top: TopBar(t('আজকের হিসাব', 'Today'), back: false, end: Text(t.day(state.date), style: ts(17))),
      gap: 9,
      children: [
        figure('cash', t('হাতে টাকা পেলেন', 'Money you got'), sums.got, C.green),
        figure('bag', t('বাকি গেল', 'Went on due'), sums.onDue, C.red),
        figure('sum', t('মোট বিক্রি', 'Total sold'), sums.sold),
        const SizedBox(height: 2),
        Text(t('অনেক দিন টাকা দেয়নি', 'Not paid for a long time'), style: ts(19, 700)),
        if (slow.isEmpty) Text(t('কেউ নেই। সবাই এক সপ্তাহের মধ্যে দিয়েছে।', 'Nobody. Everyone has paid within a week.')),
        for (final SlowPayer(customer: c, :due, :lastPaid) in slow)
          Tap(
            onTap: () => push(context, RemindScreen(c.id)),
            color: Colors.white,
            border: C.edge,
            height: 66,
            pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Row(
              children: [
                Face(c.face, size: 44),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(19, 700)),
                      Text(
                        lastPaid == null
                            ? t('এখনো টাকা দেয়নি', 'Has not paid yet')
                            : t('শেষ দিয়েছে ${t.day(lastPaid)}', 'Last paid ${t.day(lastPaid)}'),
                        style: ts(16),
                      ),
                    ],
                  ),
                ),
                Text(t.taka(due), style: ts(21, 800, C.red)),
                const SizedBox(width: 8),
                const Ic('msg'),
              ],
            ),
          ),
      ],
    );
  }
}
