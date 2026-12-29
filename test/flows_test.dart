import 'package:digital_khata/data/models/models.dart';
import 'package:digital_khata/data/services/local_store.dart';
import 'package:digital_khata/features/entry/view/sale_screen.dart';
import 'package:digital_khata/features/khata/view/khata_screen.dart';
import 'package:digital_khata/features/khata/view/widgets/khata_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('first opening: language, shop name, first khata with an earlier due', (tester) async {
    final s = TestShop(Store.memory(), now: () => clock);
    await tester.open(s);
    await tester.look('01-cover');
    await tester.go('English');
    await tester.go('Open the khata');
    await tester.look('02-setup');
    await tester.enterText(find.byType(TextField), 'Mannan Store');
    await tester.go('Done');
    expect(find.text('The shelf is empty'), findsOneWidget);
    await tester.look('03-empty');
    await tester.go('New khata');
    await tester.go('Make khata');
    expect(find.text('Write or say the name first'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Rahim');
    await tester.go('Earlier due on paper');
    await tester.type('450');
    await tester.go('Done');
    await tester.look('04-newc');
    await tester.go('Make khata');
    expect(find.byType(KhataScreen), findsOneWidget);
    expect(find.text('From the paper khata'), findsOneWidget);
    expect(s.due(s.customers.single.id), 45000);
    await tester.look('05-opening');
    await tester.close();
  });

  testWidgets('part-paid goods by pictures, undo, then money that pays it all', (tester) async {
    final s = sampleShop(bangla: false), id = idOf(s, 'Rahim');
    await tester.open(s);
    await tester.go(find.text('Rahim'));
    expect(tester.widget<Text>(find.byKey(const Key('due'))).data, '৳710');
    await tester.go('Took goods');
    await tester.go('Sugar');
    await tester.go(find.bySemanticsLabel(RegExp(r'^Sugar, \d+$')));
    await tester.go('Soap');
    expect(find.text('৳305'), findsWidgets);
    await tester.go('Next');
    await tester.go('Paid some');
    await tester.type('105');
    expect(find.text('৳200'), findsOneWidget);
    await tester.go('Write it');
    expect(s.due(id), 91000);
    expect(find.byType(KhataScreen), findsOneWidget);
    expect(find.text('Page 4/4'), findsOneWidget);
    await tester.go('Undo');
    expect(s.due(id), 71000);
    expect(find.text('Page 3/3'), findsOneWidget);
    await tester.go('Gave money');
    await tester.go('Full due ৳710');
    await tester.go('Write it');
    expect(s.due(id), 0);
    expect(find.text('Page 4/4'), findsOneWidget);
    await tester.close();
  });

  testWidgets('typed goods with name, quantity and price; a new name becomes a product', (tester) async {
    final s = sampleShop(bangla: false), id = idOf(s, 'Zahid Hasan');
    await tester.open(s);
    await tester.go('Zahid Hasan');
    expect(find.text('This khata is still blank.'), findsOneWidget);
    await tester.go('Took goods');
    await tester.go('Type name, price');
    await tester.enterText(find.byType(TextField), 'Potato');
    await tester.pump();
    await tester.type('25');
    await tester.go('How many?');
    await tester.type('2');
    await tester.go('Add another');
    await tester.go('Price of 1 pc');
    await tester.type('30');
    expect(find.text('৳80'), findsOneWidget);
    await tester.go('Next');
    await tester.go('Not now');
    await tester.go('Write it');
    expect(s.due(id), 8000);
    expect(s.goodNamed('potato')!.pic, 'potato');
    expect(s.pages(id).single.lines.length, 2);
    await tester.close();
  });

  testWidgets('correcting, crossing out and bringing back', (tester) async {
    final s = sampleShop(bangla: false), id = idOf(s, 'Rahim');
    await tester.open(s);
    await tester.go('Rahim');
    await tester.go('Edit');
    await tester.go('Change goods, price or money');
    expect(find.byType(SaleScreen), findsOneWidget);
    await tester.go(find.bySemanticsLabel('Less').at(1));
    await tester.go('Next');
    await tester.go('Save change');
    expect(s.due(id), 53000);
    expect(find.text('Corrected'), findsWidgets);
    await tester.go('Edit');
    await tester.go('Cross out the whole entry');
    expect(s.due(id), 25000);
    expect(find.text('CANCELLED'), findsOneWidget);
    await tester.go('Edit');
    await tester.go('Bring this entry back');
    expect(s.due(id), 53000);
    await tester.close();
  });

  testWidgets('pages turn by finger and by button, and fall back when barely moved', (tester) async {
    final s = sampleShop(bangla: false);
    await tester.open(s);
    await tester.go('Rahim');
    String page() => (tester.widgetList<KhataPage>(find.byType(KhataPage)).last.number).toString();
    expect(page(), '3');
    final paper = tester.getCenter(find.byType(KhataPage).last);
    await tester.dragFrom(paper, const Offset(40, 0));
    await tester.settle();
    expect(page(), '3');
    final g = await tester.startGesture(paper);
    for (var i = 0; i < 7; i++) {
      await g.moveBy(const Offset(25, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.look('turn-finger');
    await g.up();
    await tester.settle();
    expect(page(), '2');
    await tester.tap(find.text('Newer'));
    await tester.pump();
    for (var i = 1; i <= 4; i++) {
      await tester.pump(const Duration(milliseconds: 112));
      await tester.look('turn-$i');
    }
    await tester.settle();
    expect(page(), '3');
    await tester.close();
  });

  testWidgets('a repeated payment is questioned before it is written', (tester) async {
    final s = sampleShop(bangla: false), id = idOf(s, 'Rahim');
    s.addEntry(s.newMoney(id, 10000, Method.cash));
    await tester.open(s);
    await tester.go('Rahim');
    await tester.go('Gave money');
    await tester.go('৳100');
    await tester.go('Write it');
    expect(find.text('The same entry again?'), findsOneWidget);
    await tester.go('No, go back');
    expect(s.due(id), 61000);
    await tester.go('Write it');
    await tester.go('Yes, write it');
    expect(s.due(id), 51000);
    await tester.close();
  });

  testWidgets('searching by voice, putting a khata away and finding it again', (tester) async {
    final s = sampleShop();
    await tester.open(s);
    await tester.go(find.bySemanticsLabel('বলে খুঁজুন'));
    expect(find.text('করিম'), findsNothing);
    await tester.go(find.byWidgetPredicate((w) => w is Text && w.data == 'রহিম'));
    final voice = QuietVoice();
    expect(voice.spoken, isEmpty);
    await tester.go(find.bySemanticsLabel(RegExp('নাম বা রং বদলান')));
    await tester.go('খাতা তাক থেকে সরান');
    await tester.go('হ্যাঁ, সরান');
    expect(s.customer(idOf(s, 'রহিম')).hidden, isTrue);
    expect(find.text('ফেরত নিন'), findsOneWidget);
    await tester.go('ফেরত নিন');
    expect(s.customer(idOf(s, 'রহিম')).hidden, isFalse);
    await tester.close();
  });

  testWidgets('products: change price, refuse a used name, stop selling', (tester) async {
    final s = sampleShop(bangla: false);
    await tester.open(s);
    await tester.go('Settings');
    await tester.go('My goods and prices');
    await tester.go(find.bySemanticsLabel(RegExp('^Rice,')));
    await tester.enterText(find.byType(TextField), 'Oil');
    await tester.go('Save');
    expect(find.text('You already have a product with this name'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Rice');
    await tester.go('Price of 1 kg');
    await tester.type('75');
    await tester.go('Done');
    await tester.go('Save');
    expect(s.goodNamed('Rice')!.price, 7500);
    await tester.go(find.bySemanticsLabel(RegExp('^Rice,')));
    await tester.go('I no longer sell this');
    expect(s.goodNamed('Rice'), isNull);
    await tester.close();
  });

  testWidgets('the lock hides the khata until the right PIN', (tester) async {
    final s = sampleShop(bangla: false);
    await tester.runAsync(() => s.pin.set('2580'));
    await tester.open(s, locked: true);
    expect(find.text('Rahim'), findsNothing);
    Future<void> enter(String pin) async {
      await tester.type(pin);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.settle();
    }

    await enter('1111');
    expect(find.text('Wrong number. Try again.'), findsOneWidget);
    await tester.look('23-pin');
    await enter('2580');
    expect(find.text('Rahim'), findsOneWidget);
    await tester.close();
  });
}
