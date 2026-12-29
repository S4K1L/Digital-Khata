import 'package:digital_khata/app/dependencies.dart';
import 'package:digital_khata/core/utils/words.dart';
import 'package:digital_khata/data/models/models.dart';
import 'package:digital_khata/data/repositories/entry_repository.dart';
import 'package:digital_khata/data/repositories/pin_repository.dart';
import 'package:digital_khata/data/repositories/sync_repository.dart';
import 'package:digital_khata/data/services/cloud_service.dart';
import 'package:digital_khata/data/services/local_store.dart';

/// A shop for tests: the app's repositories behind short names.
class TestShop {
  TestShop(Store store, {Remote? remote, DateTime Function() now = DateTime.now})
    : app = Dependencies(store, remote: remote, now: now);

  final Dependencies app;

  Store get store => app.store;
  SyncRepository get sync => app.sync;
  PinRepository get pin => app.pin;
  Shop get shop => app.shop.shop;
  Words get t => app.shop.words;

  List<Customer> get customers => app.customers.all;
  List<Good> get goods => app.goods.all;
  List<Want> get wants => app.wants.all;
  List<Want> get toBuy => app.wants.toBuy;
  List<Want> get bought => app.wants.bought;
  int get toBuyCost => app.wants.cost;

  int due(String id) => app.entries.due(id);
  List<Entry> pages(String id) => app.entries.pages(id);
  Customer customer(String id) => app.customers.find(id)!;
  Good? goodNamed(String name) => app.goods.named(name);
  Today get todaySums => app.entries.todaySums;
  List<Customer> get slowPayers => app.customers.slowPayers;
  List<Customer> shelf(String query) => app.customers.shelf(query);
  int get everyoneOwes => app.customers.everyoneOwes;

  void begin(String name) => app.shop.begin(name);
  void setShop(Shop s) => app.shop.save(s);

  String addCustomer({required String name, String tel = '', int face = 6, int cover = 0, int opening = 0}) {
    final c = app.customers.draft(name: name, tel: tel, face: face, cover: cover);
    app.customers.add(c, opening: opening);
    return c.id;
  }

  void putAway(Customer c, bool away) => app.customers.putAway(c, away);

  Entry newMoney(String id, int amount, Method method) => app.entries.newMoney(id, amount, method);
  Entry newGoods(String id, List<Line> lines, int paid) => app.entries.newGoods(id, lines, paid);
  void addEntry(Entry e) => app.entries.add(e);
  void changeEntry(Entry e) => app.entries.change(e);
  void cross(Entry e, bool crossed) => app.entries.cross(e, crossed);
  void moveDay(Entry e, int by) => app.entries.moveDay(e, by);
  void undo() => app.journal.undo();

  Good? saveGood({Good? old, required String name, required Unit unit, required int price, required String pic}) {
    final g = app.goods.draft(old: old, name: name, unit: unit, price: price, pic: pic);
    if (g != null) app.goods.save(g);
    return g;
  }

  void saveWant({required String name, required Unit unit, required int qty, required int cost, int sell = 0}) =>
      app.wants.save(name: name, unit: unit, qty: qty, cost: cost, sell: sell);
  void tickWant(Want w) => app.wants.tick(w);
  void removeWants(List<Want> list) => app.wants.remove(list);

  Future<bool> bringBack() => app.bringBack();
  void dispose() => app.dispose();
}
