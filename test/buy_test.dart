import 'package:digital_khata/data/models/models.dart';
import 'package:digital_khata/data/services/local_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  test('the list is kept on the phone, costed, and can be taken back', () {
    final store = Store.memory(), s = TestShop(store, now: () => clock);
    s.saveWant(name: ' Rice ', unit: Unit.kg, qty: 2500, cost: 15000);
    s.saveWant(name: 'Matches', unit: Unit.pc, qty: 10000, cost: 0);
    expect(s.wants.map((w) => w.name), containsAll(['Rice', 'Matches']));
    expect(s.toBuyCost, 15000);
    expect(store.unsent().where((d) => d.kind == Doc.wants), hasLength(2));

    s.tickWant(s.wants.firstWhere((w) => w.name == 'Rice'));
    expect(s.toBuyCost, 0);
    expect(TestShop(store, now: () => clock).bought.single.name, 'Rice');

    s.removeWants(s.bought);
    expect(s.wants.single.name, 'Matches');
    s.undo();
    expect(s.wants, hasLength(2));
  });

  test('a new product bought with a selling price joins the product list', () {
    final s = TestShop(Store.memory(), now: () => clock)..begin('Shop');
    s.saveWant(name: 'Biscuit', unit: Unit.pc, qty: 24000, cost: 19200, sell: 1000);
    expect((s.goodNamed('Biscuit')!.price, s.goodNamed('Biscuit')!.unit), (1000, Unit.pc));
    s.saveWant(name: 'Candle', unit: Unit.pc, qty: 1000, cost: 500);
    expect(s.goodNamed('Candle'), isNull, reason: 'nothing to sell it for yet');
  });

  test('an item written with the price of one unit still has its total', () {
    final w = Want.fromJson('w', {'name': 'Rice', 'qty': 2500, 'price': 6000});
    expect((w.cost, w.each), (15000, 6000));
  });

  testWidgets('adding, ticking and clearing an item', (tester) async {
    final s = sampleShop(bangla: false);
    await tester.open(s);
    await tester.go('To buy');
    await tester.go('Add item');
    await tester.go('Save');
    expect(find.text('Write the product name first'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Ric');
    await tester.pump();
    await tester.go('Rice');
    await tester.go('Quantity');
    await tester.type('25');
    await tester.go('Done');
    await tester.go('Total price');
    await tester.type('1500');
    await tester.go('Done');
    expect(find.text('৳60 per kg'), findsOneWidget);
    await tester.go('Selling price');
    await tester.type('75');
    await tester.go('Done');
    expect(find.text('Profit ৳15 per kg'), findsOneWidget);
    await tester.go('Save');
    expect(find.text('Selling price saved in My goods'), findsOneWidget);
    expect(s.goodNamed('Rice')!.price, 7500, reason: 'sales use it');
    expect(s.goodNamed('চাল')!.price, 7500, reason: 'both names still find it');
    final w = s.wants.single;
    expect((w.name, w.unit, w.qty, w.cost, w.pic), ('Rice', Unit.kg, 25000, 150000, 'rice'));
    expect(find.text('৳1,500'), findsWidgets);
    await tester.go(find.bySemanticsLabel('Rice, 25 kg · ৳60/kg, ৳1,500, Sell ৳75, to buy'));
    expect(s.toBuy, isEmpty);

    // A second press asks first.
    final bought = find.bySemanticsLabel('Rice, 25 kg · ৳60/kg, ৳1,500, Sell ৳75, bought');
    await tester.go(bought);
    expect(find.text('Do you want to unmark Rice?'), findsOneWidget);
    await tester.go('No, keep it');
    expect(s.bought, hasLength(1));
    await tester.go(bought);
    await tester.go('Yes, unmark it');
    expect(s.toBuy, hasLength(1));

    await tester.go(find.bySemanticsLabel('Edit Rice'));
    expect(find.text('Edit item'), findsOneWidget);
    await tester.go('Save');
    await tester.go(find.bySemanticsLabel('Rice, 25 kg · ৳60/kg, ৳1,500, Sell ৳75, to buy'));
    await tester.go('Clear bought items');
    expect(s.wants, isEmpty);
    expect(s.due(idOf(s, 'Rahim')), 71000);
    await tester.close();
  });
}
