import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../customer/view/customer_form.dart';
import '../../entry/view/money_screen.dart';
import '../../entry/view/sale_screen.dart';
import '../view_model/khata_bloc.dart';
import 'khata_scope.dart';
import 'list_screen.dart';
import 'remind_screen.dart';
import 'widgets/due_bar.dart';
import 'widgets/khata_page.dart';

/// One customer's open book.
class KhataScreen extends StatelessWidget {
  const KhataScreen(this.customer, {super.key, this.page});
  static const route = '/khata';
  final String customer;

  /// Which page to open at. The newest if not given.
  final String? page;
  @override
  Widget build(BuildContext context) => KhataScope(customer, builder: (_, state) => _KhataView(state, page: page));
}

class _KhataView extends StatefulWidget {
  const _KhataView(this.khata, {this.page});
  final KhataState khata;
  final String? page;
  @override
  State<_KhataView> createState() => _KhataState();
}

class _KhataState extends State<_KhataView> with SingleTickerProviderStateMixin {
  late final _move = AnimationController(vsync: this)..addListener(() => setState(() {}));
  final _keys = <String, GlobalKey>{};
  int _at = -1;

  // While a page is turning:
  int _dir = 0;
  ui.Image? _sheet;
  double _scale = 1, _width = 1;
  int _slow = 0;

  @override
  void dispose() {
    _move.dispose();
    _sheet?.dispose();
    super.dispose();
  }

  bool get _still => _dir == 0;

