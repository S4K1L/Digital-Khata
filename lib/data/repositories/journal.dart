import 'dart:async';

import '../models/models.dart';
import '../services/local_store.dart';
import '../services/notice_service.dart';
import 'sync_repository.dart';

/// The one way anything is written. It keeps the last change for Undo and tells everyone to read again.
class Journal {
  Journal(this.store, this.sync, this.notices);

  final Store store;
  final SyncRepository sync;
  final NoticeService notices;

  final _changes = StreamController<void>.broadcast(sync: true);
  List<Doc>? _undo;

  /// Repositories listen first, to drop what they remember. View models listen after them.
  Stream<void> get changes => _changes.stream;

  void write(List<Doc> docs, {bool undo = false}) {
    if (undo) {
      // Something that did not exist before is marked as gone, so the cloud forgets it too.
      _undo = [for (final d in docs) store.get(d.kind, d.id) ?? Doc(d.kind, d.id, {...d.json, 'gone': true})];
    }
    store.put(docs);
    notices.clear();
    refresh();
    sync.nudge();
  }

  /// False if there was nothing to take back.
  bool undo() {
    final u = _undo;
    if (u == null) return false;
    _undo = null;
    write(u);
    return true;
  }

  /// The khata on the phone was replaced, so an old Undo must not be used.
  void forgetUndo() => _undo = null;

  void refresh() => _changes.add(null);

  void dispose() => _changes.close();
}
