import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/view_model/journal_listener.dart';
import '../../../app/dependencies.dart';
import '../../../data/repositories/sync_repository.dart';

sealed class SyncEvent {
  const SyncEvent();
}

class SyncTieRequested extends SyncEvent {
  const SyncTieRequested();
}

class SyncCopyRequested extends SyncEvent {
  const SyncCopyRequested();
}

/// Bring the Google account's khata here, in place of this one.
class SyncBringBackRequested extends SyncEvent {
  const SyncBringBackRequested();
}

class _SyncRead extends SyncEvent {
  const _SyncRead();
}

class SyncState {
  const SyncState({
    required this.safety,
    required this.lastCopy,
    required this.hasRemote,
    required this.khatas,
    required this.today,
    this.accountTaken = 0,
  });
  final Safety safety;
  final DateTime? lastCopy;
  final bool hasRemote;
  final int khatas;
  final String today;

  /// Goes up each time tying failed because that account already has a khata.
  final int accountTaken;
}

class SyncBloc extends Bloc<SyncEvent, SyncState> with ReadsJournal {
  SyncBloc(this._app) : super(_read(_app, 0)) {
    final notices = _app.notices, sync = _app.sync;
    void failed(Object e) {
      addError(e);
      final t = _app.shop.words;
      notices.warn(t('হলো না। ইন্টারনেট দেখে আবার চেষ্টা করুন।', 'It did not work. Check the internet and try again.'));
    }

    on<_SyncRead>((e, emit) => emit(_read(_app, state.accountTaken)));
    on<SyncTieRequested>((e, emit) async {
      try {
        final done = await sync.tie();
        final t = _app.shop.words;
        if (done) return notices.say(t('খাতা Google দিয়ে বাঁধা হয়েছে', 'The khata is tied to Google'));
        emit(_read(_app, state.accountTaken + 1));
      } catch (e) {
        failed(e);
      }
    });
    on<SyncCopyRequested>((e, emit) async {
      final done = await sync.copy(), t = _app.shop.words;
      notices.say(done ? t('সব কপি হয়েছে', 'Everything is copied') : t('ইন্টারনেট নেই। পরে নিজেই হবে।', 'No internet. It will happen by itself later.'));
    });
    on<SyncBringBackRequested>((e, emit) async {
      var t = _app.shop.words;
      notices.say(t('খাতা আনা হচ্ছে…', 'Bringing the khata…'));
      try {
        final found = await _app.bringBack();
        t = _app.shop.words;
        notices.say(found ? t('খাতা এসে গেছে', 'The khata is here') : t('এই Google অ্যাকাউন্টে কোনো খাতা নেই', 'This Google account has no khata'));
      } catch (e) {
        failed(e);
      }
    });
    _syncSub = sync.changes.listen((_) => add(const _SyncRead()));
    readAgainOn(_app.journal, () => const _SyncRead());
  }

  final Dependencies _app;
  late final StreamSubscription<void> _syncSub;

  static SyncState _read(Dependencies app, int accountTaken) => SyncState(
    safety: app.sync.safety,
    lastCopy: app.sync.lastCopy,
    hasRemote: app.sync.remote != null,
    khatas: app.customers.all.length,
    today: app.entries.today,
    accountTaken: accountTaken,
  );

  @override
  Future<void> close() {
    _syncSub.cancel();
    return super.close();
  }
}
