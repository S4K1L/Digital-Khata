import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';


/// Speaking and listening. The phone's own engines are used; tests use a silent one.
abstract class VoiceService {
  Future<void> speak(String text, {required bool bangla});

  /// Null if the phone cannot listen now.
  Future<String?> listen({required bool bangla});
}

/// The phone's own voice and ears.
class PhoneVoice implements VoiceService {
  final _mouth = FlutterTts();
  final _ear = SpeechToText();

  @override
  Future<void> speak(String text, {required bool bangla}) async {
    try {
      for (final lang in bangla ? const ['bn-BD', 'bn-IN'] : const ['en-GB', 'en-US']) {
        if (await _mouth.isLanguageAvailable(lang) == true) {
          await _mouth.setLanguage(lang);
          await _mouth.setSpeechRate(.45);
          await _mouth.speak(text);
          return;
        }
      }
    } catch (e) {
      debugPrint('No voice: $e'); // the caption is on screen either way
    }
  }

  @override
  Future<String?> listen({required bool bangla}) async {
    final heard = Completer<String?>();
    void done(String? s) => heard.isCompleted ? null : heard.complete(s);
    try {
      final ok = await _ear.initialize(onError: (e) => done(null), onStatus: (_) {});
      if (!ok) return null;
      await _ear.listen(
        onResult: (r) => r.finalResult ? done(r.recognizedWords) : null,
        listenOptions: SpeechListenOptions(
          localeId: bangla ? 'bn_BD' : 'en_US',
          partialResults: false,
          cancelOnError: true,
          listenFor: const Duration(seconds: 8),
          pauseFor: const Duration(seconds: 3),
        ),
      );
      return await heard.future.timeout(const Duration(seconds: 11), onTimeout: () => null);
    } catch (e) {
      debugPrint('No mic: $e');
      return null;
    } finally {
      unawaited(_ear.stop().catchError((_) {}));
    }
  }
}