  /// Lifts a page: +1 towards newer, -1 towards older.
  bool _lift(int dir, int count) {
    if (!_still || _at + dir < 0 || _at + dir >= count) return false;
    final id = context.read<KhataBloc>().state.pages[dir > 0 ? _at : _at - 1].id;
    final page = _keys[id]?.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (page == null) return false;
    _scale = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 2.5);
    _width = page.size.width;
    final ui.Image picture;
    try {
      picture = page.toImageSync(pixelRatio: _scale);
    } catch (e) {
      debugPrint('Page changed without turning: $e');
      setState(() => _at += dir);
      return false;
    }
    _sheet?.dispose();
    _sheet = picture;
    _move.value = 0;
    setState(() => _dir = dir);
    return true;
  }

  Future<void> _settle(bool turn, Duration time) async {
    final watch = <int>[];
    void see(List<FrameTiming> all) => watch.addAll(all.map((f) => (f.buildDuration + f.rasterDuration).inMilliseconds));
    SchedulerBinding.instance.addTimingsCallback(see);
    await _move.animateTo(turn ? 1 : 0, duration: time, curve: Curves.easeInOut).orCancel.catchError((_) {});
    SchedulerBinding.instance.removeTimingsCallback(see);
    if (!mounted) return;
    setState(() {
      if (turn) _at += _dir;
      _dir = 0;
    });
    // A phone that cannot keep up three times in a row gets plain page changes from then on.
    if (watch.length > 4) {
      _slow = watch.fold(0, (a, b) => a + b) / watch.length > 34 ? _slow + 1 : 0;
      if (_slow >= 3) context.read<ShopBloc>().add(const PageTurningSwitchedOff());
    }
  }

  bool get _plain => context.read<ShopBloc>().state.flat || MediaQuery.disableAnimationsOf(context);

  void _turn(int dir, int count) {
    if (_plain) {
      if (_at + dir >= 0 && _at + dir < count) setState(() => _at += dir);
    } else if (_lift(dir, count)) {
      _settle(true, const Duration(milliseconds: 560));
    }
  }

  /// Turns to the new page once the screen that wrote it has gone. Until then, or while the book is still opening, it is not painted.
  Future<void> _turnWhenSeen() async {
    final route = ModalRoute.of(context), over = route?.secondaryAnimation;
    do {
      await SchedulerBinding.instance.endOfFrame;
    } while (mounted && (route?.animation?.isCompleted == false || over?.isDismissed == false || !TickerMode.valuesOf(context).enabled));
    if (mounted) _turn(1, context.read<KhataBloc>().state.pages.length);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t, pages = widget.khata.pages, n = pages.length;
    final c = widget.khata.customer;
    if (c == null) return const Scaffold(backgroundColor: C.ground);
    if (_at < 0) {
      final asked = pages.indexWhere((e) => e.id == widget.page);
      _at = asked < 0 ? n - 1 : asked;
    }
    // A page was just written: show the one before it, then turn to it.
    final still = _still && (ModalRoute.of(context)?.isCurrent ?? true);
    if (still ? context.read<KhataBloc>().takeFresh() : null case final id?) {
      final i = pages.indexWhere((e) => e.id == id);
      if (i > 0) {
        _at = i - 1;
        _turnWhenSeen();
      } else if (i == 0) {
        _at = 0;
      }
    }
    if (_at >= n) _at = n - 1;
    if (_at < 0 && n > 0) _at = 0;

    // Neighbours are laid out underneath, so their picture is ready the moment a page lifts.
    final top = _dir > 0 ? _at + 1 : _at;
    final near = [for (final i in [_at - 1, _at + 1, _at]) if (i >= 0 && i < n && i != top) i, if (n > 0) top];
    final p = _dir > 0 ? _move.value : 1 - _move.value;

    return Scaffold(
      backgroundColor: const Color(0xFF4C2512),
      body: Wood(
        child: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  RoundIcon('back', label: t('পেছনে', 'Back'), onTap: () => Navigator.maybePop(context)),
                  Expanded(
                    child: Tap(
                      onTap: () => push(context, CustomerForm(old: c)),
                      label: '${c.name}: ${t('নাম বা রং বদলান', 'edit name or colour')}',
                      height: 58,
                      align: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Face(c.face, size: 42),
                          const SizedBox(width: 8),
                          Flexible(child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(21, 700))),
                          const SizedBox(width: 6),
                          const Ic('pen', size: 20),
                        ],
                      ),
                    ),
                  ),
                  for (final (icon, text, go) in [
                    ('list', t('সব', 'All'), () => push(context, ListScreen(c.id))),
                    ('msg', t('তাগাদা', 'Remind'), () => push(context, RemindScreen(c.id))),
                  ])
                    Tap(
                      onTap: go,
                      width: 60,
                      height: 56,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [Ic(icon), FittedBox(child: Text(text, style: ts(14, 600, null, 1.15)))]),
                    ),
                  const SizedBox(width: 6),
                ],
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(10, 2, 18, 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9DCBD),
                    borderRadius: _corners,
                    boxShadow: const [
                      BoxShadow(color: Color(0x88000000), offset: Offset(0, 14), blurRadius: 16),
                      BoxShadow(color: Color(0xFFB9A67F), offset: Offset(7, 6)),
                      BoxShadow(color: Color(0xFFF1E6CB), offset: Offset(5, 4)),
                      BoxShadow(color: Color(0xFFCDBB92), offset: Offset(3, 2)),
                    ],
                  ),
                  child: GestureDetector(
                    onHorizontalDragUpdate: _plain
                        ? null
                        : (d) {
                            if (_still && d.delta.dx != 0 && !_lift(d.delta.dx < 0 ? 1 : -1, n)) return;
                            if (!_move.isAnimating) _move.value = _move.value - d.primaryDelta! * _dir / _width;
                          },
                    onHorizontalDragEnd: (d) {
                      if (_plain) return _turn((d.primaryVelocity ?? 0) < 0 ? 1 : -1, n);
                      if (_still || _move.isAnimating) return;
                      final flung = (d.primaryVelocity ?? 0) * -_dir;
                      _settle(flung > 500 || _move.value > .22 && flung > -500, const Duration(milliseconds: 320));
                    },
                    onHorizontalDragCancel: () {
                      if (!_still && !_move.isAnimating) _settle(false, const Duration(milliseconds: 320));
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      clipBehavior: Clip.none,
                      children: [
                        if (n == 0) ClipRRect(borderRadius: _corners, child: _Blank()),
                        for (final i in near)
                          KeyedSubtree(
                            key: ValueKey(pages[i].id),
                            child: ExcludeSemantics(
                              excluding: i != top,
                              child: IgnorePointer(
                                ignoring: i != top || !_still,
                                child: RepaintBoundary(
                                  key: _keys[pages[i].id] ??= GlobalKey(),
                                  child: ClipRRect(
                                    borderRadius: _corners,
                                    child: KhataPage(entry: pages[i], number: i + 1, of: n, today: widget.khata.today),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (_dir != 0 && _sheet != null)
                          IgnorePointer(
                            child: CustomPaint(painter: SheetPainter(image: _sheet!, p: p, scale: _scale)),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final (dir, text) in [(-1, t('আগের পাতা', 'Older')), (1, t('পরের পাতা', 'Newer'))])
                      Tap(
                        onTap: _at + dir >= 0 && _at + dir < n ? () => _turn(dir, n) : null,
                        ink: const Color(0xFFFFE9BF),
                        pad: const EdgeInsets.symmetric(horizontal: 6),
                        child: IconText(dir < 0 ? 'back' : 'fwd', text, after: dir > 0, size: 17),
                      ),
                  ],
                ),
              ),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: DueBar(customer: c, due: widget.khata.due)),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    for (final (i, (icon, text, color, go)) in [
                      ('bag', t('মাল নিল', 'Took goods'), C.red, () => push(context, SaleScreen(c.id))),
                      ('cash', t('টাকা দিল', 'Gave money'), C.green, () => push(context, MoneyScreen(c.id))),
                    ].indexed) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(
                        child: Tap(
                          onTap: go,
                          color: color,
                          ink: Colors.white,
                          radius: 18,
                          height: 70,
                          shadow: 5,
                          pad: const EdgeInsets.symmetric(horizontal: 8),
                          child: IconText(icon, text, weight: 800, iconSize: 32),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _corners = BorderRadius.horizontal(left: Radius.circular(4), right: Radius.circular(8));

class _Blank extends StatelessWidget {
  const _Blank();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return CustomPaint(
      painter: const PaperPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(44, 8, 20, 8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              Text(t('খাতা এখনো খালি।', 'This khata is still blank.'), style: ts(20, 600, C.blueInk)),
              const SizedBox(height: 10),
              Text(
                t('নিচের লাল বা সবুজ বোতামে চাপ দিন।', 'Press the red or green button below.'),
                style: ts(20, 600, C.blueInk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
