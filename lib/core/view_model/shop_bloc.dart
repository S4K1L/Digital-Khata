import 'package:flutter_bloc/flutter_bloc.dart';

import 'journal_listener.dart';
import '../../core/utils/words.dart';
import '../../data/models/models.dart';
import '../../data/repositories/journal.dart';
import '../../data/repositories/shop_repository.dart';

sealed class ShopEvent {
  const ShopEvent();
}

class ShopSaved extends ShopEvent {
  const ShopSaved(this.shop);
  final Shop shop;
}

/// The first questions are answered.
class ShopBegun extends ShopEvent {
  const ShopBegun(this.name);
  final String name;
}

class PageTurningSwitchedOff extends ShopEvent {
  const PageTurningSwitchedOff();
}

class _ShopRead extends ShopEvent {
  const _ShopRead();
}

class ShopState {
  const ShopState(this.shop, {required this.flat});
  final Shop shop;
  final bool flat;
  Words get t => Words(shop.bangla);
}

class ShopBloc extends Bloc<ShopEvent, ShopState> with ReadsJournal {
  ShopBloc(ShopRepository repository, Journal journal) : super(ShopState(repository.shop, flat: repository.flat)) {
    on<ShopSaved>((e, emit) => repository.save(e.shop));
    on<ShopBegun>((e, emit) => repository.begin(e.name));
    on<PageTurningSwitchedOff>((e, emit) => repository.setFlat());
    on<_ShopRead>((e, emit) => emit(ShopState(repository.shop, flat: repository.flat)));
    readAgainOn(journal, () => const _ShopRead());
  }
}
