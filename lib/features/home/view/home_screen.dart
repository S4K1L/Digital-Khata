import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../settings/view/settings_tab.dart';
import '../../shelf/view/shelf_tab.dart';
import '../../to_buy/view/buy_tab.dart';
import '../../today/view/today_tab.dart';

/// The three main places: the shelf, today and settings.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final t = context.t, main = C.main(context.shop);
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (done, _) => done ? null : setState(() => _tab = 0),
      child: Scaffold(
        backgroundColor: C.ground,
        body: IndexedStack(index: _tab, children: const [ShelfTab(), TodayTab(), BuyTab(), SettingsTab()]),
        bottomNavigationBar: Material(
          color: C.foot,
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                for (final (i, icon, text) in [
                  (0, 'book', t('খাতা', 'Khata')),
                  (1, 'sum', t('আজকের হিসাব', 'Today')),
                  (2, 'cart', t('কিনতে হবে', 'To buy')),
                  (3, 'gear', t('সেটিংস', 'Settings')),
                ])
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(width: 4, color: i == _tab ? main : C.foot)),
                      ),
                      child: Tap(
                        onTap: () => setState(() => _tab = i),
                        selected: i == _tab,
                        radius: 0,
                        height: 62,
                        ink: i == _tab ? main : const Color(0xFF665141),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Ic(icon, color: i == _tab ? main : const Color(0xFF665141)),
                            FittedBox(child: Text(text, style: ts(15, i == _tab ? 800 : 600))),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
