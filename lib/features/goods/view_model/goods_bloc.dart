import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/view_model/journal_listener.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/goods_repository.dart';
import '../../../data/repositories/journal.dart';

sealed class GoodsEvent {
  const GoodsEvent();
}

class GoodStopped extends GoodsEvent {
  const GoodStopped(this.good);
  final Good good;
}

class _GoodsRead extends GoodsEvent {
  const _GoodsRead();
}

class GoodsState {
  const GoodsState(this.selling);
  final List<Good> selling;
}

class GoodsBloc extends Bloc<GoodsEvent, GoodsState> with ReadsJournal {
  GoodsBloc(this._goods, Journal journal) : super(GoodsState(_goods.selling)) {
    on<GoodStopped>((e, emit) => _goods.stopSelling(e.good));
    on<_GoodsRead>((e, emit) => emit(GoodsState(_goods.selling)));
    readAgainOn(journal, () => const _GoodsRead());
  }

  final GoodsRepository _goods;
}
