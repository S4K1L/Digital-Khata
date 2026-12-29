import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';

import 'cloud.dart';
import 'model.dart';
import 'pin.dart';
import 'store.dart';
import 'words.dart';

class Note {
  const Note(this.text, {this.undo = false, this.icon = 'tick'});
  final String text, icon;
  final bool undo;
}

class Today {
  const Today(this.got, this.onDue, this.sold);
  final int got, onDue, sold;
}

/// What the screens read, and every change they can make.
class AppState extends ChangeNotifier {
  AppState(this.store, {Remote? remote, Vault? vault, this.now = DateTime.now})
    : copier = Copier(store, remote),
      pin = Pin(vault ?? MemoryVault(), now: now) {
    _load();
    copier.addListener(notifyListeners);
    if (store.waiting > 0) copier.nudge();
  }

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// For taps: does not rebuild the caller.
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;

  final Store store;
  final Copier copier;
  final Pin pin;
  final DateTime Function() now;

  late Shop shop;
  late List<Customer> customers;
  late List<Good> goods;
  Map<String, Sum> _sums = {};
  final _pages = <String, List<Entry>>{};

  /// The page a khata should turn to because it was just written.
  String? fresh;

  final note = ValueNotifier<Note?>(null);
  List<Doc>? _undo;

  static const _uuid = Uuid();
  Words get t => Words(shop.bangla);
  String get today => dayOf(now());
  int get _ms => now().millisecondsSinceEpoch;
  bool get flat => store.note('flat') == 'yes';

  void _load() {
    final s = store.get(Doc.shop, Doc.shop);
    shop = s == null ? const Shop() : Shop.fromJson(s.json);
    customers = [for (final d in store.all(Doc.customers)) Customer.fromJson(d.id, d.json)];
    goods = [for (final d in store.all(Doc.goods)) Good.fromJson(d.id, d.json)]
      ..sort((a, b) => a.order.compareTo(b.order));
    _sums = store.sums();
    _pages.clear();
  }

  void _write(List<Doc> docs, {bool undo = false}) {
    if (undo) {
      // Something that did not exist before is marked as gone, so the cloud forgets it too.
      _undo = [for (final d in docs) store.get(d.kind, d.id) ?? Doc(d.kind, d.id, {...d.json, 'gone': true})];
    }
    store.put(docs);
    note.value = null;
    _load();
    copier.nudge();
    notifyListeners();
  }

  void say(String text, {bool undo = false, String icon = 'tick'}) => note.value = Note(text, undo: undo, icon: icon);

  /// Something is missing or did not work.
  void warn(String text) => say(text, icon: 'ban');

  void undo() {
    final u = _undo;
    if (u == null) return;
    _undo = null;
    _write(u);
    say(t('ফেরত নেওয়া হয়েছে', 'Taken back'));
  }

  // --- reading ---

  int due(String customer) => _sums[customer]?.due ?? 0;
  Sum? sum(String customer) => _sums[customer];
  Customer customer(String id) => customers.firstWhere((c) => c.id == id);
  List<Entry> pages(String customer) => _pages[customer] ??= store.entriesOf(customer);
  List<Good> get selling => [for (final g in goods) if (!g.hidden) g];
  Good? goodNamed(String name) => selling.where((g) => g.named(name)).firstOrNull;

  int get everyoneOwes => customers.where((c) => !c.hidden).fold(0, (a, c) => a + (due(c.id) > 0 ? due(c.id) : 0));

  /// Newest activity first. Books taken off the shelf appear only in a search.
  List<Customer> shelf(String query) {
    final q = query.trim();
    int when(Customer c) => _sums[c.id]?.lastWritten ?? c.createdAt;
    return customers.where((c) => (!c.hidden || q.isNotEmpty) && c.matches(q)).toList()
      ..sort((a, b) => when(b).compareTo(when(a)));
  }

  Today get todaySums {
    var got = 0, onDue = 0, sold = 0;
    for (final e in store.entriesOn(today)) {
      got += e.got;
      if (e.kind == Kind.goods && !e.crossed) {
        sold += e.total;
        onDue += e.left;
      }
    }
    return Today(got, onDue, sold);
  }

  /// Who owes money and has paid nothing for a week, longest first.
  List<Customer> get slowPayers {
    final week = shiftDay(today, -7);
    String since(Customer c) => _sums[c.id]!.lastPaid ?? _sums[c.id]!.firstDate;
    return customers.where((c) => !c.hidden && due(c.id) > 0 && since(c).compareTo(week) < 0).toList()
      ..sort((a, b) => since(a).compareTo(since(b)));
  }

  // --- shop ---

  void setShop(Shop s) => _write([Doc(Doc.shop, Doc.shop, s.toJson())]);

