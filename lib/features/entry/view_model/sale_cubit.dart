import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/words.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/repositories/goods_repository.dart';
import '../../../data/repositories/journal.dart';

/// Whether they paid for the goods.
enum Paid { nothing, some, all }

/// Goods being written, before they are saved.
class SaleState {
  const SaleState({
    this.lines = const [],
    this.paid,
    this.typedPaid = '',
    this.name = '',
    this.qty = '1',
    this.price = '',
    this.unit = Unit.pc,
    this.typing = false,
    this.onQty = false,
    this.untouched = true,
    this.paidUntouched = true,
    this.page = 0,
    this.nameSet = 0,
    this.selling = const [],
    this.typed,
  });

  final List<Line> lines;
  final Paid? paid;
  final String typedPaid;

  // The line being typed.
  final String name, qty, price;
  final Unit unit;
  final bool typing, onQty, untouched, paidUntouched;

  /// The page of picture buttons.
  final int page;

  /// Goes up when [name] is changed by the app, so the text box follows.
  final int nameSet;
  final List<Good> selling;

  /// The typed line, once it has a quantity and a price.
  final Line? typed;

  int get total => sumLines([...lines, ?typed]);
  int get linesTotal => sumLines(lines);
  int get paidNow => switch (paid) {
    Paid.all => linesTotal,
    Paid.some => poisha(typedPaid).clamp(0, linesTotal),
    _ => 0,
  };

  SaleState copyWith({
    List<Line>? lines,
    Paid? paid,
    String? typedPaid,
    String? name,
    String? qty,
    String? price,
    Unit? unit,
    bool? typing,
    bool? onQty,
    bool? untouched,
    bool? paidUntouched,
    int? page,
    int? nameSet,
    List<Good>? selling,
    required Line? typed,
  }) => SaleState(
    lines: lines ?? this.lines,
    paid: paid ?? this.paid,
    typedPaid: typedPaid ?? this.typedPaid,
    name: name ?? this.name,
    qty: qty ?? this.qty,
    price: price ?? this.price,
    unit: unit ?? this.unit,
    typing: typing ?? this.typing,
    onQty: onQty ?? this.onQty,
    untouched: untouched ?? this.untouched,
    paidUntouched: paidUntouched ?? this.paidUntouched,
    page: page ?? this.page,
    nameSet: nameSet ?? this.nameSet,
    selling: selling ?? this.selling,
    typed: typed,
  );
}

/// A cubit, not a bloc: the screen must know the result of a press at once.
class SaleCubit extends Cubit<SaleState> {
  SaleCubit(this.customer, this._entries, this._goods, Journal journal, {this.old})
    : super(_start(old, _goods)) {
    _journalSub = journal.changes.listen((_) => _emit(state.copyWith(selling: _goods.selling, typed: state.typed)));
  }

  static const perPage = 8;

  final String customer;
  final Entry? old;
  final EntryRepository _entries;
  final GoodsRepository _goods;
  late final StreamSubscription<void> _journalSub;

  static SaleState _start(Entry? old, GoodsRepository goods) {
    var s = SaleState(lines: [...?old?.lines], selling: goods.selling);
    if (old == null) return s;
    final paid = old.paid <= 0
        ? Paid.nothing
        : old.paid >= old.total
        ? Paid.all
        : Paid.some;
    s = s.copyWith(paid: paid, typedPaid: paid == Paid.some ? '${old.paid ~/ 100}' : '', typed: null);
    // A page with only a price opens where only a price was typed.
    if (old.lines case [final l] when l.bn.isEmpty) {
      s = s.copyWith(typing: true, qty: const Words(false).qty(l.qty), price: '${l.price ~/ 100}', unit: l.unit, lines: [], typed: null);
      s = s.copyWith(typed: _line(s, goods));
    }
    return s;
  }

  static Line? _line(SaleState s, GoodsRepository goods) {
    final q = milli(s.qty), p = poisha(s.price), n = s.name.trim();
    if (q <= 0 || p <= 0) return null;
    final g = n.isEmpty ? null : goods.named(n);
    return Line(good: g?.id, bn: g?.bn ?? n, en: g?.en ?? n, unit: s.unit, pic: g?.pic ?? picFor(n), qty: q, price: p);
  }

