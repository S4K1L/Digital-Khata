import 'package:digital_khata/data/models/models.dart';
import 'package:digital_khata/core/utils/words.dart';
import 'package:flutter_test/flutter_test.dart';

Entry goods(List<Line> lines, {int paid = 0, String id = 'e', int at = 0, String date = '2026-12-29'}) =>
    Entry(id: id, customer: 'c', kind: Kind.goods, lines: lines, paid: paid, date: date, writtenAt: at);
Entry money(int taka, {int at = 0}) =>
    Entry(id: 'm$at', customer: 'c', kind: Kind.money, amount: taka * 100, date: '2026-12-29', writtenAt: at);

void main() {
  test("Rahim's khata adds up to 710", () {
    final pages = [
      goods([const Line(price: 45000)]),
      money(200),
      goods([const Line(price: 66000)], paid: 20000),
    ];
    expect(pages.fold(0, (a, e) => a + e.left), 71000);
  });

  test('part quantities are exact and totals round to a whole taka', () {
    expect(const Line(qty: 2500, price: 9000).total, 22500);
    expect(const Line(qty: 250, price: 13000).total, 3250);
    expect(goods([const Line(qty: 250, price: 13000)]).total, 3300);
    expect(goods([const Line(qty: 333, price: 10000)]).total, 3300);
    expect(sumLines(List.filled(3, const Line(qty: 100, price: 333))), 100);
  });

  test('each kind moves the due its own way', () {
    expect(goods([const Line(price: 9900)], paid: 9900).left, 0);
    expect(money(500).left, -50000);
    const open = Entry(id: 'o', customer: 'c', kind: Kind.opening, amount: 120000, date: '2026-12-01', writtenAt: 0);
    expect(open.left, 120000);
    expect(open.got, 0);
  });

  test('editing keeps the old version, crossing out counts as nothing and can be taken back', () {
    final e = goods([const Line(price: 10000)], paid: 5000);
    final f = e.edit(paid: 10000, at: 9);
    expect(f.left, 0);
    expect(f.was.single['paid'], 5000);
    expect(f.was.single.containsKey('was'), isFalse);
    final x = f.edit(crossed: true, at: 10);
    expect([x.left, x.got, x.total], [0, 0, 10000]);
    expect(x.edit(crossed: false, at: 11).got, 10000);
    var many = e;
    for (var i = 0; i < 30; i++) {
      many = many.edit(paid: i, at: i);
    }
    expect(many.was.length, 10);
  });

  test('an entry survives being saved', () {
    final e = goods([
      const Line(good: 'rice', bn: 'চাল', en: 'Rice', unit: Unit.kg, pic: 'rice', qty: 2500, price: 7000),
    ], paid: 100).edit(paid: 200, at: 5);
    expect(Entry.fromJson('e', e.toJson()).toJson(), e.toJson());
  });

  test('asks about a repeated entry or a huge one, and stays quiet otherwise', () {
    final past = [money(100, at: 1), money(200, at: 200000), money(150, at: 400000)];
    expect(doubt(money(150, at: 430000), past), Doubt.twice);
    expect(doubt(money(150, at: 900000), past), isNull);
    expect(doubt(money(50000, at: 900000), past), Doubt.tooBig);
    expect(doubt(money(50000, at: 900000), past.take(2).toList()), isNull);
  });

  test('money, quantities and dates in both languages', () {
    const bn = Words(true), en = Words(false);
    expect(en.taka(12500000), '৳1,25,000');
    expect(en.taka(100000000), '৳10,00,000');
    expect(en.taka(-71050), '৳710.50');
    expect(bn.taka(71000), '৳৭১০');
    expect(en.qty(2500), '2.5');
    expect(en.qty(250), '0.25');
    expect(bn.qty(10000), '১০');
    expect(en.day('2026-12-29', today: '2026-12-29'), 'Today, 29 Dec');
    expect(bn.day('2026-12-20'), '২০ ডিসে');
    expect(shiftDay('2027-01-01', -1), '2026-12-31');
    expect([milli('2.5'), milli('.'), poisha('140')], [2500, 0, 14000]);
  });

  test('finding a customer by name or number, in either digits', () {
    const c = Customer(id: 'c', name: 'রহিম', tel: '01555-010101', createdAt: 0);
    expect(c.matches('রহি'), isTrue);
    expect(c.matches('০১৫৫৫০'), isTrue);
    expect(c.matches('করিম'), isFalse);
  });
}
