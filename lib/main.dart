import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/dependencies.dart';
import 'data/services/cloud_service.dart';
import 'data/services/local_store.dart';
import 'data/services/vault_service.dart';
import 'data/services/voice_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationSupportDirectory();
  await Directory(dir.path).create(recursive: true);
  final app = Dependencies(
    Store.open(p.join(dir.path, 'khata.db')),
    remote: await FirebaseRemote.start(),
    vault: PhoneVault(),
  );
  runApp(KhataApp(app: app, voice: PhoneVoice(), locked: await app.pin.isSet()));
}