  void begin(String name) {
    _write([
      Doc(Doc.shop, Doc.shop, shop.copyWith(name: name.trim(), ready: true).toJson()),
      if (goods.isEmpty)
        for (final (i, g) in starterGoods.indexed)
          Doc(Doc.goods, g.$1, Good(id: g.$1, bn: g.$2, en: g.$3, unit: g.$4, pic: g.$1, order: i).toJson()),
    ]);
  }

  void setFlat() {
    store.setNote('flat', 'yes');
    notifyListeners();
  }

  // --- customers ---

  Doc _customer(Customer c) => Doc(Doc.customers, c.id, c.toJson());

  String addCustomer({required String name, String tel = '', int face = 6, int cover = 0, int opening = 0}) {
    final c = Customer(id: _uuid.v4(), name: name.trim(), tel: tel.trim(), face: face, cover: cover, createdAt: _ms);
    final e = Entry(
      id: _uuid.v4(),
      customer: c.id,
      kind: Kind.opening,
      amount: opening,
      date: today,
      writtenAt: _ms,
    );
    _write([_customer(c), if (opening > 0) Doc(Doc.entries, e.id, e.toJson())]);
    return c.id;
  }

  void changeCustomer(Customer c) {
    _write([_customer(c)], undo: true);
    say(t('ঠিক করা হয়েছে', 'Corrected'), undo: true);
  }

  void putAway(Customer c, bool away) {
    _write([_customer(c.copyWith(hidden: away))], undo: away);
    say(away ? t('খাতা সরানো হয়েছে', 'The khata is put away') : t('খাতা তাকে ফিরেছে', 'Back on the shelf'), undo: away);
  }

  // --- goods ---

  /// Saves a product. Returns null if another one already has the name.
  Good? saveGood({Good? old, required String name, required Unit unit, required int price, required String pic}) {
    final n = name.trim(), same = goodNamed(n);
    if (same != null && same.id != old?.id) return null;
    final Good g;
    if (old == null) {
      g = Good(id: _uuid.v4(), bn: n, en: n, unit: unit, price: price, pic: pic, order: goods.length);
    } else {
      final renamed = n != t.name(old.bn, old.en);
      g = old.copyWith(bn: renamed ? n : null, en: renamed ? n : null, unit: unit, price: price, pic: pic);
    }
    _write([Doc(Doc.goods, g.id, g.toJson())]);
    return g;
  }

  void stopSelling(Good g) {
    _write([Doc(Doc.goods, g.id, g.copyWith(hidden: true).toJson())], undo: true);
    say(t('মাল সরানো হয়েছে', 'Product removed'), undo: true);
  }

  // --- entries ---

  Entry newGoods(String customer, List<Line> lines, int paid) => Entry(
    id: _uuid.v4(),
    customer: customer,
    kind: Kind.goods,
    lines: List.unmodifiable(lines),
    paid: paid,
    date: today,
    writtenAt: _ms,
  );

  Entry newMoney(String customer, int amount, Method method) => Entry(
    id: _uuid.v4(),
    customer: customer,
    kind: Kind.money,
    amount: amount,
    method: method,
    date: today,
    writtenAt: _ms,
  );

  /// Writes a new page. A product sold for the first time gets its price remembered.
  void addEntry(Entry e) {
    fresh = e.id;
    _write([
      Doc(Doc.entries, e.id, e.toJson()),
      for (final l in e.lines)
        if (goods.where((g) => g.id == l.good && g.price == 0 && l.price > 0).firstOrNull case final g?)
          Doc(Doc.goods, g.id, g.copyWith(price: l.price).toJson()),
    ], undo: true);
    say(t('খাতায় লেখা হয়েছে', 'Written in the khata'), undo: true);
  }

  void changeEntry(Entry e, {String? text}) {
    _write([Doc(Doc.entries, e.id, e.toJson())], undo: true);
    say(text ?? t('ঠিক করা হয়েছে', 'Corrected'), undo: true);
  }

  void cross(Entry e, bool crossed) => changeEntry(
    e.edit(crossed: crossed, at: _ms),
    text: crossed
        ? t('লেখাটা কেটে দেওয়া হয়েছে', 'The entry is crossed out')
        : t('লেখাটা ফিরে এসেছে', 'The entry is back'),
  );

  void moveDay(Entry e, int by) {
    final d = shiftDay(e.date, by);
    if (d.compareTo(today) <= 0) changeEntry(e.edit(date: d, at: _ms));
  }

  int get ms => _ms;

  // --- cloud ---

  Future<bool> bringBack() async {
    final found = await copier.bringBack();
    _undo = null;
    _load();
    if (!shop.ready && found) _write([Doc(Doc.shop, Doc.shop, shop.copyWith(ready: true).toJson())]);
    notifyListeners();
    return found;
  }

  @override
  void dispose() {
    copier.dispose();
    note.dispose();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
}
