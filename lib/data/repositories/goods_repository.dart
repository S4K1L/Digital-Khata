import 'package:uuid/uuid.dart';

import '../models/models.dart';
import 'journal.dart';
import 'shop_repository.dart';

class GoodsRepository {
  GoodsRepository(this._journal, this._shop) {
    _journal.changes.listen((_) => _all = null);
  }

  final Journal _journal;
  final ShopRepository _shop;
  List<Good>? _all;
  static const _uuid = Uuid();

  List<Good> get all => _all ??=
      [for (final d in _journal.store.all(Doc.goods)) Good.fromJson(d.id, d.json)]..sort((a, b) => a.order.compareTo(b.order));
  List<Good> get selling => [for (final g in all) if (!g.hidden) g];
  Good? named(String name) => selling.where((g) => g.named(name)).firstOrNull;

  /// The product as it would be saved. Null if another one already has the name.
  Good? draft({Good? old, required String name, required Unit unit, required int price, required String pic}) {
    final n = name.trim(), same = named(n);
    if (same != null && same.id != old?.id) return null;
    if (old == null) {
      return Good(id: _uuid.v4(), bn: n, en: n, unit: unit, price: price, pic: pic, order: all.length);
    }
    final renamed = n != _shop.words.name(old.bn, old.en);
    return old.copyWith(bn: renamed ? n : null, en: renamed ? n : null, unit: unit, price: price, pic: pic);
  }

  void save(Good g) => _journal.write([Doc(Doc.goods, g.id, g.toJson())]);

  void stopSelling(Good g) {
    _journal.write([Doc(Doc.goods, g.id, g.copyWith(hidden: true).toJson())], undo: true);
    final t = _shop.words;
    _journal.notices.say(t('মাল সরানো হয়েছে', 'Product removed'), undo: true);
  }
}
