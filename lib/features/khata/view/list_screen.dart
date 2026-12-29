import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../view_model/khata_bloc.dart';
import 'khata_scope.dart';
import 'khata_screen.dart';
import 'statement_screen.dart';
import 'widgets/due_bar.dart';

/// Every page of a khata as a list, newest first.
class ListScreen extends StatelessWidget {
  const ListScreen(this.customer, {super.key});
  final String customer;
  @override
  Widget build(BuildContext context) {
    return KhataScope(customer, builder: _build);
  }

  Widget _build(BuildContext context, KhataState khata) {
    final t = context.t, c = khata.customer!, pages = khata.pages;
    return Scaffold(
      backgroundColor: C.ground,
      body: Column(
        children: [
          TopBar(t('সব লেখা', 'All entries'), face: c.face),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: pages.length,
              separatorBuilder: (_, _) => const SizedBox(height: 9),
              itemBuilder: (context, i) {
                final e = pages[pages.length - 1 - i], money = e.kind == Kind.money;
                final strike = e.crossed ? const TextStyle(decoration: TextDecoration.lineThrough) : const TextStyle();
                final (sum, color) = e.crossed
                    ? (t.taka(e.total), C.quiet)
                    : money
                    ? ('−${t.taka(e.amount)}', C.green)
                    : e.left > 0
                    ? ('+${t.taka(e.left)}', C.red)
                    : (t.taka(e.total), C.green);
                return Tap(
                  onTap: () => Navigator.pushAndRemoveUntil(
                    context,
                    PageRouteBuilder<void>(
                      settings: const RouteSettings(name: KhataScreen.route),
                      transitionDuration: const Duration(milliseconds: 160),
                      pageBuilder: (_, _, _) => KhataScreen(customer, page: e.id),
                    ),
                    (r) => r.isFirst,
                  ),
                  color: Colors.white,
                  border: C.edge,
                  height: 72,
                  pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: money ? C.green : C.red),
                        child: Ic(money ? 'cash' : e.kind == Kind.goods ? 'bag' : 'book', color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              money
                                  ? t('টাকা দিল', 'Gave money')
                                  : e.kind == Kind.goods
                                  ? t('মাল নিল', 'Took goods')
                                  : t('আগের বাকি', 'Earlier due'),
                              style: ts(19, 700).merge(strike),
                            ),
                            Text(
                              '${t.day(e.date, today: khata.today)}${e.crossed ? ' (${t('বাতিল', 'cancelled')})' : ''}',
                              style: ts(16),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (!e.crossed && e.kind == Kind.goods && e.left == 0) const Ic('tick', size: 22, color: C.green),
                      Text(sum, style: ts(21, 800, color).merge(strike)),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 10), child: DueBar(customer: c, due: khata.due)),
          Foot(
            child: SizedBox(
              width: double.infinity,
              child: MainButton(
                icon: 'share',
                text: t('হিসাবের কাগজ', 'Statement'),
                onTap: () => push(context, StatementScreen(customer)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
