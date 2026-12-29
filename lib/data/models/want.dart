import 'enums.dart';

/// Something the shop needs to buy. It never touches a customer's due.
class Want {
  const Want({
    required this.id,
    required this.name,
    this.unit = Unit.pc,
    this.qty = 1000,
    this.cost = 0,
    this.pic = letterPic,
    this.bought = false,
    required this.addedAt,
  });

  final String id, name, pic;
  final Unit unit;

  /// Thousandths of the unit.
  final int qty;

  /// Poisha paid for the whole quantity. 0 means not known yet. The selling price is kept with the product.
  final int cost;
  final int addedAt;
  final bool bought;

  /// Poisha paid for one unit.
  int get each => qty <= 0 ? 0 : (cost * 1000 / qty).round();

  Want copyWith({String? name, Unit? unit, int? qty, int? cost, String? pic, bool? bought}) => Want(
    id: id,
    name: name ?? this.name,
    unit: unit ?? this.unit,
    qty: qty ?? this.qty,
    cost: cost ?? this.cost,
    pic: pic ?? this.pic,
    bought: bought ?? this.bought,
    addedAt: addedAt,
  );

  Map<String, Object?> toJson() => {
    'name': name, 'unit': unit.name, 'qty': qty, 'cost': cost, 'pic': pic, 'bought': bought, 'addedAt': addedAt, //
  };

  factory Want.fromJson(String id, Map<String, Object?> j) => Want(
    id: id,
    name: '${j['name'] ?? ''}',
    unit: pickEnum(Unit.values, j['unit'], Unit.pc),
    qty: (j['qty'] as num? ?? 1000).toInt(),
    // Items written before the total was asked for hold the price of one unit instead.
    cost: (j['cost'] as num?)?.toInt() ?? ((j['qty'] as num? ?? 1000) * (j['price'] as num? ?? 0) / 1000).round(),
    pic: '${j['pic'] ?? letterPic}',
    bought: j['bought'] == true,
    addedAt: (j['addedAt'] as num? ?? 0).toInt(),
  );
}
