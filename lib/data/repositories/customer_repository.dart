import 'package:uuid/uuid.dart';

import '../../core/utils/words.dart';
import '../models/models.dart';
import 'entry_repository.dart';
import 'journal.dart';
import 'shop_repository.dart';

class CustomerRepository {
  CustomerRepository(this._journal, this._shop, this._entries) {
    _journal.changes.listen((_) => _all = null);
  }

  final Journal _journal;
  final ShopRepository _shop;
  final EntryRepository _entries;
  List<Customer>? _all;
  static const _uuid = Uuid();

  List<Customer> get all =>
      _all ??= [for (final d in _journal.store.all(Doc.customers)) Customer.fromJson(d.id, d.json)];
  Customer? find(String id) => all.where((c) => c.id == id).firstOrNull;

  int get everyoneOwes =>
      all.where((c) => !c.hidden).fold(0, (a, c) => a + (_entries.due(c.id) > 0 ? _entries.due(c.id) : 0));

  /// Newest activity first. Books taken off the shelf appear only in a search.
  List<Customer> shelf(String query) {
    final q = query.trim();
    int when(Customer c) => _entries.sum(c.id)?.lastWritten ?? c.createdAt;
    return all.where((c) => (!c.hidden || q.isNotEmpty) && c.matches(q)).toList()
      ..sort((a, b) => when(b).compareTo(when(a)));
  }

  /// Who owes money and has paid nothing for a week, longest first.
  List<Customer> get slowPayers {
    final week = shiftDay(_entries.today, -7);
    String since(Customer c) => _entries.sum(c.id)!.lastPaid ?? _entries.sum(c.id)!.firstDate;
    return all.where((c) => !c.hidden && _entries.due(c.id) > 0 && since(c).compareTo(week) < 0).toList()
      ..sort((a, b) => since(a).compareTo(since(b)));
  }

  Customer draft({required String name, String tel = '', int face = 6, int cover = 0}) => Customer(
    id: _uuid.v4(),
    name: name.trim(),
    tel: tel.trim(),
    face: face,
    cover: cover,
    createdAt: _entries.ms,
  );

  /// A new khata, with what was already owed on paper.
  void add(Customer c, {int opening = 0}) {
    final e = _entries.newOpening(c.id, opening);
    _journal.write([_doc(c), if (opening > 0) Doc(Doc.entries, e.id, e.toJson())]);
  }

  Doc _doc(Customer c) => Doc(Doc.customers, c.id, c.toJson());

  void change(Customer c) {
    _journal.write([_doc(c)], undo: true);
    final t = _shop.words;
    _journal.notices.say(t('ঠিক করা হয়েছে', 'Corrected'), undo: true);
  }

  void putAway(Customer c, bool away) {
    _journal.write([_doc(c.copyWith(hidden: away))], undo: away);
    final t = _shop.words;
    _journal.notices.say(away ? t('খাতা সরানো হয়েছে', 'The khata is put away') : t('খাতা তাকে ফিরেছে', 'Back on the shelf'), undo: away);
  }
}
