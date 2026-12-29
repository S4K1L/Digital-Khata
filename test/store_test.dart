import 'dart:io';

import 'package:digital_khata/data/models/models.dart';
import 'package:digital_khata/data/services/local_store.dart';
import 'package:flutter_test/flutter_test.dart';

Doc pay(String id, int amount, {String customer = 'c', String date = '2026-12-29', bool gone = false}) => Doc(
  Doc.entries,
  id,
  Entry(id: id, customer: customer, kind: Kind.money, amount: amount, date: date, writtenAt: 1, gone: gone).toJson(),
);

void main() {
  test('what is written is still there after the app is closed', () {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/khata.db';
    Store.open(path)
      ..put([pay('a', 500)])
      ..setNote('k', 'v')
      ..close();
    final again = Store.open(path);
    expect(again.sums()['c']!.due, -500);
    expect(again.note('k'), 'v');
    again.close();
  });

  test('sums follow edits and leave out what was undone', () {
    final s = Store.memory()..put([pay('a', 500), pay('b', 300, date: '2026-12-30')]);
    expect(s.sums()['c']!.due, -800);
    s.put([pay('a', 100)]);
    expect(s.sums()['c']!.due, -400);
    s.put([pay('b', 300, gone: true)]);
    expect(s.sums()['c']!.due, -100);
    expect(s.entriesOf('c').map((e) => e.id), ['a']);
  });

  test('a change made while sending is still waiting afterwards', () {
    final s = Store.memory()..put([pay('a', 500), pay('b', 1)]);
    final going = s.unsent();
    s.put([pay('a', 600)]);
    s.sent(going);
    expect(s.waiting, 1);
    expect(s.unsent().single.json['amount'], 600);
    s.sent(s.unsent());
    expect(s.waiting, 0);
    s.sendAllAgain();
    expect(s.waiting, 2);
  });

  test('a khata from the cloud replaces this one and has nothing to send', () {
    final s = Store.memory()..put([pay('old', 5)]);
    s.replaceWith([pay('new', 900)]);
    expect(s.entriesOf('c').single.id, 'new');
    expect(s.waiting, 0);
    s.put([pay('new', 901)]);
    expect(s.waiting, 1);
  });

  test('a failed write leaves nothing half done', () {
    final s = Store.memory();
    expect(() => s.put([pay('a', 5), Doc(Doc.goods, 'x', {'bad': Object()})]), throwsA(anything));
    expect(s.entriesOf('c'), isEmpty);
  });
}
