import 'enums.dart';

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
    unit: pickEnum(Unit.values, j['unit'], Unit.pc),
    price: (j['price'] as num? ?? 0).toInt(),
    pic: '${j['pic'] ?? letterPic}',
    order: (j['order'] as num? ?? 0).toInt(),
    hidden: j['hidden'] == true,
  );
}
