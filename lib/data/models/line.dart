import 'enums.dart';
import 'good.dart';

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
    unit: pickEnum(Unit.values, j['unit'], Unit.pc),
    pic: '${j['pic'] ?? letterPic}',
    qty: (j['qty'] as num? ?? 0).toInt(),
    price: (j['price'] as num? ?? 0).toInt(),
  );
}

/// Adds lines and rounds to a whole taka, as shops do.
int sumLines(Iterable<Line> lines) => (lines.fold(0, (a, l) => a + l.total) + 50) ~/ 100 * 100;
