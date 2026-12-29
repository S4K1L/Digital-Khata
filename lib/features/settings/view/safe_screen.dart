import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/sync_repository.dart';
import '../view_model/sync_bloc.dart';
import 'bring_back.dart';
import 'safety_text.dart';

class SafeScreen extends StatelessWidget {
  const SafeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SyncBloc, SyncState>(
      // The Google account already holds a khata, so ask which one to keep.
      listenWhen: (a, b) => b.accountTaken > a.accountTaken,
      listener: (context, _) => bringBackKhata(context),
      builder: _screen,
    );
  }

  Widget _screen(BuildContext context, SyncState state) {
    final t = context.t, safety = state.safety, sync = context.read<SyncBloc>();
    final (title, _, color) = safetyText(t, state);
    final tied = safety == Safety.safe || safety == Safety.waiting;
    return Sheet(
      top: TopBar(t('খাতার কপি', 'Safe copy')),
      children: [
        const SizedBox(height: 40),
        Center(child: Ic('cloud', size: 84, color: color)),
        Text(title, textAlign: TextAlign.center, style: ts(26, 700)),
        Text(
          switch (safety) {
            Safety.none => t('এই অ্যাপে অনলাইন কপি এখনো চালু হয়নি। লেখা সব এই ফোনেই আছে।', 'The online copy is not set up in this app yet. Every entry is on this phone.'),
            Safety.untied => t('Google অ্যাকাউন্ট দিয়ে একবার বেঁধে রাখুন। তখন নতুন ফোনেও খাতা পাবেন।', 'Tie it to your Google account once. Then it can come back on a new phone.'),
            _ => t('ফোন হারালেও খাতা হারাবে না। ইন্টারনেট পেলে কপি নিজে নিজে হয়।', 'Even if the phone is lost, the khata is not. Copies are made by themselves when there is internet.'),
          },
          textAlign: TextAlign.center,
          style: ts(19),
        ),
        const SizedBox(height: 24),
        if (safety == Safety.untied)
          MainButton(icon: 'lock', text: t('Google দিয়ে বাঁধুন', 'Tie to Google'), onTap: () => sync.add(const SyncTieRequested())),
        if (tied)
          RowButton(
            icon: 'cloud',
            text: t('এখনই কপি রাখুন', 'Copy now'),
            onTap: () => sync.add(const SyncCopyRequested()),
          ),
        if (safety == Safety.untied)
          RowButton(icon: 'book', text: t('পুরনো খাতা এই ফোনে আনুন', 'Bring my khata to this phone'), onTap: () => bringBackKhata(context)),
      ],
    );
  }
}
