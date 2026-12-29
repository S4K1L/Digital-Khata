import 'typed_numbers.dart';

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
