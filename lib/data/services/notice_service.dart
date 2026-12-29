import 'dart:async';

/// The short message at the top of the screen.
class Note {
  const Note(this.text, {this.undo = false, this.icon = 'tick'});
  final String text, icon;
  final bool undo;
}

/// Carries messages from anywhere in the app to the one place that shows them.
class NoticeService {
  final _notes = StreamController<Note?>.broadcast();
  Stream<Note?> get notes => _notes.stream;

  void say(String text, {bool undo = false, String icon = 'tick'}) => _notes.add(Note(text, undo: undo, icon: icon));

  /// Something is missing or did not work.
  void warn(String text) => say(text, icon: 'ban');

  void clear() => _notes.add(null);

  void dispose() => _notes.close();
}
