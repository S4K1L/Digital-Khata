import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';

/// The total due, its colour and word, and the button that reads it aloud.
class DueBar extends StatelessWidget {
  const DueBar({super.key, required this.customer, required this.due});
  final Customer customer;
  final int due;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 3, 6, 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.edge),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: C.ink),
        child: Row(
          children: [
            Text(due < 0 ? t('জমা আছে', 'Advance') : t('মোট বাকি', 'Total due'), style: ts(18, 700)),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(t.taka(due), key: const Key('due'), style: ts(32, 800, C.money(due), 1.2)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            RoundIcon(
              'say',
              label: t('শুনুন', 'Listen'),
              size: 48,
              color: const Color(0xFFE8D3A5),
              onTap: () => sayAloud(context, t.spoken(customer.name, due)),
            ),
          ],
        ),
      ),
    );
  }
}
