import 'package:material_ui/material_ui.dart';

import '../core/widgets/widgets.dart';
import '../data/repositories/customer_repository.dart';
import '../data/repositories/entry_repository.dart';
import '../data/repositories/goods_repository.dart';
import '../data/repositories/journal.dart';
import '../data/repositories/pin_repository.dart';
import '../data/repositories/shop_repository.dart';
import '../data/repositories/sync_repository.dart';
import '../data/repositories/want_repository.dart';
import '../data/services/notice_service.dart';
import '../data/services/voice_service.dart';
import '../features/home/view/home_screen.dart';
import '../features/lock/view/pin_screen.dart';
import '../features/lock/view_model/lock_bloc.dart';
import '../features/notice/view/notice_view.dart';
import '../features/notice/view_model/notice_bloc.dart';
import '../features/onboarding/view/cover_screen.dart';
import '../features/settings/view_model/sync_bloc.dart';
import 'dependencies.dart';

/// Puts the repositories and the app-wide view models above every screen.
class KhataApp extends StatelessWidget {
  const KhataApp({super.key, required this.app, required this.voice, this.locked = false});
  final Dependencies app;
  final VoiceService voice;
  final bool locked;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<Journal>.value(value: app.journal),
      RepositoryProvider<ShopRepository>.value(value: app.shop),
      RepositoryProvider<CustomerRepository>.value(value: app.customers),
      RepositoryProvider<EntryRepository>.value(value: app.entries),
      RepositoryProvider<GoodsRepository>.value(value: app.goods),
      RepositoryProvider<WantRepository>.value(value: app.wants),
      RepositoryProvider<SyncRepository>.value(value: app.sync),
      RepositoryProvider<PinRepository>.value(value: app.pin),
      RepositoryProvider<NoticeService>.value(value: app.notices),
      RepositoryProvider<VoiceService>.value(value: voice),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ShopBloc(app.shop, app.journal)),
        // Listens from the start, so no message is missed.
        BlocProvider(lazy: false, create: (_) => NoticeBloc(app.notices, app.journal, app.shop)),
        BlocProvider(create: (_) => SyncBloc(app)),
        BlocProvider(create: (_) => LockBloc(app.pin, app.sync, locked: locked)),
      ],
      child: const _AppView(),
    ),
  );
}

class _AppView extends StatefulWidget {
  const _AppView();
  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> with WidgetsBindingObserver {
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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lock = context.read<LockBloc>();
    if (state == AppLifecycleState.paused) lock.add(const LockAppPaused());
    if (state == AppLifecycleState.resumed) lock.add(const LockAppResumed());
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t, ready = context.shop.ready, locked = context.watch<LockBloc>().state.locked;
    return MaterialApp(
      title: t('ডিজিটাল খাতা', 'Digital Khata'),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Anek',
        colorScheme: ColorScheme.fromSeed(seedColor: C.brown),
        scaffoldBackgroundColor: C.ground,
        textTheme: TextTheme(bodyMedium: ts(18, 500, C.ink)),
      ),
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: AnnotatedRegion(
          value: lightIcons,
          child: Stack(
            children: [
              Offstage(offstage: locked, child: child),
              if (locked)
                Material(
                  child: Overlay.wrap(child: PinScreen(onOpen: () => context.read<LockBloc>().add(const LockOpened()))),
                ),
              const NoticeView(),
            ],
          ),
        ),
      ),
      home: ready ? const HomeScreen() : const CoverScreen(),
    );
  }
}
