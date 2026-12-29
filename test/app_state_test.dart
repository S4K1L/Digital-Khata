import 'package:digital_khata/data/models/models.dart';
import 'package:digital_khata/data/repositories/pin_repository.dart';
import 'package:digital_khata/data/repositories/sync_repository.dart';
import 'package:digital_khata/data/services/cloud_service.dart';
import 'package:digital_khata/data/services/local_store.dart';
import 'package:digital_khata/data/services/vault_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_shop.dart';

class FakeRemote implements Remote {
  final accounts = <String, Map<String, Doc>>{};
  bool online = true, tied = false, googleHasKhata = false;
  @override
  String? uid;
  @override
  bool get linked => tied;
  void _net() => online ? null : throw Exception('offline');
  @override
  Future<void> signInQuietly() async {
    _net();
    uid ??= 'nameless';
  }

  @override
  Future<void> send(List<Doc> docs) async {
    _net();
    for (final d in docs) {
      (accounts[uid!] ??= {})['${d.kind}/${d.id}'] = d;
    }
  }

  @override
  Future<List<Doc>> fetchAll() async {
    _net();
    return [...?accounts[uid]?.values];
  }

  @override
  Future<bool> link() async {
    await signInQuietly();
    return tied = !googleHasKhata;
  }

  @override
  Future<void> switchToGoogle() async {
    uid = 'google';
    tied = true;
  }

  @override
  Future<void> confirmOwner() async {}
}

