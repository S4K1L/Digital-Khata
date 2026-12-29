import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/goods_repository.dart';
import '../../../data/repositories/journal.dart';
import '../view_model/goods_bloc.dart';
import 'good_form.dart';
import 'widgets/good_tile.dart';

/// All products, to change or add.
class GoodsScreen extends StatelessWidget {
  const GoodsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => GoodsBloc(c.read<GoodsRepository>(), c.read<Journal>()),
      child: BlocBuilder<GoodsBloc, GoodsState>(builder: _screen),
    );
  }

  Widget _screen(BuildContext context, GoodsState state) {
    final t = context.t;
    return Sheet(
      top: TopBar(t('আমার মাল', 'My goods')),
      foot: MainButton(icon: 'plus', text: t('নতুন মাল', 'New product'), onTap: () => push(context, const GoodForm())),
      children: [
        Text(t('নাম, দাম বা ছবি বদলাতে মালে চাপ দিন।', 'Press a product to change its name, price or picture.')),
        TileGrid([
          for (final g in state.selling)
            GoodTile(
              g,
              price: g.price == 0 ? t('দাম দিন', 'Set price') : t.taka(g.price),
              onTap: () => push(context, GoodForm(old: g)),
            ),
        ]),
      ],
    );
  }
}
