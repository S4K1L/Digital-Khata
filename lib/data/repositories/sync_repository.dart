import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/cloud_service.dart';
import '../services/local_store.dart';

enum Safety {
  /// This build has no cloud.
  none,

  /// Copied, but only to a nameless account: it cannot come back on another phone.
  untied,

  /// Tied to Google, with entries still to send.
  waiting,
  safe,
}

/// Sends what changed on the phone to the cloud, whenever it can. The app never waits for it.
class SyncRepository {
  SyncRepository(this.store, this.remote, {this.patience = const Duration(seconds: 25)});

  final Store store;
  final Remote? remote;
  final Duration patience;

  Timer? _soon, _later;
  final _changes = StreamController<void>.broadcast(sync: true);

  /// Fires whenever [safety] or [lastCopy] may have changed.
  Stream<void> get changes => _changes.stream;

  void _changed() {
    if (!_changes.isClosed) _changes.add(null);
  }
  Future<bool>? _running;

  Safety get safety {
    final r = remote;
    if (r == null) return Safety.none;
    if (!r.linked || _bringing) return Safety.untied;
    return store.waiting == 0 ? Safety.safe : Safety.waiting;
  }

  /// A khata is on its way from Google. Nothing may be sent until it has arrived,
  /// or this phone's khata would be mixed into that one.
  bool get _bringing => store.note('bringing') == 'yes';

  DateTime? get lastCopy => DateTime.tryParse(store.note('lastCopy') ?? '');

  /// Called after every change. Several quick changes go together.
  void nudge() {
    if (remote == null) return;
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 4), copy);
  }

  /// True if everything has been sent.
  Future<bool> copy() => _running ??= _copy().whenComplete(() => _running = null);

  Future<bool> _copy() async {
    final r = remote;
    if (r == null || _bringing) return false;
    _later?.cancel();
    try {
      await r.signInQuietly().timeout(patience);
      if (store.note('cloudUser') != r.uid) {
        store.sendAllAgain();
        store.setNote('cloudUser', r.uid!);
      }
      for (var docs = store.unsent(); docs.isNotEmpty; docs = store.unsent()) {
        if (_bringing) return false;
        await r.send(docs).timeout(patience);
        store.sent(docs);
      }
      store.setNote('lastCopy', DateTime.now().toIso8601String());
      _changed();
      return true;
    } catch (e) {
      debugPrint('Copy will be tried again: $e');
      _later = Timer(const Duration(minutes: 5), copy);
      _changed();
      return false;
    }
  }

  /// Ties the khata to Google. False means that account already has a khata, and nothing was changed.
  Future<bool> tie() async {
    if (_bringing) return false;
    final done = await remote!.link();
    if (done) unawaited(copy());
    _changed();
    return done;
  }

  /// Brings the khata of a Google account to this phone, in place of the one here.
  /// False if the account has none; then this phone's khata is kept and becomes that account's.
  Future<bool> bringBack() async {
    final r = remote!, before = r.uid, unfinished = _bringing;
    store.setNote('bringing', 'yes');
    await _running;
    try {
      await r.switchToGoogle();
    } catch (_) {
      if (r.uid == before && !unfinished) store.setNote('bringing', 'no');
      rethrow;
    }
    final docs = await r.fetchAll();
    final found = docs.any((d) => d.kind == Doc.customers || d.kind == Doc.entries || d.kind == Doc.wants);
    if (found) {
      store.replaceWith(docs);
      store.setNote('cloudUser', r.uid!);
      store.setNote('lastCopy', DateTime.now().toIso8601String());
      store.setNote('bringing', 'no');
    } else {
      store.setNote('bringing', 'no');
      unawaited(copy());
    }
    _changed();
    return found;
  }

  void dispose() {
    _soon?.cancel();
    _later?.cancel();
    _changes.close();
  }
}
