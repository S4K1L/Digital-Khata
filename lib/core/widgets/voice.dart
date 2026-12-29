import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/voice_service.dart';
import 'context.dart';

/// Shows the words as a caption, and reads them aloud if the shop wants that.
void sayAloud(BuildContext context, String text) {
  final shop = context.readShop;
  context.notices.say(text, icon: 'say');
  if (shop.voice) context.read<VoiceService>().speak(text, bangla: shop.bangla);
}

/// Listens and writes what was heard into a text box.
Future<void> fillByVoice(BuildContext context, TextEditingController into, [ValueChanged<String>? then]) async {
  final t = context.readT, notices = context.notices, bangla = context.readShop.bangla;
  notices.say(t('এখন বলুন…', 'Speak now…'), icon: 'mic');
  final heard = await context.read<VoiceService>().listen(bangla: bangla);
  if (heard == null) return notices.warn(t('মাইক এখন চলছে না। লিখে দিন।', 'The mic is not working now. Please type.'));
  notices.clear();
  if (heard.isEmpty || !context.mounted) return;
  into.text = heard;
  then?.call(heard);
}
