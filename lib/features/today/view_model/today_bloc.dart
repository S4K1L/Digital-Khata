import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/view_model/journal_listener.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/customer_repository.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/repositories/journal.dart';

sealed class TodayEvent {
  const TodayEvent();
}

class _TodayRead extends TodayEvent {
  const _TodayRead();
}

class SlowPayer {
  const SlowPayer(this.customer, this.due, this.lastPaid);
  final Customer customer;
  final int due;
  final String? lastPaid;
}

class TodayState {
  const TodayState(this.sums, this.slow, this.date);
  final Today sums;
  final List<SlowPayer> slow;
  final String date;
}

class TodayBloc extends Bloc<TodayEvent, TodayState> with ReadsJournal {
  TodayBloc(CustomerRepository customers, EntryRepository entries, Journal journal) : super(_read(customers, entries)) {
    on<_TodayRead>((e, emit) => emit(_read(customers, entries)));
    readAgainOn(journal, () => const _TodayRead());
  }

  static TodayState _read(CustomerRepository customers, EntryRepository entries) => TodayState(
    entries.todaySums,
    [for (final c in customers.slowPayers) SlowPayer(c, entries.due(c.id), entries.sum(c.id)!.lastPaid)],
    entries.today,
  );
}
