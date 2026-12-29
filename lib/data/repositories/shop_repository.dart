import '../../core/utils/words.dart';
import '../models/models.dart';
import 'journal.dart';

class ShopRepository {
  ShopRepository(this._journal) {
    _journal.changes.listen((_) => _shop = null);
  }

  final Journal _journal;
  Shop? _shop;

  Shop get shop {
    if (_shop case final s?) return s;
    final d = _journal.store.get(Doc.shop, Doc.shop);
    return _shop = d == null ? const Shop() : Shop.fromJson(d.json);
  }

  /// Wording in the shopkeeper's language.
  Words get words => Words(shop.bangla);

  /// Page turning was switched off because this phone is too slow for it.
  bool get flat => _journal.store.note('flat') == 'yes';

  void setFlat() {
    _journal.store.setNote('flat', 'yes');
    _journal.refresh();
  }

  void save(Shop s) => _journal.write([Doc(Doc.shop, Doc.shop, s.toJson())]);

  /// Finishes the first questions and puts the starter goods on the shelf.
  void begin(String name) => _journal.write([
    Doc(Doc.shop, Doc.shop, shop.copyWith(name: name.trim(), ready: true).toJson()),
    if (_journal.store.all(Doc.goods).isEmpty)
      for (final (i, g) in starterGoods.indexed)
        Doc(Doc.goods, g.$1, Good(id: g.$1, bn: g.$2, en: g.$3, unit: g.$4, pic: g.$1, order: i).toJson()),
  ]);
}
