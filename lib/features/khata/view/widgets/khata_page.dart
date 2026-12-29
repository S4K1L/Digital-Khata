import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../correct_sheet.dart';

/// One entry, written on ruled paper.
class KhataPage extends StatelessWidget {
  const KhataPage({super.key, required this.entry, required this.number, required this.of, required this.today});
  final String today;
  final Entry entry;
  final int number, of;

  static const _shown = 5;

  @override
  Widget build(BuildContext context) {
    final t = context.t, e = entry, goods = e.kind == Kind.goods, money = e.kind == Kind.money;
    final body = goods ? _goods(t) : _amount(t);
    return CustomPaint(
      painter: const PaperPainter(),
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(42, ruleStart, 14, 8),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: C.blueInk),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // The customer's name is on the bar above, so the page only says which one it is.
                      OnLine(
                        align: Alignment.bottomRight,
                        child: Text('${t('পাতা', 'Page')} ${t.digits(number)}/${t.digits(of)}', style: ts(16, 500, C.greyInk)),
                      ),
                      // Two lines high so that Edit is easy to press; the words sit on the lower one.
                      SizedBox(
                        height: ruleGap * 2,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Flexible(
                              flex: 3,
                              child: OnLine(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    goods ? t('মাল নিল', 'Took goods') : money ? t('টাকা দিল', 'Gave money') : t('আগের বাকি', 'Earlier due'),
                                    style: ts(20, 800, money ? C.green : C.red),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: OnLine(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.bottomLeft,
                                  child: Text(e.date == today ? t('আজ', 'Today') : t.day(e.date), style: ts(17)),
                                ),
                              ),
                            ),
                            Tap(
                              onTap: () => correct(context, e.id),
                              ink: C.greyInk,
                              height: ruleGap * 2,
                              align: Alignment.bottomCenter,
                              pad: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                              child: IconText('pen', t('ঠিক করুন', 'Edit'), size: 16, weight: 600, iconSize: 20),
                            ),
                          ],
                        ),
                      ),
                      if (e.editedAt != null && !e.crossed)
                        OnLine(
                          align: Alignment.bottomRight,
                          child: Text(t('ঠিক করা হয়েছে', 'Corrected'), style: ts(14, 700, C.green)),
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
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.bottomRight, child: Text(label, style: ts(18, 700, color))),
          ),
          const SizedBox(width: 14),
          FittedBox(fit: BoxFit.scaleDown, child: Text(t.taka(value), style: ts(21, 800, color))),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, l) in e.lines.take(_shown).indexed)
          Numbered(
            i + 1,
            child: Container(
              height: ruleGap,
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.rule))),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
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
    Widget on(int lines, Widget child) => SizedBox(
      height: ruleGap * lines,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FittedBox(fit: BoxFit.scaleDown, child: child),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(right: 24),
      child: Column(
        children: [
          on(2, Padding(padding: const EdgeInsets.only(bottom: 4), child: Ic(money ? 'cash' : 'book', size: 56, color: color))),
          on(1, Text((money ? t('টাকা দিয়েছে', 'Gave money') : t('কাগজের খাতা থেকে', 'From the paper khata')), style: ts(18, 700, color))),
          on(2, Text(t.taka(entry.amount), style: ts(52, 800, color, 1.15))),
          if (money) on(1, Text(t.method(entry.method), style: ts(18, 700, color))),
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
