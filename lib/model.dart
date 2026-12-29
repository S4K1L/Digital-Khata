/// The khata's rules. Money is whole poisha and quantity is thousandths, so nothing is ever a rounded decimal.
library;

enum Unit { kg, l, pc }

enum Kind { goods, money, opening }

enum Method { cash, bkash, nagad, bank }

const letterPic = 'abc';

T _pick<T extends Enum>(List<T> all, Object? name, T other) =>
    all.asNameMap()[name] ?? other;

class Good {
  const Good({
    required this.id,
    required this.bn,
    required this.en,
    this.unit = Unit.pc,
    this.price = 0,
    this.pic = letterPic,
    this.order = 0,
    this.hidden = false,
  });

  final String id, bn, en, pic;
  final Unit unit;

  /// Poisha for one unit. 0 means the shopkeeper has not set it yet.
  final int price;
  final int order;
  final bool hidden;

  bool named(String name) {
    final n = name.trim().toLowerCase();
    return n == bn.toLowerCase() || n == en.toLowerCase();
  }

  bool matches(String text) {
    final n = text.trim().toLowerCase();
    return n.isEmpty || bn.toLowerCase().contains(n) || en.toLowerCase().contains(n);
  }

  Good copyWith({String? bn, String? en, Unit? unit, int? price, String? pic, bool? hidden}) => Good(
    id: id,
    bn: bn ?? this.bn,
    en: en ?? this.en,
    unit: unit ?? this.unit,
    price: price ?? this.price,
    pic: pic ?? this.pic,
    order: order,
    hidden: hidden ?? this.hidden,
  );

  Map<String, Object?> toJson() => {
    'bn': bn, 'en': en, 'unit': unit.name, 'price': price, 'pic': pic, 'order': order, 'hidden': hidden, //
  };

  factory Good.fromJson(String id, Map<String, Object?> j) => Good(
    id: id,
    bn: '${j['bn'] ?? ''}',
    en: '${j['en'] ?? ''}',
    unit: _pick(Unit.values, j['unit'], Unit.pc),
    price: (j['price'] as num? ?? 0).toInt(),
    pic: '${j['pic'] ?? letterPic}',
    order: (j['order'] as num? ?? 0).toInt(),
    hidden: j['hidden'] == true,
  );
}

/// One kind of goods on a page. It keeps its own name and price, so old pages never change when a product does.
class Line {
  const Line({
    this.good,
    this.bn = '',
    this.en = '',
    this.unit = Unit.pc,
    this.pic = letterPic,
    this.qty = 1000,
    required this.price,
  });

  Line.of(Good g, {this.qty = 1000}) : good = g.id, bn = g.bn, en = g.en, unit = g.unit, pic = g.pic, price = g.price;

  final String? good;
  final String bn, en, pic;
  final Unit unit;

  /// Thousandths of the unit: 2500 is 2.5 kg.
  final int qty;
  final int price;

  int get total => (qty * price + 500) ~/ 1000;

  Line copyWith({int? qty, int? price}) =>
      Line(good: good, bn: bn, en: en, unit: unit, pic: pic, qty: qty ?? this.qty, price: price ?? this.price);

  Map<String, Object?> toJson() => {
    'good': good, 'bn': bn, 'en': en, 'unit': unit.name, 'pic': pic, 'qty': qty, 'price': price, //
  };

  factory Line.fromJson(Map<String, Object?> j) => Line(
    good: j['good'] as String?,
    bn: '${j['bn'] ?? ''}',
    en: '${j['en'] ?? ''}',
    unit: _pick(Unit.values, j['unit'], Unit.pc),
    pic: '${j['pic'] ?? letterPic}',
    qty: (j['qty'] as num? ?? 0).toInt(),
    price: (j['price'] as num? ?? 0).toInt(),
  );
}

/// Adds lines and rounds to a whole taka, as shops do.
int sumLines(Iterable<Line> lines) => (lines.fold(0, (a, l) => a + l.total) + 50) ~/ 100 * 100;

/// One page of a khata: goods taken, money given, or the due carried over from paper.
class Entry {
  const Entry({
    required this.id,
    required this.customer,
    required this.kind,
    this.lines = const [],
    this.amount = 0,
    this.paid = 0,
    this.method = Method.cash,
    required this.date,
    required this.writtenAt,
    this.editedAt,
    this.crossed = false,
    this.gone = false,
    this.was = const [],
  });

  final String id, customer;
  final Kind kind;
  final List<Line> lines;

  /// Money given, or the opening due. Goods use [lines].
  final int amount;

  /// Paid while taking goods.
  final int paid;
  final Method method;

  /// Local day, 2026-12-29.
  final String date;
  final int writtenAt;
  final int? editedAt;

  /// Crossed out: still readable, counts as nothing.
  final bool crossed;

  /// Undone right after writing: not shown at all.
  final bool gone;

  /// Earlier versions, oldest first.
  final List<Map<String, Object?>> was;

  int get total => kind == Kind.goods ? sumLines(lines) : amount;

  /// What this page adds to the due.
  int get left {
    if (crossed || gone) return 0;
    return switch (kind) {
      Kind.goods => total - paid,
      Kind.opening => amount,
      Kind.money => -amount,
    };
  }

  /// Money that reached the shopkeeper's hand.
  int get got {
    if (crossed || gone) return 0;
    return switch (kind) {
      Kind.goods => paid,
      Kind.opening => 0,
      Kind.money => amount,
    };
  }

