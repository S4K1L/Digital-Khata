import 'package:uuid/uuid.dart';

import '../../core/utils/words.dart';
import '../models/models.dart';
import 'goods_repository.dart';
import 'journal.dart';
import 'shop_repository.dart';

/// The shop's list of things to buy.
class WantRepository {
  WantRepository(this._journal, this._shop, this._goods, this.now) {
    _journal.changes.listen((_) => _all = null);
  }

  final Journal _journal;
  final ShopRepository _shop;
  final GoodsRepository _goods;
  final DateTime Function() now;
  List<Want>? _all;
  static const _uuid = Uuid();

  String get today => dayOf(now());

  List<Want> get all => _all ??=
      [for (final d in _journal.store.all(Doc.wants)) Want.fromJson(d.id, d.json)]..sort((a, b) => a.addedAt.compareTo(b.addedAt));
  List<Want> get toBuy => [for (final w in all) if (!w.bought) w];
  List<Want> get bought => [for (final w in all) if (w.bought) w];

  /// Likely cost of what is still to buy, in whole taka. Items with no price add nothing.
  int get cost => (toBuy.fold(0, (a, w) => a + w.cost) + 50) ~/ 100 * 100;

  Doc _doc(Want w) => Doc(Doc.wants, w.id, w.toJson());

  /// What one unit of this product is sold for. 0 if it is not on the product list in that unit.
  int sellingPrice(String name, Unit unit) {
    final g = _goods.named(name);
    return g != null && g.unit == unit ? g.price : 0;
  }

  /// Saves an item. A selling price goes on the product list, so that sales use it.
  void save({Want? old, required String name, required Unit unit, required int qty, required int cost, int sell = 0}) {
    final n = name.trim(), known = _goods.named(n), pic = known?.pic ?? picFor(n);
    final w = old == null
        ? Want(id: _uuid.v4(), name: n, unit: unit, qty: qty, cost: cost, pic: pic, addedAt: now().millisecondsSinceEpoch)
        : old.copyWith(name: n, unit: unit, qty: qty, cost: cost, pic: pic);
    final priced = sell > 0 && sell != sellingPrice(n, unit)
        ? known?.copyWith(unit: unit, price: sell) ?? _goods.draft(name: n, unit: unit, price: sell, pic: pic)
        : null;
    _journal.write([_doc(w), if (priced != null) Doc(Doc.goods, priced.id, priced.toJson())]);
    if (priced != null) {
      final t = _shop.words;
      _journal.notices.say(t('বিক্রির দাম মালের তালিকায় রাখা হয়েছে', 'Selling price saved in My goods'));
    }
  }

  void tick(Want w) => _journal.write([_doc(w.copyWith(bought: !w.bought))]);

  /// Takes items off the list. They are marked as gone, never deleted.
  void remove(List<Want> list) {
    _journal.write([for (final w in list) Doc(Doc.wants, w.id, {...w.toJson(), 'gone': true})], undo: true);
    final t = _shop.words;
    _journal.notices.say(t('তালিকা থেকে সরানো হয়েছে', 'Removed from the list'), undo: true);
  }
}
