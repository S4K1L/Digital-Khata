import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/pin_repository.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../data/repositories/sync_repository.dart';
import '../../../data/services/notice_service.dart';
import '../view_model/pin_cubit.dart';

/// Asks for the PIN, or sets a new one by asking twice.
class PinScreen extends StatelessWidget {
  const PinScreen({super.key, this.setting = false, this.onOpen});
  final bool setting;

  /// Given when this is the lock at the door, instead of closing the screen.
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (c) => PinCubit(c.read<PinRepository>(), c.read<SyncRepository>(), c.read<NoticeService>(), c.read<ShopRepository>(), setting: setting),
    child: BlocConsumer<PinCubit, PinState>(
      listenWhen: (a, b) => b.opened && !a.opened,
      listener: (context, _) => onOpen == null ? Navigator.pop(context, true) : onOpen!(),
      builder: _screen,
    ),
  );

  Widget _screen(BuildContext context, PinState state) {
    final t = context.t, main = C.main(context.shop), pin = context.read<PinCubit>();
    return AnnotatedRegion(
      value: darkIcons,
      child: Scaffold(
        backgroundColor: C.ground,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(26, 20, 26, 16),
                  child: Column(
                    children: [
                      Ic('lock', size: 52, color: main),
                      const SizedBox(height: 10),
                      Text(
                        !setting
                            ? t('গোপন নম্বর দিন', 'Enter your PIN')
                            : !state.again
                            ? t('৪ সংখ্যার নম্বর বাছুন', 'Choose 4 digits')
                            : t('নম্বরটা আবার দিন', 'Enter them again'),
                        textAlign: TextAlign.center,
                        style: ts(26, 700),
                      ),
                      const SizedBox(height: 16),
                      Semantics(
                        label: '${t.digits(state.typed.length)}/${t.digits(4)}',
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < 4; i++)
                              Container(
                                width: 22,
                                height: 22,
                                margin: const EdgeInsets.symmetric(horizontal: 9),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i < state.typed.length ? main : null,
                                  border: Border.all(color: main, width: 3),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 46,
                        child: Center(
                          child: Text(state.wrong ?? '', textAlign: TextAlign.center, style: ts(17, 700, C.red)),
                        ),
                      ),
                      Pad(onKey: pin.press, height: 64),
                      const SizedBox(height: 10),
                      if (!setting)
                        Tap(onTap: pin.forgot, ink: C.brown, child: Text(t('নম্বর ভুলে গেছি', 'I forgot it'))),
                    ],
                  ),
                ),
              ),
              if (onOpen == null)
                RoundIcon('back', label: t('পেছনে', 'Back'), onTap: () => Navigator.maybePop(context)),
            ],
          ),
        ),
      ),
    );
  }
}
