import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../entry/view/money_screen.dart';
import '../../entry/view/sale_screen.dart';
import '../view_model/khata_bloc.dart';

/// Correct, move, cross out or bring back one page.
Future<void> correct(BuildContext context, String id) async {
  final bloc = context.read<KhataBloc>();
  final change = await ask<Entry>(
    context,
    (sheet, _) => [
      BlocBuilder<KhataBloc, KhataState>(
        bloc: bloc,
        builder: (context, state) {
          final t = context.t, e = state.pages.firstWhere((e) => e.id == id);
          Widget step(int by, String icon, String label) => RoundIcon(
            icon,
            label: label,
            color: C.key,
            onTap: by > 0 && e.date.compareTo(state.today) >= 0 ? null : () => bloc.add(EntryDayMoved(id, by)),
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 11,
            children: [
      Text(t('এই লেখা ঠিক করুন', 'Correct this entry'), style: ts(23, 700)),
      if (e.crossed)
        RowButton(
          icon: 'back',
          text: t('কাটা লেখা ফিরিয়ে আনুন', 'Bring this entry back'),
          onTap: () {
            Navigator.pop(sheet);
            bloc.add(EntryCrossed(id, false));
          },
        )
      else ...[
        RowButton(
          icon: 'pen',
          text: e.kind == Kind.goods
              ? t('মাল, দাম বা টাকা বদলান', 'Change goods, price or money')
              : t('টাকার পরিমাণ বদলান', 'Change the amount'),
          onTap: () => Navigator.pop(sheet, e),
        ),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: C.edge),
          ),
          child: Row(
            children: [
              step(-1, 'back', t('এক দিন আগে', 'One day earlier')),
              Expanded(
                child: Column(
                  children: [
                    Text(t('তারিখ', 'Date'), style: ts(16)),
                    Text(t.day(e.date, today: state.today), style: ts(19, 700)),
                  ],
                ),
              ),
              step(1, 'fwd', t('এক দিন পরে', 'One day later')),
            ],
          ),
        ),
        RowButton(
          icon: 'del',
          ink: C.red,
          text: t('পুরো লেখা কেটে দিন', 'Cross out the whole entry'),
          onTap: () {
            Navigator.pop(sheet);
            bloc.add(EntryCrossed(id, true));
          },
        ),
      ],
      MainButton(icon: 'tick', text: t('থাক', 'Close'), onTap: () => Navigator.pop(sheet)),
            ],
          );
        },
      ),
    ],
  );
  if (change == null || !context.mounted) return;
  final customer = change.customer;
  await push(context, change.kind == Kind.goods ? SaleScreen(customer, old: change) : MoneyScreen(customer, old: change));
}
