import 'dart:async';
import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_state.dart';
import 'cloud.dart';
import 'pin.dart';
import 'store.dart';
import 'ui/more.dart';
import 'ui/parts.dart';
import 'ui/shelf.dart';
import 'voice.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationSupportDirectory();
  await Directory(dir.path).create(recursive: true);
  final state = AppState(
    Store.open(p.join(dir.path, 'khata.db')),
    remote: await FirebaseRemote.start(),
    vault: PhoneVault(),
  );
  runApp(KhataApp(state: state, voice: PhoneVoice(), locked: await state.pin.isSet()));
}

class KhataApp extends StatefulWidget {
  const KhataApp({super.key, required this.state, required this.voice, this.locked = false});
  final AppState state;
  final Voice voice;
  final bool locked;
  @override
  State<KhataApp> createState() => _KhataAppState();
}

class _KhataAppState extends State<KhataApp> with WidgetsBindingObserver {
  late bool _locked = widget.locked;
  DateTime? _left;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState now) async {
    if (now == AppLifecycleState.paused) {
      _left = DateTime.now();
      if (widget.state.store.waiting > 0) unawaited(widget.state.copier.copy());
    }
    if (now == AppLifecycleState.resumed) {
      if (widget.state.store.waiting > 0) widget.state.copier.nudge();
      final away = _left == null ? Duration.zero : DateTime.now().difference(_left!);
      if (away > const Duration(minutes: 2) && await widget.state.pin.isSet() && mounted) setState(() => _locked = true);
    }
  }

  @override
  Widget build(BuildContext context) => AppScope(
    state: widget.state,
    child: VoiceScope(
      voice: widget.voice,
      child: Builder(
        builder: (context) {
          final s = AppState.of(context);
          return MaterialApp(
            title: s.t('ডিজিটাল খাতা', 'Digital Khata'),
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              fontFamily: 'Anek',
              colorScheme: ColorScheme.fromSeed(seedColor: C.brown),
              scaffoldBackgroundColor: C.ground,
              textTheme: TextTheme(bodyMedium: ts(18, 500, C.ink)),
            ),
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Stack(
                children: [
                  Offstage(offstage: _locked, child: child),
                  if (_locked)
                    Material(
                      child: Overlay.wrap(child: PinScreen(onOpen: () => setState(() => _locked = false))),
                    ),
                  const NoteView(),
                ],
              ),
            ),
            home: s.shop.ready ? const HomeScreen() : const CoverScreen(),
          );
        },
      ),
    ),
  );
}

/// The short message at the top, with Undo when there is something to take back.
class NoteView extends StatefulWidget {
  const NoteView({super.key});
  @override
  State<NoteView> createState() => _NoteViewState();
}

class _NoteViewState extends State<NoteView> {
  Timer? _hide;
  AppState? _state;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = AppState.read(context);
    if (s == _state) return;
    _state?.note.removeListener(_changed);
    _state = s..note.addListener(_changed);
  }

  void _changed() {
    _hide?.cancel();
    final n = _state!.note.value;
    if (n != null) {
      _hide = Timer(Duration(seconds: n.undo ? 9 : 5), () => _state!.note.value = null);
      SemanticsService.sendAnnouncement(View.of(context), n.text, TextDirection.ltr);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _hide?.cancel();
    _state?.note.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), n = s.note.value;
    if (n == null) return const SizedBox();
    return Positioned(
      left: 12,
      right: 12,
      top: MediaQuery.paddingOf(context).top + 66,
      child: Material(
        color: const Color(0xFF1D2F22),
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
          child: DefaultTextStyle.merge(
            style: ts(18, 600, Colors.white),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Ic(n.icon, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(child: Text(n.text)),
                  if (n.undo)
                    Tap(
                      onTap: s.undo,
                      color: const Color(0xFFFFD978),
                      ink: C.goldInk,
                      radius: 12,
                      pad: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(s.t('ফেরত নিন', 'Undo'), style: ts(18, 800)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
