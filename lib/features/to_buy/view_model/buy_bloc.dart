import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/view_model/journal_listener.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/goods_repository.dart';
import '../../../data/repositories/journal.dart';
import '../../../data/repositories/want_repository.dart';

sealed class BuyEvent {
  const BuyEvent();
}

class WantSaved extends BuyEvent {
  const WantSaved({this.old, required this.name, required this.unit, required this.qty, required this.cost, this.sell = 0});
  final Want? old;
  final String name;
  final Unit unit;
  final int qty, cost, sell;
}

class WantTicked extends BuyEvent {
  const WantTicked(this.want);
  final Want want;
}

class WantsRemoved extends BuyEvent {
  const WantsRemoved(this.wants);
  final List<Want> wants;
}

class _BuyRead extends BuyEvent {
  const _BuyRead();
}

class BuyState {
  const BuyState({required this.need, required this.bought, required this.cost, required this.selling, required this.today, required this.sells});

  /// The selling price of each item on the list, by its id. 0 where none is set.
  final Map<String, int> sells;
  final String today;
  final List<Want> need, bought;
  final int cost;

  /// Products the shop already sells, to suggest while typing.
  final List<Good> selling;
  bool get empty => need.isEmpty && bought.isEmpty;
}

class BuyBloc extends Bloc<BuyEvent, BuyState> with ReadsJournal {
  BuyBloc(this._wants, this._goods, Journal journal) : super(_read(_wants, _goods)) {
    on<WantSaved>((e, emit) => _wants.save(old: e.old, name: e.name, unit: e.unit, qty: e.qty, cost: e.cost, sell: e.sell));
    on<WantTicked>((e, emit) => _wants.tick(e.want));
    on<WantsRemoved>((e, emit) => _wants.remove(e.wants));
    on<_BuyRead>((e, emit) => emit(_read(_wants, _goods)));
    readAgainOn(journal, () => const _BuyRead());
  }

  final WantRepository _wants;
  final GoodsRepository _goods;

  int sellingPrice(String name, Unit unit) => _wants.sellingPrice(name, unit);

  Good? goodNamed(String name) => _goods.named(name);

  static BuyState _read(WantRepository wants, GoodsRepository goods) =>
      BuyState(need: wants.toBuy, bought: wants.bought, cost: wants.cost, selling: goods.selling, today: wants.today, sells: {for (final w in wants.all) w.id: wants.sellingPrice(w.name, w.unit)});
}
