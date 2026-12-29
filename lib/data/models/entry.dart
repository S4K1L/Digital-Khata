import 'enums.dart';
import 'line.dart';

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
    kind: pickEnum(Kind.values, j['kind'], Kind.goods),
    lines: [for (final l in j['lines'] as List? ?? const []) Line.fromJson(Map<String, Object?>.from(l as Map))],
    amount: (j['amount'] as num? ?? 0).toInt(),
    paid: (j['paid'] as num? ?? 0).toInt(),
    method: pickEnum(Method.values, j['method'], Method.cash),
    date: '${j['date']}',
    writtenAt: (j['writtenAt'] as num? ?? 0).toInt(),
    editedAt: (j['editedAt'] as num?)?.toInt(),
    crossed: j['crossed'] == true,
    gone: j['gone'] == true,
    was: [for (final w in j['was'] as List? ?? const []) Map<String, Object?>.from(w as Map)],
  );
}
