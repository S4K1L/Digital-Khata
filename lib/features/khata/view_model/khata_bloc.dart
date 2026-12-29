import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/view_model/journal_listener.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/customer_repository.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/repositories/journal.dart';

sealed class KhataEvent {
  const KhataEvent();
}

class EntryCrossed extends KhataEvent {
  const EntryCrossed(this.entry, this.crossed);
  final String entry;
  final bool crossed;
}

class EntryDayMoved extends KhataEvent {
  const EntryDayMoved(this.entry, this.by);
  final String entry;
  final int by;
}

class _KhataRead extends KhataEvent {
  const _KhataRead();
}

class KhataState {
  const KhataState({required this.customer, required this.pages, required this.sum, required this.today});

  /// Null for a khata that is not there.
  final Customer? customer;

  /// Oldest first.
  final List<Entry> pages;
  final Sum? sum;
  final String today;
  int get due => sum?.due ?? 0;
}

/// One customer's book: its pages, the due, and changes to a page.
class KhataBloc extends Bloc<KhataEvent, KhataState> with ReadsJournal {
  KhataBloc(this.id, CustomerRepository customers, this._entries, Journal journal)
    : super(_read(id, customers, _entries)) {
    Entry entry(String e) => _entries.pages(id).firstWhere((x) => x.id == e);
    on<EntryCrossed>((e, emit) => _entries.cross(entry(e.entry), e.crossed));
    on<EntryDayMoved>((e, emit) => _entries.moveDay(entry(e.entry), e.by));
    on<_KhataRead>((e, emit) => emit(_read(id, customers, _entries)));
    readAgainOn(journal, () => const _KhataRead());
  }

  final String id;
  final EntryRepository _entries;

  /// The page just written, given once, so the book can turn to it.
  String? takeFresh() {
    final f = _entries.fresh;
    _entries.fresh = null;
    return f;
  }

  static KhataState _read(String id, CustomerRepository customers, EntryRepository entries) => KhataState(
    customer: customers.find(id),
    pages: entries.pages(id),
    sum: entries.sum(id),
    today: entries.today,
  );
}
