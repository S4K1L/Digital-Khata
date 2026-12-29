import 'package:digital_khata/ui/forms.dart';
import 'package:digital_khata/ui/khata.dart';
import 'package:digital_khata/ui/more.dart';
import 'package:digital_khata/ui/parts.dart';
import 'package:digital_khata/ui/write.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Opens every screen. Flutter fails the test if anything does not fit.
void main() {
  setUpAll(loadFonts);

  for (final (label, bangla, size, text) in [
    ('bn', true, const Size(360, 740), 1.0),
    ('en', false, const Size(360, 740), 1.0),
    ('bn-small', true, const Size(320, 568), 1.0),
    ('bn-large-text', true, const Size(360, 640), 1.3),
    ('en-large-text', false, const Size(360, 640), 1.3),
    ('bn-tablet', true, const Size(800, 1100), 1.0),
  ]) {
    testWidgets('every screen fits: $label', (tester) async {
      final s = sampleShop(bangla: bangla), t = s.t, id = idOf(s, bangla ? 'রহিম' : 'Rahim');
      await tester.open(s, size: size, text: text);
      Future<void> show(String name, Widget screen, [Future<void> Function()? then]) async {
        final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
        push(nav.context, screen);
        await tester.settle();
        await then?.call();
        expect(tester.takeException(), isNull, reason: '$label $name');
        await tester.look('$label-$name');
        nav.popUntil((r) => r.isFirst);
        await tester.settle();
      }

      expect(tester.takeException(), isNull);
      await tester.look('$label-shelf');
      final book = Basket()..lines.addAll(s.pages(id).last.lines);
      book.paid = Paid.some;
      await show('khata', KhataScreen(id));
      await show('money-page', KhataScreen(id, page: s.pages(id)[1].id));
      await show('fix', KhataScreen(id), () => tester.go(t('ঠিক করুন', 'Edit')));
      await show('sale', SaleScreen(id), () async {
        await tester.go(t('চাল', 'Rice'));
        await tester.go(t('ডাল', 'Lentils'));
      });
      await show('typed', SaleScreen(id), () => tester.go(t('নাম-দাম লিখে', 'Type name, price')));
      await show('paid', PaidScreen(id, book));
      await show('money', MoneyScreen(id));
      await show('list', ListScreen(id));
      await show('statement', StatementScreen(id));
      await show('remind', RemindScreen(id));
      await show('newc', const CustomerForm());
      await show('editc', CustomerForm(old: s.customer(id)));
      await show('goods', const GoodsScreen());
      await show('good', GoodForm(old: s.goods.first));
      await show('shop', const ShopForm());
      await show('safe', const SafeScreen());
      await tester.go(t('আজকের হিসাব', 'Today'));
      await tester.look('$label-today');
      await tester.go(t('সেটিংস', 'Settings'));
      await tester.look('$label-settings');
      expect(tester.takeException(), isNull);
      await tester.close();
    });
  }
}
