import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/models.dart';
import '../../data/services/notice_service.dart';
import '../utils/words.dart';
import '../view_model/shop_bloc.dart';

/// The shop's settings and wording, from anywhere in the widget tree.
extension ShopContext on BuildContext {
  /// Use in build: the widget rebuilds when the shop changes.
  Shop get shop => watch<ShopBloc>().state.shop;
  Words get t => watch<ShopBloc>().state.t;

  /// Use in callbacks.
  Shop get readShop => read<ShopBloc>().state.shop;
  Words get readT => read<ShopBloc>().state.t;

  NoticeService get notices => read<NoticeService>();
}
