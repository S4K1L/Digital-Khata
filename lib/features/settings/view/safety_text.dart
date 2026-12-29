import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/sync_repository.dart';
import '../view_model/sync_bloc.dart';

/// The title, the line under it and the colour of the safe copy sign.
(String, String, Color) safetyText(Words t, SyncState sync) {
  final last = sync.lastCopy;
  final when = last == null
      ? ''
      : t(
          'শেষ কপি ${t.day(dayOf(last), today: sync.today)}',
          'Last copy ${t.day(dayOf(last), today: sync.today)}',
        );
  return switch (sync.safety) {
    Safety.none => (t('খাতা শুধু এই ফোনে', 'Only on this phone'), t('অনলাইন কপি এখনো চালু হয়নি', 'Online copy is not set up yet'), C.amber),
    Safety.untied => (t('খাতা এখনো বাঁধা হয়নি', 'Not tied to you yet'), t('ফোন হারালে খাতা হারাবে। চাপ দিন।', 'A lost phone means a lost khata. Press here.'), C.amber),
    Safety.waiting => (t('কিছু লেখা কপি হয়নি', 'Some entries are not copied yet'), t('ইন্টারনেট পেলে নিজেই হবে', 'It happens by itself with internet'), C.amber),
    Safety.safe => (t('খাতা নিরাপদ আছে', 'Your khata is safe'), when, C.green),
  };
}
