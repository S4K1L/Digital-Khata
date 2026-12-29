import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../settings/view/bring_back.dart';
import '../../settings/view_model/sync_bloc.dart';
import 'setup_screen.dart';

const _logo =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 80"><path d="M60 22Q38 8 8 14v52q30-6 52 8 22-14 52-8V14Q82 8 60 22z" fill="#f3d690"/>'
    '<path d="M60 22v52" stroke="#6b2f1c" stroke-width="2.5"/><path d="M18 27q18-3 32 4M18 39q18-3 32 4M18 51q18-3 32 4M70 31q14-7 32-4M70 43q14-7 32-4M70 55q14-7 32-4" stroke="#a9743a" stroke-width="2.5" fill="none"/></svg>';

/// The closed book, shown on the first opening.
class CoverScreen extends StatelessWidget {
  const CoverScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t, shop = context.shop, hasCloud = context.watch<SyncBloc>().state.hasRemote;
    return Scaffold(
      body: Leather(
        color: C.cover(shop, 0),
        child: SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(26, 12, 12, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x88E7B987), width: 2),
            ),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 60, 14, 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            SvgPicture.string(_logo, width: 138, excludeFromSemantics: true),
                            const SizedBox(height: 14),
                            Text(
                              t('ডিজিটাল খাতা', 'Digital Khata'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Baloo',
                                fontVariations: [FontVariation('wght', 800)],
                                fontWeight: FontWeight.w800,
                                fontSize: 44,
                                height: 1.15,
                                color: Color(0xFFF8DFA6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              t('দোকানের বাকির হিসাব, এক জায়গায়', 'Your shop’s dues, in one place'),
                              textAlign: TextAlign.center,
                              style: ts(20, 500, const Color(0xFFFBEED0)),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const SizedBox(height: 40),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final (bn, name) in [(true, 'বাংলা'), (false, 'English')])
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 5),
                                    child: Tap(
                                      onTap: () => context.read<ShopBloc>().add(ShopSaved(shop.copyWith(bangla: bn))),
                                      selected: shop.bangla == bn,
                                      border: const Color(0xFFF3D690),
                                      color: shop.bangla == bn ? const Color(0xFFF3D690) : Colors.transparent,
                                      ink: shop.bangla == bn ? C.goldInk : const Color(0xFFF8DFA6),
                                      height: 52,
                                      width: 112,
                                      child: Text(name, style: ts(18, 700)),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            GoldButton(
                              text: t('খাতা খুলুন', 'Open the khata'),
                              onTap: () => push(context, const SetupScreen()),
                            ),
                            if (hasCloud)
                              Tap(
                                onTap: () => bringBackKhata(context),
                                ink: const Color(0xFFFBEED0),
                                child: Text(t('আমার আগের খাতা আছে', 'I already have a khata')),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
