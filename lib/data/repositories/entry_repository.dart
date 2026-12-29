import 'package:uuid/uuid.dart';

import '../../core/utils/words.dart';
import '../models/models.dart';
import 'goods_repository.dart';
import 'journal.dart';
import 'shop_repository.dart';

class Today {
  const Today(this.got, this.onDue, this.sold);
  final int got, onDue, sold;
}

/// The pages of every khata. A due is always added up from them.
class EntryRepository {
  EntryRepository(this._journal, this._shop, this._goods, this.now) {
    _journal.changes.listen((_) {
      _sums = null;
      _pages.clear();
    });
  }

  final Journal _journal;
  final ShopRepository _shop;
  final GoodsRepository _goods;
  final DateTime Function() now;

  Map<String, Sum>? _sums;
  final _pages = <String, List<Entry>>{};
  static const _uuid = Uuid();

  /// The page a khata should turn to because it was just written.
  String? fresh;

  int get ms => now().millisecondsSinceEpoch;
  String get today => dayOf(now());

  Map<String, Sum> get sums => _sums ??= _journal.store.sums();
  Sum? sum(String customer) => sums[customer];
  int due(String customer) => sums[customer]?.due ?? 0;
  List<Entry> pages(String customer) => _pages[customer] ??= _journal.store.entriesOf(customer);

  Today get todaySums {
    var got = 0, onDue = 0, sold = 0;
    for (final e in _journal.store.entriesOn(today)) {
      got += e.got;
      if (e.kind == Kind.goods && !e.crossed) {
        sold += e.total;
        onDue += e.left;
      }
    }
    return Today(got, onDue, sold);
  }

  Entry newGoods(String customer, List<Line> lines, int paid) => Entry(
    id: _uuid.v4(),
    customer: customer,
    kind: Kind.goods,
    lines: List.unmodifiable(lines),
    paid: paid,
    date: today,
    writtenAt: ms,
  );

  Entry newMoney(String customer, int amount, Method method) => Entry(
    id: _uuid.v4(),
    customer: customer,
    kind: Kind.money,
    amount: amount,
    method: method,
    date: today,
    writtenAt: ms,
  );

  Entry newOpening(String customer, int amount) =>
      Entry(id: _uuid.v4(), customer: customer, kind: Kind.opening, amount: amount, date: today, writtenAt: ms);

  /// Writes a new page. A product sold for the first time gets its price remembered.
  void add(Entry e) {
    fresh = e.id;
    _journal.write([
      Doc(Doc.entries, e.id, e.toJson()),
      for (final l in e.lines)
        if (_goods.all.where((g) => g.id == l.good && g.price == 0 && l.price > 0).firstOrNull case final g?)
          Doc(Doc.goods, g.id, g.copyWith(price: l.price).toJson()),
    ], undo: true);
    final t = _shop.words;
    _journal.notices.say(t('খাতায় লেখা হয়েছে', 'Written in the khata'), undo: true);
  }

  void change(Entry e, {String? text}) {
    _journal.write([Doc(Doc.entries, e.id, e.toJson())], undo: true);
    final t = _shop.words;
    _journal.notices.say(text ?? t('ঠিক করা হয়েছে', 'Corrected'), undo: true);
  }

  void cross(Entry e, bool crossed) {
    final t = _shop.words;
    change(
      e.edit(crossed: crossed, at: ms),
      text: crossed
          ? t('লেখাটা কেটে দেওয়া হয়েছে', 'The entry is crossed out')
          : t('লেখাটা ফিরে এসেছে', 'The entry is back'),
    );
  }

  /// Never later than today.
  void moveDay(Entry e, int by) {
    final d = shiftDay(e.date, by);
    if (d.compareTo(today) <= 0) change(e.edit(date: d, at: ms));
  }
}
