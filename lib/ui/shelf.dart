import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../model.dart';
import 'forms.dart';
import 'khata.dart';
import 'more.dart';
import 'page_turn.dart';
import 'parts.dart';

const _logo =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 80"><path d="M60 22Q38 8 8 14v52q30-6 52 8 22-14 52-8V14Q82 8 60 22z" fill="#f3d690"/>'
    '<path d="M60 22v52" stroke="#6b2f1c" stroke-width="2.5"/><path d="M18 27q18-3 32 4M18 39q18-3 32 4M18 51q18-3 32 4M70 31q14-7 32-4M70 43q14-7 32-4M70 55q14-7 32-4" stroke="#a9743a" stroke-width="2.5" fill="none"/></svg>';

/// The closed book, shown on the first opening.
class CoverScreen extends StatelessWidget {
  const CoverScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t;
    return Scaffold(
      body: Leather(
        color: C.cover(s, 0),
        child: SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(26, 12, 12, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x88E7B987), width: 2),
            ),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 60, 14, 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            SvgPicture.string(_logo, width: 138, excludeFromSemantics: true),
                            const SizedBox(height: 14),
                            Text(
                              t('ডিজিটাল খাতা', 'Digital Khata'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Baloo',
                                fontVariations: [FontVariation('wght', 800)],
                                fontWeight: FontWeight.w800,
                                fontSize: 44,
                                height: 1.15,
                                color: Color(0xFFF8DFA6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              t('দোকানের বাকির হিসাব, এক জায়গায়', 'Your shop’s dues, in one place'),
                              textAlign: TextAlign.center,
                              style: ts(20, 500, const Color(0xFFFBEED0)),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const SizedBox(height: 40),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final (bn, name) in [(true, 'বাংলা'), (false, 'English')])
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 5),
                                    child: Tap(
                                      onTap: () => s.setShop(s.shop.copyWith(bangla: bn)),
                                      selected: s.shop.bangla == bn,
                                      border: const Color(0xFFF3D690),
                                      color: s.shop.bangla == bn ? const Color(0xFFF3D690) : Colors.transparent,
                                      ink: s.shop.bangla == bn ? C.goldInk : const Color(0xFFF8DFA6),
                                      height: 52,
                                      width: 112,
                                      child: Text(name, style: ts(18, 700)),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            GoldButton(
                              text: t('খাতা খুলুন', 'Open the khata'),
                              onTap: () => push(context, const SetupScreen()),
                            ),
                            if (s.copier.remote != null)
                              Tap(
                                onTap: () => bringBackKhata(context),
                                ink: const Color(0xFFFBEED0),
                                child: Text(t('আমার আগের খাতা আছে', 'I already have a khata')),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupState();
}

class _SetupState extends State<SetupScreen> {
  final _name = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _begin(String name) {
    AppState.read(context).begin(name);
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppState.of(context).t;
    return Scaffold(
      backgroundColor: C.ground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 40),
                      Text(t('আপনার দোকানের নাম কী?', 'What is your shop called?'), style: ts(30, 800)),
                      const SizedBox(height: 16),
                      Field(
                        label: t('দোকানের নাম', 'Shop name'),
                        hint: t('যেমন: মান্নান স্টোর', 'e.g. Mannan Store'),
                        controller: _name,
                        onMic: () => Voice.of(context).fill(context, _name),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        t('লিখতে না চাইলে মাইকে চাপ দিয়ে নাম বলুন।', 'Don’t want to type? Press the mic and say the name.'),
                        style: ts(17, 500, C.quiet),
                      ),
                    ],
                  ),
                ),
              ),
              MainButton(icon: 'tick', text: t('ঠিক আছে', 'Done'), onTap: () => _begin(_name.text)),
              Tap(onTap: () => _begin(''), ink: C.brown, height: 52, child: Text(t('পরে লিখব', 'Later'))),
            ],
          ),
        ),
      ),
    );
  }
}

