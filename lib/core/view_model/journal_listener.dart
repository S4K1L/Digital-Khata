import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/journal.dart';

/// For view models that show saved things: reads again whenever anything is written.
mixin ReadsJournal<E, S> on Bloc<E, S> {
  StreamSubscription<void>? _journalSub;

  void readAgainOn(Journal journal, E Function() event) => _journalSub = journal.changes.listen((_) => add(event()));

  @override
  Future<void> close() {
    _journalSub?.cancel();
    return super.close();
  }
}
