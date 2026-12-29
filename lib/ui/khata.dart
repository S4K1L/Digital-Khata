import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../model.dart';
import '../words.dart';
import 'forms.dart';
import 'more.dart';
import 'page_turn.dart';
import 'parts.dart';
import 'write.dart';

/// One customer's open book.
class KhataScreen extends StatefulWidget {
  const KhataScreen(this.customer, {super.key, this.page});
  static const route = '/khata';
  final String customer;

  /// Which page to open at. The newest if not given.
  final String? page;
  @override
  State<KhataScreen> createState() => _KhataState();
}

class _KhataState extends State<KhataScreen> with SingleTickerProviderStateMixin {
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
    final id = AppState.read(context).pages(widget.customer)[dir > 0 ? _at : _at - 1].id;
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
      if (_slow >= 3) AppState.read(context).setFlat();
    }
  }

  bool get _plain => AppState.read(context).flat || MediaQuery.disableAnimationsOf(context);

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
    if (mounted) _turn(1, AppState.read(context).pages(widget.customer).length);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, pages = s.pages(widget.customer), n = pages.length;
    final c = s.customers.where((c) => c.id == widget.customer).firstOrNull;
    if (c == null) return const Scaffold(backgroundColor: C.ground);
    if (_at < 0) {
      final asked = pages.indexWhere((e) => e.id == widget.page);
      _at = asked < 0 ? n - 1 : asked;
    }
    // A page was just written: show the one before it, then turn to it.
    if (s.fresh case final id? when _still && (ModalRoute.of(context)?.isCurrent ?? true)) {
      s.fresh = null;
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
                        if (n == 0) ClipRRect(borderRadius: _corners, child: _Blank(c)),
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
                                    child: KhataPage(customer: c, entry: pages[i], number: i + 1, of: n),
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
              Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: DueBar(customer: c)),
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
  const _Blank(this.customer);
  final Customer customer;
  @override
  Widget build(BuildContext context) {
    final t = AppState.of(context).t;
    return CustomPaint(
      painter: const PaperPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(44, 8, 20, 8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(customer.name, style: hand(t.bangla, 33, C.blueInk)),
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

/// One entry, written on ruled paper.
class KhataPage extends StatelessWidget {
  const KhataPage({super.key, required this.customer, required this.entry, required this.number, required this.of});
  final Customer customer;
  final Entry entry;
  final int number, of;

  static const _shown = 5;

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, e = entry, goods = e.kind == Kind.goods, money = e.kind == Kind.money;
    final body = goods ? _goods(t) : _amount(t);
    return CustomPaint(
      painter: const PaperPainter(),
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(42, 8, 14, 8),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: C.blueInk),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 46,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(customer.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: hand(t.bangla, 32, C.blueInk)),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('${t('পাতা', 'Page')} ${t.digits(number)}/${t.digits(of)}', style: ts(16, 500, C.greyInk)),
                                  if (e.editedAt != null && !e.crossed)
                                    Text(t('ঠিক করা হয়েছে', 'Corrected'), style: ts(14, 700, C.green, 1.1)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 50,
                        child: Row(
                          children: [
                            Flexible(
                              flex: 3,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  goods ? t('মাল নিল', 'Took goods') : money ? t('টাকা দিল', 'Gave money') : t('আগের বাকি', 'Earlier due'),
                                  style: ts(20, 800, money ? C.green : C.red),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(e.date == s.today ? t('আজ', 'Today') : t.day(e.date), style: ts(17)),
                              ),
                            ),
                            Tap(
                              onTap: () => correct(context, e.id, customer.id),
                              ink: C.greyInk,
                              pad: const EdgeInsets.symmetric(horizontal: 4),
                              child: IconText('pen', t('ঠিক করুন', 'Edit'), size: 16, weight: 600, iconSize: 20),
                            ),
                          ],
                        ),
                      ),
                      if (e.crossed)
                        CustomPaint(foregroundPainter: const _Strike(), child: Opacity(opacity: .55, child: body))
                      else
                        body,
                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (e.crossed)
            Align(alignment: const Alignment(.2, .55), child: _Stamp(t('বাতিল', 'CANCELLED'), C.red))
          else if (goods && e.left == 0)
            Align(alignment: const Alignment(-.55, .92), child: _Stamp(t('পরিশোধ', 'PAID'), C.green)),
        ],
      ),
    );
  }

  Widget _goods(Words t) {
    final e = entry;
    Widget sum(String label, int value, Color color) => SizedBox(
      height: ruleGap,
      child: Row(
        children: [
          Expanded(
            child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: Text(label, style: ts(18, 700, color))),
          ),
          const SizedBox(width: 14),
          FittedBox(fit: BoxFit.scaleDown, child: Text(t.taka(value), style: ts(21, 800, color))),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final l in e.lines.take(_shown))
          Container(
            height: ruleGap,
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.rule))),
            child: Row(
              children: [
                Pic(l.pic, t.name(l.bn, l.en), size: 30),
                const SizedBox(width: 5),
                Expanded(
                  flex: 5,
                  child: Text(
                    t.name(l.bn, l.en),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: hand(t.bangla, 21, C.blueInk),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${t.qty(l.qty)} ${t.unit(l.unit)} × ${t.taka(l.price).substring(1)}',
                      style: ts(16, 500, C.greyInk),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(t.taka(l.total), style: ts(19, 700)),
              ],
            ),
          ),
        if (e.lines.length > _shown)
          SizedBox(
            height: ruleGap,
            child: Text('${t('আরও', 'and')} ${t.digits(e.lines.length - _shown)} ${t('টি মাল', 'more')}', style: ts(17, 600, C.greyInk, 2)),
          ),
        sum(t('মোট দাম', 'Total price'), e.total, C.blueInk),
        sum(t('দিয়েছে', 'Paid'), e.paid, C.green),
        if (e.total > e.paid) sum(t('এই মালের বাকি', 'Left on this'), e.total - e.paid, C.red),
      ],
    );
  }

  Widget _amount(Words t) {
    final money = entry.kind == Kind.money, color = money ? C.green : C.red;
    return Padding(
      padding: const EdgeInsets.only(top: 28, right: 24),
      child: Column(
        children: [
          Ic(money ? 'cash' : 'book', size: 60, color: color),
          Text((money ? t('টাকা দিয়েছে', 'Gave money') : t('কাগজের খাতা থেকে', 'From the paper khata')), style: ts(18, 700, color)),
          FittedBox(fit: BoxFit.scaleDown, child: Text(t.taka(entry.amount), style: ts(52, 800, color, 1.15))),
          if (money) Text(t.method(entry.method), style: ts(18, 700, color)),
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp(this.text, this.color);
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Transform.rotate(
      angle: -.16,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 1, 14, 1),
        decoration: BoxDecoration(
          color: const Color(0xD8FCF7EA),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: .8), width: 3),
        ),
        child: Text(text, style: ts(25, 800, color.withValues(alpha: .85))),
      ),
    ),
  );
}