  void _emit(SaleState s) {
    if (!isClosed) emit(s);
  }

  /// Emits a change and works out the typed line again.
  void _change(SaleState s) => _emit(s.copyWith(typed: _line(s, _goods)));

  void _lines(List<Line> lines) => _change(state.copyWith(lines: lines, typed: state.typed));
  List<Line> _with(int i, Line l) => [...state.lines]..[i] = l;

  // --- pictures ---

  /// Returns true if the new line still needs a price.
  bool pick(Good g) {
    final i = state.lines.indexWhere((l) => l.good == g.id);
    if (i >= 0) {
      _lines(_with(i, state.lines[i].copyWith(qty: state.lines[i].qty + 1000)));
      return false;
    }
    _lines([Line.of(g), ...state.lines]);
    return g.price == 0;
  }

  void setPrice(int i, int price) => _lines(_with(i, state.lines[i].copyWith(price: price)));
  void setQty(int i, int qty) => _lines(_with(i, state.lines[i].copyWith(qty: qty)));

  void step(int i, int by) {
    final q = state.lines[i].qty + by;
    q <= 0 ? _lines([...state.lines]..removeAt(i)) : setQty(i, q);
  }

  void showPage(int page) => _change(state.copyWith(page: page, typed: state.typed));

  /// Shows the page where the newest product is.
  void showLastPage() => showPage((_goods.selling.length - 1) ~/ perPage);

  // --- typing ---

  void setTyping(bool typing) {
    if (!typing) keep();
    _change(state.copyWith(typing: typing, typed: state.typed));
  }

  void setName(String name) => _change(state.copyWith(name: name, typed: state.typed));

  void useKnown(Good g, String name) => _change(state.copyWith(
    name: name,
    nameSet: state.nameSet + 1,
    unit: g.unit,
    price: g.price == 0 ? '' : '${g.price ~/ 100}',
    onQty: true,
    untouched: true,
    typed: state.typed,
  ));

  void nextUnit() => _change(state.copyWith(unit: Unit.values[(state.unit.index + 1) % Unit.values.length], typed: state.typed));

  void selectField({required bool qty}) => _change(state.copyWith(onQty: qty, untouched: true, typed: state.typed));

  /// [next] is the number pad's rule for what a key does to the text.
  void key(String k, String Function(String now, String key, {bool dot}) next) {
    final now = state.onQty ? state.qty : state.price;
    final v = next(state.untouched && k != 'x' ? '' : now, k, dot: state.onQty);
    _change(state.copyWith(qty: state.onQty ? v : null, price: state.onQty ? null : v, untouched: false, typed: state.typed));
  }

  /// Moves the typed line into the list. A new name also becomes a picture button for next time.
  void keep() {
    var l = state.typed;
    var lines = state.lines;
    if (l != null) {
      if (l.good == null && l.bn.isNotEmpty) {
        final g = _goods.draft(name: l.bn, unit: l.unit, price: l.price, pic: l.pic);
        if (g != null) {
          _goods.save(g);
          l = Line.of(g, qty: l.qty);
        }
      }
      lines = [l, ...lines];
    }
    _change(state.copyWith(lines: lines, name: '', qty: '1', price: '', unit: Unit.pc, nameSet: state.nameSet + 1, typed: null));
  }

  void keepAndType() {
    keep();
    selectField(qty: false);
  }

  // --- paying ---

  void choosePaid(Paid p) => _change(state.copyWith(paid: p, paidUntouched: true, typed: state.typed));

  void paidKey(String k, String Function(String now, String key, {bool dot}) next) => _change(state.copyWith(
    typedPaid: next(state.paidUntouched && k != 'x' ? '' : state.typedPaid, k),
    paidUntouched: false,
    typed: state.typed,
  ));

  // --- writing ---

  Entry draft() => old == null
      ? _entries.newGoods(customer, state.lines, state.paidNow)
      : old!.edit(lines: List.of(state.lines), paid: state.paidNow, at: _entries.ms);

  /// Something to ask once before writing a new page.
  Doubt? doubtOf(Entry e) => doubt(e, _entries.pages(customer));

  void save(Entry e) => old == null ? _entries.add(e) : _entries.change(e);

  @override
  Future<void> close() {
    _journalSub.cancel();
    return super.close();
  }
}
