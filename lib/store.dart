import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

import 'model.dart';

/// One saved thing. [json] is what goes to the phone and, unchanged, to Firestore.
class Doc {
  const Doc(this.kind, this.id, this.json, [this.rev = 0]);
  final String kind, id;
  final Map<String, Object?> json;
  final int rev;

  static const shop = 'shop', customers = 'customers', goods = 'goods', entries = 'entries';
}

/// Sums for one customer, always added up from the entries.
class Sum {
  const Sum(this.due, this.pages, this.lastDate, this.lastWritten, this.lastPaid, this.firstDate);
  final int due, pages, lastWritten;
  final String lastDate, firstDate;
  final String? lastPaid;
}

/// The khata on this phone. It is the real one; the cloud only holds a copy.
class Store {
  Store._(this._db) {
    _db.execute('''
      PRAGMA journal_mode = WAL;
      PRAGMA synchronous = FULL;
      CREATE TABLE IF NOT EXISTS docs (
        kind TEXT NOT NULL, id TEXT NOT NULL, json TEXT NOT NULL,
        rev INTEGER NOT NULL DEFAULT 1, pushed INTEGER NOT NULL DEFAULT 0,
        customer TEXT, date TEXT, written INTEGER, due INTEGER, got INTEGER, gone INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (kind, id));
      CREATE INDEX IF NOT EXISTS docs_customer ON docs (customer, date);
      CREATE INDEX IF NOT EXISTS docs_waiting ON docs (kind) WHERE rev > pushed;
      CREATE TABLE IF NOT EXISTS meta (k TEXT PRIMARY KEY, v TEXT NOT NULL);
    ''');
  }

  factory Store.open(String path) => Store._(sqlite3.open(path));
  factory Store.memory() => Store._(sqlite3.openInMemory());

  final Database _db;

  void close() => _db.close();

  T _all<T>(T Function() work) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final r = work();
      _db.execute('COMMIT');
      return r;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  void _put(Doc d, {required bool fromCloud}) {
    final e = d.kind == Doc.entries ? Entry.fromJson(d.id, d.json) : null;
    _db.execute(
      'INSERT INTO docs (kind, id, json, rev, pushed, customer, date, written, due, got, gone) '
      'VALUES (?, ?, ?, 1, ?, ?, ?, ?, ?, ?, ?) ON CONFLICT (kind, id) DO UPDATE SET json = excluded.json, '
      'rev = rev + 1, pushed = CASE WHEN ? THEN rev + 1 ELSE pushed END, customer = excluded.customer, '
      'date = excluded.date, written = excluded.written, due = excluded.due, got = excluded.got, gone = excluded.gone',
      [
        d.kind, d.id, jsonEncode(d.json), fromCloud ? 1 : 0, e?.customer, e?.date, e?.writtenAt, e?.left, e?.got, //
        d.json['gone'] == true ? 1 : 0, fromCloud ? 1 : 0,
      ],
    );
  }

  /// Writes everything or nothing.
  void put(List<Doc> docs) => _all(() {
    for (final d in docs) {
      _put(d, fromCloud: false);
    }
  });

  Doc? get(String kind, String id) {
    final r = _db.select('SELECT json, rev FROM docs WHERE kind = ? AND id = ?', [kind, id]);
    return r.isEmpty ? null : _doc(kind, id, r.first);
  }

  Doc _doc(String kind, String id, Row r) =>
      Doc(kind, id, Map<String, Object?>.from(jsonDecode(r['json'] as String) as Map), r['rev'] as int);

  List<Doc> all(String kind) => [
    for (final r in _db.select('SELECT id, json, rev FROM docs WHERE kind = ? AND gone = 0', [kind]))
      _doc(kind, r['id'] as String, r),
  ];

  List<Entry> _entries(String where, List<Object?> args) => [
    for (final r in _db.select(
      "SELECT id, json FROM docs WHERE kind = 'entries' AND gone = 0 AND $where ORDER BY date, written, rowid",
      args,
    ))
      Entry.fromJson(r['id'] as String, Map<String, Object?>.from(jsonDecode(r['json'] as String) as Map)),
  ];

  /// A customer's pages, oldest first.
  List<Entry> entriesOf(String customer) => _entries('customer = ?', [customer]);

  List<Entry> entriesOn(String date) => _entries('date = ?', [date]);

  Map<String, Sum> sums() => {
    for (final r in _db.select(
      "SELECT customer, SUM(due) AS due, COUNT(*) AS n, MAX(date) AS last, MAX(written) AS written, "
      "MAX(CASE WHEN got > 0 THEN date END) AS paid, MIN(date) AS first "
      "FROM docs WHERE kind = 'entries' AND gone = 0 GROUP BY customer",
    ))
      r['customer'] as String: Sum(
        r['due'] as int,
        r['n'] as int,
        r['last'] as String,
        r['written'] as int,
        r['paid'] as String?,
        r['first'] as String,
      ),
  };

  // --- waiting for the cloud ---

  int get waiting => _db.select('SELECT COUNT(*) AS n FROM docs WHERE rev > pushed').first['n'] as int;

  List<Doc> unsent([int limit = 200]) => [
    for (final r in _db.select('SELECT kind, id, json, rev FROM docs WHERE rev > pushed LIMIT ?', [limit]))
      _doc(r['kind'] as String, r['id'] as String, r),
  ];

  /// Marks what was sent. A doc changed while it was on its way stays waiting, because its rev has moved on.
  void sent(List<Doc> docs) => _all(() {
    for (final d in docs) {
      _db.execute('UPDATE docs SET pushed = max(pushed, ?) WHERE kind = ? AND id = ?', [d.rev, d.kind, d.id]);
    }
  });

  void sendAllAgain() => _db.execute('UPDATE docs SET pushed = 0');

  /// Puts a khata from the cloud in place of the one on this phone.
  void replaceWith(List<Doc> docs) => _all(() {
    _db.execute('DELETE FROM docs');
    for (final d in docs) {
      _put(d, fromCloud: true);
    }
  });

  String? note(String key) {
    final r = _db.select('SELECT v FROM meta WHERE k = ?', [key]);
    return r.isEmpty ? null : r.first['v'] as String;
  }

  void setNote(String key, String value) =>
      _db.execute('INSERT INTO meta VALUES (?, ?) ON CONFLICT (k) DO UPDATE SET v = excluded.v', [key, value]);
}
