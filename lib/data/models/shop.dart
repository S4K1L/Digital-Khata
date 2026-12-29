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