/// Red ink through every written row.
class _Strike extends CustomPainter {
  const _Strike();
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = C.red.withValues(alpha: .75)
      ..strokeWidth = 2.5;
    for (var y = ruleGap / 2; y < size.height; y += ruleGap) {
      canvas.drawLine(Offset(0, y + 2), Offset(size.width, y - 2), ink);
    }
  }

  @override
  bool shouldRepaint(_Strike old) => false;
}

/// Correct, move, cross out or bring back one page.
Future<void> correct(BuildContext context, String id, String customer) async {
  final s = AppState.read(context);
  final change = await ask<Entry>(context, (sheet, set) {
    final t = s.t, e = s.pages(customer).firstWhere((e) => e.id == id);
    Widget step(int by, String icon, String label) => RoundIcon(
      icon,
      label: label,
      color: C.key,
      onTap: by > 0 && e.date.compareTo(s.today) >= 0 ? null : () => set(() => s.moveDay(e, by)),
    );
    return [
      Text(t('এই লেখা ঠিক করুন', 'Correct this entry'), style: ts(23, 700)),
      if (e.crossed)
        RowButton(
          icon: 'back',
          text: t('কাটা লেখা ফিরিয়ে আনুন', 'Bring this entry back'),
          onTap: () {
            Navigator.pop(sheet);
            s.cross(e, false);
          },
        )
      else ...[
        RowButton(
          icon: 'pen',
          text: e.kind == Kind.goods
              ? t('মাল, দাম বা টাকা বদলান', 'Change goods, price or money')
              : t('টাকার পরিমাণ বদলান', 'Change the amount'),
          onTap: () => Navigator.pop(sheet, e),
        ),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: C.edge),
          ),
          child: Row(
            children: [
              step(-1, 'back', t('এক দিন আগে', 'One day earlier')),
              Expanded(
                child: Column(
                  children: [
                    Text(t('তারিখ', 'Date'), style: ts(16)),
                    Text(t.day(e.date, today: s.today), style: ts(19, 700)),
                  ],
                ),
              ),
              step(1, 'fwd', t('এক দিন পরে', 'One day later')),
            ],
          ),
        ),
        RowButton(
          icon: 'del',
          ink: C.red,
          text: t('পুরো লেখা কেটে দিন', 'Cross out the whole entry'),
          onTap: () {
            Navigator.pop(sheet);
            s.cross(e, true);
          },
        ),
      ],
      MainButton(icon: 'tick', text: t('থাক', 'Close'), onTap: () => Navigator.pop(sheet)),
    ];
  });
  if (change == null || !context.mounted) return;
  await push(context, change.kind == Kind.goods ? SaleScreen(customer, old: change) : MoneyScreen(customer, old: change));
}