/// The three main places: the shelf, today and settings.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, main = C.main(s);
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (done, _) => done ? null : setState(() => _tab = 0),
      child: Scaffold(
        backgroundColor: C.ground,
        body: IndexedStack(index: _tab, children: const [ShelfTab(), TodayTab(), SettingsTab()]),
        bottomNavigationBar: Material(
          color: C.foot,
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                for (final (i, icon, text) in [
                  (0, 'book', t('খাতা', 'Khata')),
                  (1, 'sum', t('আজকের হিসাব', 'Today')),
                  (2, 'gear', t('সেটিংস', 'Settings')),
                ])
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(width: 4, color: i == _tab ? main : C.foot)),
                      ),
                      child: Tap(
                        onTap: () => setState(() => _tab = i),
                        selected: i == _tab,
                        radius: 0,
                        height: 62,
                        ink: i == _tab ? main : const Color(0xFF665141),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Ic(icon, color: i == _tab ? main : const Color(0xFF665141)),
                            FittedBox(child: Text(text, style: ts(15, i == _tab ? 800 : 600))),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ShelfTab extends StatefulWidget {
  const ShelfTab({super.key});
  @override
  State<ShelfTab> createState() => _ShelfState();
}

class _ShelfState extends State<ShelfTab> {
  final _find = TextEditingController();
  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, found = s.shelf(_find.text);
    return Wood(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.shop.name.isEmpty ? t('আমার দোকান', 'My shop') : s.shop.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(20, 700),
                        ),
                        Text(t('সবার কাছে মোট বাকি', 'Everyone owes you'), style: ts(16, 500, const Color(0xFFF7E4C4))),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(t.taka(s.everyoneOwes), style: ts(31, 800, const Color(0xFFFFDF94))),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.only(left: 14),
              decoration: BoxDecoration(color: C.paper, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  const Ic('find', color: C.ink),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _find,
                      onChanged: (_) => setState(() {}),
                      style: ts(19, 600, C.ink),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: t('নাম বা মোবাইল নম্বর', 'Name or mobile number'),
                        hintStyle: ts(19, 500, const Color(0xFF75614F)),
                      ),
                    ),
                  ),
                  DefaultTextStyle.merge(
                    style: const TextStyle(color: C.ink),
                    child: _find.text.isEmpty
                        ? RoundIcon(
                            'mic',
                            label: t('বলে খুঁজুন', 'Say the name'),
                            onTap: () => Voice.of(context).fill(context, _find, (_) => setState(() {})),
                          )
                        : RoundIcon('del', label: t('মুছুন', 'Clear'), onTap: () => setState(_find.clear)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: found.isEmpty
                  ? _Empty(shelf: _find.text.trim().isEmpty)
                  : LayoutBuilder(
                      builder: (context, box) {
                        final across = (box.maxWidth / 190).floor().clamp(2, 5);
                        return ListView.builder(
                          padding: const EdgeInsets.only(top: 8),
                          itemCount: (found.length / across).ceil(),
                          itemBuilder: (context, row) => _Plank(
                            children: [
                              for (var i = row * across; i < (row + 1) * across; i++)
                                Expanded(child: i < found.length ? BookCover(found[i]) : const SizedBox()),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
              child: SizedBox(
                width: double.infinity,
                child: GoldButton(
                  icon: 'plus',
                  text: t('নতুন খাতা', 'New khata'),
                  onTap: () => push(context, CustomerForm(name: _find.text)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.shelf});
  final bool shelf;
  @override
  Widget build(BuildContext context) {
    final t = AppState.of(context).t;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Text(
              shelf ? t('তাক খালি', 'The shelf is empty') : t('এই নামে খাতা নেই', 'No khata with this name'),
              textAlign: TextAlign.center,
              style: ts(25, 700),
            ),
            const SizedBox(height: 8),
            Text(
              shelf
                  ? t('প্রথম কাস্টমারের খাতা বানান। নাম দিলেই হবে।', 'Make the first customer’s khata. Only a name is needed.')
                  : t('নিচের বোতামে চাপ দিয়ে নতুন খাতা বানান।', 'Press the button below to make one.'),
              textAlign: TextAlign.center,
              style: ts(19, 500, const Color(0xFFF7E4C4)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Plank extends StatelessWidget {
  const _Plank({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 26, 0),
          child: Row(
            children: [
              for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(width: 24), c],
            ],
          ),
        ),
        Container(
          height: 14,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFC98A4C), Color(0xFF8A5326), Color(0xFF4F2A10)],
              stops: [0, .45, 1],
            ),
            boxShadow: [BoxShadow(color: Color(0x88000000), offset: Offset(0, 9), blurRadius: 10)],
          ),
        ),
      ],
    ),
  );
}

/// The edges of a closed book's pages, then its shadow.
const _pageEdges = [
  BoxShadow(color: Color(0xAA000000), offset: Offset(9, 4), blurRadius: 8),
  BoxShadow(color: Color(0xFF6B5636), offset: Offset(6, 2)),
  BoxShadow(color: Color(0xFFEFE2C4), offset: Offset(5, 1)),
  BoxShadow(color: Color(0xFFB9A67F), offset: Offset(3, 1)),
  BoxShadow(color: Color(0xFFEFE2C4), offset: Offset(2, 0)),
];

class BookCover extends StatelessWidget {
  const BookCover(this.customer, {super.key});
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, due = s.due(customer.id);
    return Semantics(
      button: true,
      label: '${customer.name}, ${due == 0 ? '' : t.taka(due)} ${t.dueWord(due)}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => openKhata(context, customer),
        child: Opacity(
          opacity: customer.hidden ? .6 : 1,
          child: BookFace(
            face: customer.face,
            color: C.cover(s, customer.cover),
            name: customer.name,
            foot: Text.rich(
              TextSpan(
                style: ts(22, 800, C.money(due), 1.15),
                children: [
                  if (due == 0)
                    const WidgetSpan(alignment: PlaceholderAlignment.middle, child: Ic('tick', size: 20, color: C.green))
                  else
                    TextSpan(text: '${t.taka(due)} '),
                  TextSpan(text: t.dueWord(due), style: ts(15, 700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BookFace extends StatelessWidget {
  const BookFace({super.key, required this.face, required this.color, required this.name, this.foot, this.height = 174, this.faceSize = 54});
  final int face;
  final Color color;
  final String name;
  final Widget? foot;
  final double height, faceSize;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Leather(
      color: color,
      radius: const BorderRadius.horizontal(left: Radius.circular(4), right: Radius.circular(9)),
      shadow: _pageEdges,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 13, 10, 10),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: C.paper,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: C.field),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Face(face, size: faceSize, ring: C.field),
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(20, 700, C.ink)),
            if (foot != null) FittedBox(fit: BoxFit.scaleDown, child: foot),
          ],
        ),
      ),
    ),
  );
}

/// Takes the book from where it stands, or simply opens it if it is not on screen.
void openKhata(BuildContext context, Customer c) {
  final box = context.findRenderObject() as RenderBox?;
  final from = box == null || !box.attached ? Rect.zero : box.localToGlobal(Offset.zero) & box.size;
  FocusManager.instance.primaryFocus?.unfocus();
  Navigator.push(
    context,
    OpenBook<void>(
      screen: KhataScreen(c.id),
      from: from,
      cover: C.cover(AppState.read(context), c.cover),
      settings: const RouteSettings(name: KhataScreen.route),
    ),
  );
}
