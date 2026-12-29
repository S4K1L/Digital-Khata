import 'package:digital_khata/core/widgets/widgets.dart';
import 'package:digital_khata/features/customer/view/customer_form.dart';
import 'package:digital_khata/features/entry/view/money_screen.dart';
import 'package:digital_khata/features/entry/view/paid_screen.dart';
import 'package:digital_khata/features/entry/view/sale_screen.dart';
import 'package:digital_khata/features/entry/view_model/sale_cubit.dart';
import 'package:digital_khata/features/goods/view/good_form.dart';
import 'package:digital_khata/features/goods/view/goods_screen.dart';
import 'package:digital_khata/features/khata/view/khata_screen.dart';
import 'package:digital_khata/features/khata/view/list_screen.dart';
import 'package:digital_khata/features/khata/view/remind_screen.dart';
import 'package:digital_khata/features/khata/view/statement_screen.dart';
import 'package:digital_khata/features/settings/view/safe_screen.dart';
import 'package:digital_khata/features/settings/view/shop_form.dart';
import 'package:digital_khata/features/to_buy/view/want_form.dart';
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
      s.saveWant(name: bangla ? 'চাল' : 'Rice', unit: Unit.kg, qty: 50000, cost: 310000, sell: 7000);
      s.saveWant(name: bangla ? 'সরিষার তেল বড় বোতল' : 'Mustard oil, large bottle', unit: Unit.l, qty: 12500, cost: 0);
      s.saveWant(name: bangla ? 'ডিম' : 'Eggs', unit: Unit.pc, qty: 120000, cost: 144000, sell: 1500);
      s.tickWant(s.wants.last);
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
      final book = SaleCubit(id, s.app.entries, s.app.goods, s.app.journal);
      for (final l in s.pages(id).last.lines.reversed) {
        book.pick(s.goods.firstWhere((g) => g.id == l.good));
        book.setQty(0, l.qty);
      }
      book.choosePaid(Paid.some);
      addTearDown(book.close);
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
      await show('want-new', const WantForm());
      await show('want-edit', WantForm(old: s.wants.first));
      await tester.go(t('কিনতে হবে', 'To buy'));
      await tester.look('$label-buy');
      expect(tester.takeException(), isNull);
      await tester.go(t('আজকের হিসাব', 'Today'));
      await tester.look('$label-today');
      await tester.go(t('সেটিংস', 'Settings'));
      await tester.look('$label-settings');
      expect(tester.takeException(), isNull);
      await tester.close();
    });
  }
}
