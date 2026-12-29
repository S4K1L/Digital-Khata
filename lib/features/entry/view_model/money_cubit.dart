import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/entry_repository.dart';

class MoneyState {
  const MoneyState({required this.typed, required this.method, this.untouched = true});
  final String typed;
  final Method method;
  final bool untouched;
  int get amount => poisha(typed);
}

/// Money given, or the amount of an earlier due being corrected.
class MoneyCubit extends Cubit<MoneyState> {
  MoneyCubit(this.customer, this._entries, {this.old})
    : before = _entries.due(customer) - (old?.left ?? 0),
      super(MoneyState(typed: old == null ? '' : '${old.amount ~/ 100}', method: old?.method ?? Method.cash));

  final String customer;
  final Entry? old;
  final EntryRepository _entries;

  /// The due without this page.
  final int before;

  bool get opening => old?.kind == Kind.opening;
  int get after => opening ? before + state.amount : before - state.amount;

  void quick(int taka) => emit(MoneyState(typed: '$taka', method: state.method));

  void choose(Method m) => emit(MoneyState(typed: state.typed, method: m, untouched: state.untouched));

  void key(String k, String Function(String now, String key, {bool dot}) next) => emit(
    MoneyState(typed: next(state.untouched && k != 'x' ? '' : state.typed, k), method: state.method, untouched: false),
  );

  Entry draft() => old == null
      ? _entries.newMoney(customer, state.amount, state.method)
      : old!.edit(amount: state.amount, method: state.method, at: _entries.ms);

  Doubt? doubtOf(Entry e) => doubt(e, _entries.pages(customer));

  void save(Entry e) => old == null ? _entries.add(e) : _entries.change(e);
}
