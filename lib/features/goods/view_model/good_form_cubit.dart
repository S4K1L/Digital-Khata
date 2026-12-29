import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/goods_repository.dart';

/// Adding or changing one product. A cubit, not a bloc: the screen that asked gets the saved product back at once.
class GoodFormCubit extends Cubit<void> {
  GoodFormCubit(this._goods) : super(null);

  final GoodsRepository _goods;

  /// Null if another product already has the name. Nothing is written then.
  Good? save({Good? old, required String name, required Unit unit, required int price, required String pic}) {
    final g = _goods.draft(old: old, name: name, unit: unit, price: price, pic: pic);
    if (g != null) _goods.save(g);
    return g;
  }

  void stopSelling(Good g) => _goods.stopSelling(g);
}
