import 'package:digital_khata/core/widgets/widgets.dart';
import 'package:digital_khata/features/lock/view/pin_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Saving from the forms: what is written, and the message that follows.
void main() {
  setUpAll(loadFonts);

  testWidgets('a corrected khata says so and can be taken back', (tester) async {
    final s = sampleShop(bangla: false), id = idOf(s, 'Rahim');
    await tester.open(s);
    await tester.go('Rahim');
    await tester.go(find.bySemanticsLabel(RegExp('edit name or colour')));
    await tester.enterText(find.byType(TextField).first, 'Rahim Uddin');
    await tester.go('Save change');
    expect(s.customer(id).name, 'Rahim Uddin');
    expect(find.text('Corrected'), findsOneWidget);
    await tester.go('Undo');
    expect(s.customer(id).name, 'Rahim');
    expect(find.text('Taken back'), findsOneWidget);
    await tester.close();
  });

  testWidgets('a new product is saved with a message; closing the form writes nothing', (tester) async {
    final s = sampleShop(bangla: false), before = s.goods.length;
    await tester.open(s);
    await tester.go('Settings');
    await tester.go('My goods and prices');
    await tester.go('New product');
    await tester.go(find.bySemanticsLabel('Back'));
    expect(tester.takeException(), isNull);
    expect(s.goods.length, before);
    await tester.go('New product');
    await tester.enterText(find.byType(TextField), 'Biscuit');
    await tester.go('Save');
    expect(s.goodNamed('Biscuit'), isNotNull);
    expect(find.text('Product saved'), findsOneWidget);
    await tester.close();
  });

  testWidgets('shop details are kept', (tester) async {
    final s = sampleShop(bangla: false);
    await tester.open(s);
    await tester.go('Settings');
    await tester.go('Shop name and address');
    await tester.enterText(find.byType(TextField).first, 'New Name Store');
    await tester.go('Save change');
    expect(s.shop.name, 'New Name Store');
    await tester.close();
  });

  testWidgets('a PIN entered twice turns the lock on', (tester) async {
    final s = sampleShop(bangla: false);
    await tester.open(s);
    await tester.go('Settings');
    await tester.go('PIN lock');
    expect(find.textContaining('First tie the khata to Google'), findsOneWidget);
    push(tester.state<NavigatorState>(find.byType(Navigator).first).context, const PinScreen(setting: true));
    await tester.settle();
    for (var i = 0; i < 2; i++) {
      await tester.type('2580');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.settle();
    }
    expect(await tester.runAsync(s.pin.isSet), isTrue);
    expect(find.text('The PIN is on'), findsOneWidget);
    await tester.close();
  });
}
