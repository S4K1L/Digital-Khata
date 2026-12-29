import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../view_model/sync_bloc.dart';

/// Brings a khata from the shopkeeper's Google account to this phone, asking first if one would be replaced.
Future<void> bringBackKhata(BuildContext context) async {
  final sync = context.read<SyncBloc>(), t = context.readT, n = sync.state.khatas;
  if (!sync.state.hasRemote) return context.notices.warn(t('অনলাইন কপি এখনো চালু হয়নি', 'Online copy is not set up yet'));
  if (n > 0) {
    final ok = await sure(
      context,
      t('এই ফোনের ${t.digits(n)}টি খাতা মুছে যাবে', 'The $n khatas on this phone will be replaced'),
      more: t('Google-এ রাখা খাতা এখানে আসবে। এটা আর ফেরানো যায় না।', 'The khata kept with Google comes here instead. This cannot be undone.'),
      yes: t('হ্যাঁ, আনুন', 'Yes, bring it'),
      no: t('না, থাক', 'No, keep these'),
    );
    if (!ok) return;
  }
  sync.add(const SyncBringBackRequested());
}
