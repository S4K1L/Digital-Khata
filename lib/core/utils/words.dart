import '../../data/models/models.dart';

const _monthsBn = ['জানু', 'ফেব্রু', 'মার্চ', 'এপ্রিল', 'মে', 'জুন', 'জুলাই', 'আগস্ট', 'সেপ্টে', 'অক্টো', 'নভে', 'ডিসে'];
const _monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// The goods every new shop starts with. Prices are left empty: each shop sets its own.
const starterGoods = <(String, String, String, Unit)>[
  ('rice', 'চাল', 'Rice', Unit.kg),
  ('oil', 'তেল', 'Oil', Unit.l),
  ('sugar', 'চিনি', 'Sugar', Unit.kg),
  ('dal', 'ডাল', 'Lentils', Unit.kg),
  ('egg', 'ডিম', 'Eggs', Unit.pc),
  ('onion', 'পেঁয়াজ', 'Onion', Unit.kg),
  ('soap', 'সাবান', 'Soap', Unit.pc),
  ('biscuit', 'বিস্কুট', 'Biscuits', Unit.pc),
  ('salt', 'লবণ', 'Salt', Unit.kg),
];

/// Names of the other built-in pictures, used to choose one from a typed name.
const picNames = <String, (String, String)>{
  'rice': ('চাল', 'Rice'),
  'oil': ('তেল', 'Oil'),
  'sugar': ('চিনি', 'Sugar'),
  'dal': ('ডাল', 'Lentils'),
  'egg': ('ডিম', 'Eggs'),
  'onion': ('পেঁয়াজ', 'Onion'),
  'soap': ('সাবান', 'Soap'),
  'biscuit': ('বিস্কুট', 'Biscuits'),
  'salt': ('লবণ', 'Salt'),
  'potato': ('আলু', 'Potato'),
  'milk': ('দুধ', 'Milk'),
  'tea': ('চা', 'Tea'),
  'flour': ('আটা', 'Flour'),
  'chili': ('মরিচ', 'Chilli'),
  'bread': ('পাউরুটি', 'Bread'),
  'drink': ('কোক', 'Soft drink'),
  'wash': ('গুঁড়া সাবান', 'Washing powder'),
  'paste': ('টুথপেস্ট', 'Toothpaste'),
  'noodle': ('নুডলস', 'Noodles'),
  'candle': ('মোমবাতি', 'Candle'),
  'garlic': ('রসুন', 'Garlic'),
};

String picFor(String name) {
  final n = name.trim().toLowerCase();
  for (final p in picNames.entries) {
    if (p.value.$1 == n || p.value.$2.toLowerCase() == n) return p.key;
  }
  return letterPic;
}

/// Everything that depends on the language: digits, money, dates and fixed words.
class Words {
  const Words(this.bangla);
  final bool bangla;

  String call(String bn, String en) => bangla ? bn : en;

  String digits(Object s) => bangla
      ? '$s'.replaceAllMapped(RegExp(r'\d'), (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x30 + 0x09E6))
      : '$s';

  /// 1,25,000 as written in Bangladesh.
  String group(int n) {
    final s = '$n';
    if (s.length <= 3) return digits(s);
    final head = s.substring(0, s.length - 3).replaceAllMapped(RegExp(r'\B(?=(\d\d)+$)'), (_) => ',');
    return digits('$head,${s.substring(s.length - 3)}');
  }

  /// The amount without its sign; colour and words say which way it goes.
  String taka(int poisha) {
    final p = poisha.abs(), rest = p % 100;
    return '৳${group(p ~/ 100)}${rest == 0 ? '' : digits('.${'$rest'.padLeft(2, '0')}')}';
  }

  String qty(int milli) {
    if (milli % 1000 == 0) return digits(milli ~/ 1000);
    return digits((milli / 1000).toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), ''));
  }

  String unit(Unit u) => switch (u) {
    Unit.kg => call('কেজি', 'kg'),
    Unit.l => call('লিটার', 'L'),
    Unit.pc => call('টি', 'pc'),
  };

  String priceOfOne(Unit u) => switch (u) {
    Unit.kg => call('১ কেজির দাম', 'Price of 1 kg'),
    Unit.l => call('১ লিটারের দাম', 'Price of 1 L'),
    Unit.pc => call('১টির দাম', 'Price of 1 pc'),
  };

  String method(Method m) => switch (m) {
    Method.cash => call('হাতে', 'Cash'),
    Method.bkash => call('বিকাশ', 'bKash'),
    Method.nagad => call('নগদ', 'Nagad'),
    Method.bank => call('ব্যাংক', 'Bank'),
  };

  /// A product or line name. A line written with only a price has none.
  String name(String bn, String en) {
    final n = call(bn, en);
    return n.isEmpty ? call('মাল', 'Goods') : n;
  }

  String day(String date, {String? today, bool year = false}) {
    final p = date.split('-').map(int.parse).toList();
    final d = '${digits(p[2])} ${call(_monthsBn[p[1] - 1], _monthsEn[p[1] - 1])}${year ? ' ${digits(p[0])}' : ''}';
    return date == today ? '${call('আজ', 'Today')}, $d' : d;
  }

  String dueWord(int due) => due > 0
      ? call('বাকি', 'owes')
      : due < 0
      ? call('জমা', 'advance')
      : call('বাকি নেই', 'all paid');

  /// Said aloud, and shown as a caption.
  String spoken(String name, int due) {
    final n = group(due.abs() ~/ 100);
    if (due > 0) return call('$name, বাকি $n টাকা', '$name owes $n taka');
    if (due < 0) return call('$name, জমা আছে $n টাকা', '$name has $n taka in advance');
    return call('$name, কোনো বাকি নেই', '$name owes nothing');
  }
}

String dayOf(DateTime d) => '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

String shiftDay(String date, int by) {
  final p = date.split('-').map(int.parse).toList();
  return dayOf(DateTime.utc(p[0], p[1], p[2] + by));
}
