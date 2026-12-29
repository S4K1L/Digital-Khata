import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/journal.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../data/services/notice_service.dart';

sealed class NoticeEvent {
  const NoticeEvent();
}

class NoticeDismissed extends NoticeEvent {
  const NoticeDismissed();
}

class UndoPressed extends NoticeEvent {
  const UndoPressed();
}

class _NoticeArrived extends NoticeEvent {
  const _NoticeArrived(this.note);
  final Note? note;
}

class NoticeState {
  const NoticeState(this.note);
  final Note? note;
}

class NoticeBloc extends Bloc<NoticeEvent, NoticeState> {
  NoticeBloc(NoticeService notices, Journal journal, ShopRepository shop) : super(const NoticeState(null)) {
    on<_NoticeArrived>((e, emit) => emit(NoticeState(e.note)));
    on<NoticeDismissed>((e, emit) => emit(const NoticeState(null)));
    on<UndoPressed>((e, emit) {
      if (!journal.undo()) return;
      final t = shop.words;
      notices.say(t('ফেরত নেওয়া হয়েছে', 'Taken back'));
    });
    _sub = notices.notes.listen((n) => add(_NoticeArrived(n)));
  }

  late final StreamSubscription<Note?> _sub;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