void main() {
  var clock = DateTime(2026, 12, 29, 10);
  late TestShop app;
  late FakeRemote cloud;
  setUp(() {
    clock = DateTime(2026, 12, 29, 10);
    app = TestShop(Store.memory(), remote: cloud = FakeRemote(), now: () => clock)..begin('Mannan Store');
  });
  tearDown(() => app.dispose());

  test('goods, part payment, money, overpayment, undo and correction', () {
    final id = app.addCustomer(name: 'রহিম', opening: 45000);
    app.addEntry(app.newMoney(id, 20000, Method.cash));
    app.addEntry(app.newGoods(id, const [Line(price: 66000)], 20000));
    expect(app.due(id), 71000);
    app.addEntry(app.newMoney(id, 100000, Method.bkash));
    expect(app.due(id), -29000);
    app.undo();
    expect(app.due(id), 71000);
    expect(app.pages(id).length, 3);
    app.undo();
    expect(app.due(id), 71000, reason: 'undo works once');
    final sale = app.pages(id).last;
    app.changeEntry(sale.edit(paid: 66000, at: 1));
    expect(app.due(id), 25000);
    app.cross(app.pages(id)[1], true);
    expect(app.due(id), 45000);
    app.undo();
    expect(app.due(id), 25000);
    expect(app.todaySums.got, 20000 + 66000);
    expect(app.todaySums.sold, 66000);
    expect(app.todaySums.onDue, 0);
  });

  test('a first price is remembered, later prices leave old pages alone', () {
    final id = app.addCustomer(name: 'A');
    final rice = app.goodNamed('Rice')!;
    app.addEntry(app.newGoods(id, [Line.of(rice).copyWith(price: 7000)], 0));
    expect(app.goodNamed('চাল')!.price, 7000);
    app.saveGood(old: app.goodNamed('Rice'), name: 'চাল', unit: Unit.kg, price: 8000, pic: 'rice');
    expect(app.goodNamed('Rice')!.price, 8000, reason: 'unchanged Bangla name keeps the English one');
    expect(app.due(id), 7000);
    expect(app.saveGood(name: 'rice', unit: Unit.kg, price: 1, pic: 'abc'), isNull);
  });

  test('shelf order, putting away and searching', () {
    final a = app.addCustomer(name: 'Asha', opening: 100);
    clock = clock.add(const Duration(minutes: 1));
    final b = app.addCustomer(name: 'Bela', opening: 200);
    expect(app.shelf('').map((c) => c.id), [b, a]);
    app.putAway(app.customer(b), true);
    expect(app.shelf('').map((c) => c.id), [a]);
    expect(app.shelf('bel').single.id, b);
    expect(app.everyoneOwes, 100);
  });

  test('slow payers are those who paid nothing for a week', () {
    final a = app.addCustomer(name: 'Asha', opening: 100), b = app.addCustomer(name: 'Bela', opening: 200);
    clock = DateTime(2027, 1, 10);
    app.addEntry(app.newMoney(b, 50, Method.cash));
    app.addEntry(app.newGoods(a, const [Line(price: 100)], 0));
    expect(app.slowPayers.map((c) => c.id), [a]);
  });

  test('an entry can move to an earlier day but not to tomorrow', () {
    final id = app.addCustomer(name: 'A', opening: 100);
    app.moveDay(app.pages(id).single, 1);
    expect(app.pages(id).single.date, '2026-12-29');
    app.moveDay(app.pages(id).single, -1);
    expect(app.pages(id).single.date, '2026-12-28');
  });

  test('offline entries wait, then reach the cloud, undone ones too', () async {
    cloud.online = false;
    final id = app.addCustomer(name: 'A', opening: 100);
    app.addEntry(app.newMoney(id, 40, Method.cash));
    expect(await app.sync.copy(), isFalse);
    expect(app.store.waiting, greaterThan(0));
    app.undo();
    cloud.online = true;
    expect(await app.sync.copy(), isTrue);
    expect(app.store.waiting, 0);
    expect(app.sync.safety, Safety.untied);
    expect(cloud.accounts['nameless']!.values.where((d) => d.json['gone'] == true).length, 1);
    expect(await app.sync.tie(), isTrue);
    expect(app.sync.safety, Safety.safe);
  });

  test('a new phone gets the khata back, with the same due', () async {
    final id = app.addCustomer(name: 'A', opening: 12300);
    await app.sync.copy();
    cloud.accounts['google'] = cloud.accounts['nameless']!;
    cloud.googleHasKhata = true;
    final other = TestShop(Store.memory(), remote: cloud);
    addTearDown(other.dispose);
    expect(await other.sync.tie(), isFalse);
    expect(await other.bringBack(), isTrue);
    expect(other.due(id), 12300);
    expect(other.shop.name, 'Mannan Store');
    expect(other.store.waiting, 0);
  });

  test('losing the internet halfway never mixes two khatas', () async {
    final old = app.addCustomer(name: 'Old', opening: 900);
    await app.sync.copy();
    cloud.accounts['google'] = Map.of(cloud.accounts['nameless']!);
    cloud.accounts.remove('nameless');
    final other = TestShop(Store.memory(), remote: cloud..uid = null)..addCustomer(name: 'New', opening: 5);
    addTearDown(other.dispose);
    await other.sync.copy();
    final before = cloud.accounts['google']!.length;
    cloud.online = false;
    await expectLater(other.bringBack(), throwsException);
    expect(other.customers.single.name, 'New');
    cloud.online = true;
    expect(await other.sync.copy(), isFalse);
    expect(cloud.accounts['google']!.length, before);
    expect(other.sync.safety, Safety.untied);
    expect(await other.bringBack(), isTrue);
    expect(other.customers.single.id, old);
    expect(await other.sync.copy(), isTrue);
    expect(other.sync.safety, Safety.safe);
  });

  test('an empty Google account does not wipe this phone', () async {
    final id = app.addCustomer(name: 'A', opening: 500);
    expect(await app.bringBack(), isFalse);
    expect(app.due(id), 500);
    await app.sync.copy();
    expect(cloud.accounts['google'], isNotEmpty);
  });

  test('five wrong PINs mean a minute of waiting', () async {
    final p = PinRepository(MemoryVault(), now: () => clock);
    await p.set('1234');
    expect(await p.check('1234'), isTrue);
    for (var i = 0; i < 5; i++) {
      expect(await p.check('0000'), isFalse);
    }
    expect(await p.check('1234'), isFalse);
    clock = clock.add(const Duration(seconds: 61));
    expect(await p.check('1234'), isTrue);
  });
}