  /// The same page with new content. The old content is kept in [was].
  Entry edit({List<Line>? lines, int? amount, int? paid, Method? method, String? date, bool? crossed, required int at}) {
    final old = toJson()..remove('was');
    final all = [...was, old];
    return Entry(
      id: id,
      customer: customer,
      kind: kind,
      lines: lines ?? this.lines,
      amount: amount ?? this.amount,
      paid: paid ?? this.paid,
      method: method ?? this.method,
      date: date ?? this.date,
      writtenAt: writtenAt,
      editedAt: at,
      crossed: crossed ?? this.crossed,
      was: all.length > 10 ? all.sublist(all.length - 10) : all,
    );
  }

  Map<String, Object?> toJson() => {
    'customer': customer,
    'kind': kind.name,
    'lines': [for (final l in lines) l.toJson()],
    'amount': amount,
    'paid': paid,
    'method': method.name,
    'date': date,
    'writtenAt': writtenAt,
    'editedAt': editedAt,
    'crossed': crossed,
    'gone': gone,
    'was': was,
  };

  factory Entry.fromJson(String id, Map<String, Object?> j) => Entry(
    id: id,
    customer: '${j['customer']}',
    kind: _pick(Kind.values, j['kind'], Kind.goods),
    lines: [for (final l in j['lines'] as List? ?? const []) Line.fromJson(Map<String, Object?>.from(l as Map))],
    amount: (j['amount'] as num? ?? 0).toInt(),
    paid: (j['paid'] as num? ?? 0).toInt(),
    method: _pick(Method.values, j['method'], Method.cash),
    date: '${j['date']}',
    writtenAt: (j['writtenAt'] as num? ?? 0).toInt(),
    editedAt: (j['editedAt'] as num?)?.toInt(),
    crossed: j['crossed'] == true,
    gone: j['gone'] == true,
    was: [for (final w in j['was'] as List? ?? const []) Map<String, Object?>.from(w as Map)],
  );
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.tel = '',
    this.face = 6,
    this.cover = 0,
    required this.createdAt,
    this.hidden = false,
    this.gone = false,
  });

  final String id, name, tel;
  final int face, cover, createdAt;
  final bool hidden, gone;

  bool matches(String text) {
    final n = text.trim().toLowerCase();
    if (n.isEmpty) return true;
    final digits = latinDigits(n).replaceAll(RegExp(r'\D'), '');
    return name.toLowerCase().contains(n) || digits.isNotEmpty && tel.replaceAll(RegExp(r'\D'), '').contains(digits);
  }

  Customer copyWith({String? name, String? tel, int? face, int? cover, bool? hidden}) => Customer(
    id: id,
    name: name ?? this.name,
    tel: tel ?? this.tel,
    face: face ?? this.face,
    cover: cover ?? this.cover,
    createdAt: createdAt,
    hidden: hidden ?? this.hidden,
  );

  Map<String, Object?> toJson() => {
    'name': name, 'tel': tel, 'face': face, 'cover': cover, 'createdAt': createdAt, 'hidden': hidden, 'gone': gone, //
  };

  factory Customer.fromJson(String id, Map<String, Object?> j) => Customer(
    id: id,
    name: '${j['name'] ?? ''}',
    tel: '${j['tel'] ?? ''}',
    face: (j['face'] as num? ?? 6).toInt(),
    cover: (j['cover'] as num? ?? 0).toInt(),
    createdAt: (j['createdAt'] as num? ?? 0).toInt(),
    hidden: j['hidden'] == true,
    gone: j['gone'] == true,
  );
}

class Shop {
  const Shop({
    this.name = '',
    this.address = '',
    this.bangla = true,
    this.halkhata = false,
    this.voice = true,
    this.ready = false,
  });

  final String name, address;
  final bool bangla, halkhata, voice;

  /// The first questions are done.
  final bool ready;

  Shop copyWith({String? name, String? address, bool? bangla, bool? halkhata, bool? voice, bool? ready}) => Shop(
    name: name ?? this.name,
    address: address ?? this.address,
    bangla: bangla ?? this.bangla,
    halkhata: halkhata ?? this.halkhata,
    voice: voice ?? this.voice,
    ready: ready ?? this.ready,
  );

  Map<String, Object?> toJson() => {
    'name': name, 'address': address, 'bangla': bangla, 'halkhata': halkhata, 'voice': voice, 'ready': ready, //
  };

  factory Shop.fromJson(Map<String, Object?> j) => Shop(
    name: '${j['name'] ?? ''}',
    address: '${j['address'] ?? ''}',
    bangla: j['bangla'] != false,
    halkhata: j['halkhata'] == true,
    voice: j['voice'] != false,
    ready: j['ready'] == true,
  );
}

enum Doubt { tooBig, twice }

/// Something to ask once before writing: ten times the usual amount, or the same page again within a minute.
Doubt? doubt(Entry fresh, List<Entry> before) {
  final same = before.where((e) => !e.crossed && e.kind == fresh.kind).toList();
  for (final e in same) {
    if ((fresh.writtenAt - e.writtenAt).abs() < 60000 && e.total == fresh.total && e.paid == fresh.paid) return Doubt.twice;
  }
  if (same.length < 3) return null;
  final sums = [for (final e in same) e.total]..sort();
  final usual = sums[sums.length ~/ 2];
  return usual > 0 && fresh.total > usual * 10 ? Doubt.tooBig : null;
}

String latinDigits(String s) =>
    s.replaceAllMapped(RegExp('[০-৯]'), (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x09E6 + 0x30));

/// "2.5" typed on the pad becomes 2500.
int milli(String typed) => ((double.tryParse(typed) ?? 0) * 1000).round();

/// "140" typed on the pad becomes 14000 poisha.
int poisha(String typed) => ((double.tryParse(typed) ?? 0) * 100).round();
