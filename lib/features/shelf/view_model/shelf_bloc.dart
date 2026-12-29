import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/view_model/journal_listener.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/customer_repository.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/repositories/journal.dart';

sealed class ShelfEvent {
  const ShelfEvent();
}

class ShelfSearched extends ShelfEvent {
  const ShelfSearched(this.query);
  final String query;
}

class _ShelfRead extends ShelfEvent {
  const _ShelfRead();
}

class ShelfState {
  const ShelfState({required this.query, required this.found, required this.owed, required this.dues});
  final String query;
  final List<Customer> found;
  final int owed;
  final Map<String, int> dues;
}

class ShelfBloc extends Bloc<ShelfEvent, ShelfState> with ReadsJournal {
  ShelfBloc(CustomerRepository customers, EntryRepository entries, Journal journal)
    : super(_read(customers, entries, '')) {
    on<ShelfSearched>((e, emit) => emit(_read(customers, entries, e.query)));
    on<_ShelfRead>((e, emit) => emit(_read(customers, entries, state.query)));
    readAgainOn(journal, () => const _ShelfRead());
  }

  static ShelfState _read(CustomerRepository customers, EntryRepository entries, String query) {
    final found = customers.shelf(query);
    return ShelfState(
      query: query,
      found: found,
      owed: customers.everyoneOwes,
      dues: {for (final c in found) c.id: entries.due(c.id)},
    );
  }
}
