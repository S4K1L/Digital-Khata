import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/sync_repository.dart';
import '../../goods/view/goods_screen.dart';
import '../../lock/view/pin_screen.dart';
import '../../lock/view_model/lock_bloc.dart';
import '../view_model/sync_bloc.dart';
import 'safe_screen.dart';
import 'safety_text.dart';
import 'shop_form.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t, shop = context.shop, bloc = context.read<ShopBloc>();
    final (title, sub, color) = safetyText(t, context.watch<SyncBloc>().state);
    void save(Shop s) => bloc.add(ShopSaved(s));
    Widget choice(String icon, String label, (bool, String) a, (bool, String) b, bool value, ValueChanged<bool> pick) => Row(
      children: [
        Ic(icon),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: ts(17, 700))),
        SizedBox(width: 196, child: Choices(of: [a, b], value: value, onPick: pick)),
      ],
    );
    return Sheet(
      top: TopBar(t('সেটিংস', 'Settings'), back: false),
      children: [
        Tap(
          onTap: () => push(context, const SafeScreen()),
          color: color,
          ink: Colors.white,
          radius: 16,
          height: 78,
          pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              const Ic('cloud', size: 38, color: Colors.white),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(title, style: ts(20, 700)), if (sub.isNotEmpty) Text(sub, style: ts(16))],
                ),
              ),
              const Ic('fwd', color: Colors.white),
            ],
          ),
        ),
        choice('globe', t('ভাষা', 'Language'), (true, 'বাংলা'), (false, 'English'), shop.bangla, (v) => save(shop.copyWith(bangla: v))),
        choice('say', t('পড়ে শোনাবে', 'Read aloud'), (true, t('হ্যাঁ', 'Yes')), (false, t('না', 'No')), shop.voice, (v) => save(shop.copyWith(voice: v))),
        choice('book', t('খাতার চেহারা', 'Khata look'), (false, t('চামড়া', 'Leather')), (true, t('হালখাতা', 'Halkhata')), shop.halkhata, (v) => save(shop.copyWith(halkhata: v))),
        RowButton(icon: 'bag', text: t('আমার মাল ও দাম', 'My goods and prices'), end: const Ic('fwd'), onTap: () => push(context, const GoodsScreen())),
        RowButton(icon: 'pen', text: t('দোকানের নাম ও ঠিকানা', 'Shop name and address'), end: const Ic('fwd'), onTap: () => push(context, const ShopForm())),
        RowButton(icon: 'lock', text: t('গোপন নম্বর (পিন)', 'PIN lock'), end: const Ic('fwd'), onTap: () => _pin(context)),
      ],
    );
  }

  Future<void> _pin(BuildContext context) async {
    final t = context.readT, lock = context.read<LockBloc>(), notices = context.notices, sync = context.read<SyncBloc>();
    if (await lock.hasPin()) {
      if (!context.mounted) return;
      final off = await sure(
        context,
        t('গোপন নম্বর বন্ধ করবেন?', 'Turn the PIN off?'),
        more: t('তখন যে কেউ এই ফোনে খাতা দেখতে পারবে।', 'Anyone holding this phone could then see the khata.'),
        yes: t('হ্যাঁ, বন্ধ করুন', 'Yes, turn it off'),
        no: t('না, থাক', 'No, keep it'),
      );
      if (!off || !context.mounted) return;
      final ok = await push<bool>(context, const PinScreen());
      if (ok != true) return;
      await lock.removePin();
      return notices.say(t('গোপন নম্বর বন্ধ হয়েছে', 'The PIN is off'));
    }
    // Without Google there would be no way back in after forgetting the PIN.
    final safety = sync.state.safety;
    if (safety == Safety.none || safety == Safety.untied) {
      return notices.warn(t('আগে খাতা Google দিয়ে বাঁধুন। নম্বর ভুললে তখন খোলা যাবে।', 'First tie the khata to Google, so a forgotten PIN can be reset.'));
    }
    if (context.mounted) await push(context, const PinScreen(setting: true));
  }
}
