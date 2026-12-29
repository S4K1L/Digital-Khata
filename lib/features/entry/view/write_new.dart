import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../khata/view/khata_screen.dart';

/// Writes a new page, asking once if it looks like a slip of the finger.
Future<void> writeNew(BuildContext context, Entry e, Doubt? odd, VoidCallback save) async {
  final t = context.readT;
  if (odd != null) {
    final ok = await sure(
      context,
      odd == Doubt.tooBig ? '${t.taka(e.total)}?' : t('একই লেখা আবার?', 'The same entry again?'),
      more: odd == Doubt.tooBig
          ? t('এটা অন্য দিনের চেয়ে অনেক বেশি।', 'This is much more than usual.')
          : t('এইমাত্র ${t.taka(e.total)} লেখা হয়েছে।', '${t.taka(e.total)} was written just now.'),
      yes: t('হ্যাঁ, লিখুন', 'Yes, write it'),
      no: t('না, ফিরে যাই', 'No, go back'),
    );
    if (!ok) return;
  }
  if (!context.mounted) return;
  Navigator.popUntil(context, ModalRoute.withName(KhataScreen.route));
  save();
}
