import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/widgets.dart';
import '../view_model/khata_bloc.dart';
import 'khata_scope.dart';

/// Four numbers that always add up, on plain white paper.
class StatementScreen extends StatefulWidget {
  const StatementScreen(this.customer, {super.key});
  final String customer;
  @override
  State<StatementScreen> createState() => _StatementState();
}

class _StatementState extends State<StatementScreen> {
  final _slip = GlobalKey();

  Future<Uint8List> _picture() async {
    final box = _slip.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  Future<void> _try(Future<void> Function() work) async {
    final notices = context.notices, t = context.readT;
    try {
      await work();
    } catch (e) {
      debugPrint('$e');
      notices.warn(t('এই ফোনে এটা করা গেল না', 'This phone could not do that'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return KhataScope(widget.customer, builder: _page);
  }

  Widget _page(BuildContext context, KhataState khata) {
    final t = context.t, shop = context.shop, c = khata.customer!, due = khata.due;
    var opening = 0, goods = 0, money = 0;
    for (final e in khata.pages.where((e) => !e.crossed)) {
      money += e.got;
      if (e.kind == Kind.opening) opening += e.amount;
      if (e.kind == Kind.goods) goods += e.total;
    }
    Widget row(String label, String value, [Color? color]) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: ts(19))),
          Text(value, style: ts(19, 700, color)),
        ],
      ),
    );
    return Sheet(
      top: TopBar(t('হিসাবের কাগজ', 'Statement')),
      foot: Row(
        children: [
          Expanded(
            child: MainButton(
              icon: 'share',
              text: t('পাঠান', 'Send'),
              onTap: () => _try(() async {
                final file = XFile.fromData(await _picture(), mimeType: 'image/png', name: 'khata.png');
                await SharePlus.instance.share(ShareParams(files: [file], fileNameOverrides: ['khata.png']));
              }),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MainButton(
              icon: 'print',
              text: t('প্রিন্ট', 'Print'),
              onTap: () => _try(() async {
                final picture = pw.MemoryImage(await _picture());
                await Printing.layoutPdf(
                  name: 'khata',
                  onLayout: (PdfPageFormat format) {
                    final doc = pw.Document()
                      ..addPage(
                        pw.Page(
                          pageFormat: format,
                          build: (_) => pw.Align(alignment: pw.Alignment.topCenter, child: pw.Image(picture, width: 280)),
                        ),
                      );
                    return doc.save();
                  },
                );
              }),
            ),
          ),
        ],
      ),
      children: [
        RepaintBoundary(
          key: _slip,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: DefaultTextStyle.merge(
              style: ts(17, 500, C.ink),
              child: Column(
                children: [
                  Text(
                    shop.name.isEmpty ? t('আমার দোকান', 'My shop') : shop.name,
                    textAlign: TextAlign.center,
                    style: ts(25, 800),
                  ),
                  if (shop.address.isNotEmpty) Text(shop.address, textAlign: TextAlign.center),
                  const Divider(color: Color(0xFFA48F70), height: 26, thickness: 1.5),
                  Align(alignment: Alignment.centerLeft, child: Text(c.name, style: ts(23, 700))),
                  const SizedBox(height: 4),
                  row(t('আগের বাকি', 'Earlier due'), t.taka(opening)),
                  row(t('মাল নিয়েছে', 'Goods taken'), t.taka(goods)),
                  row(t('টাকা দিয়েছে', 'Money given'), '− ${t.taka(money)}', C.green),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: const BoxDecoration(
                      border: Border.symmetric(horizontal: BorderSide(color: C.ink, width: 2)),
                    ),
                    child: Row(
                      children: [
                        Text(due < 0 ? t('জমা আছে', 'Advance') : t('এখন বাকি', 'Due now'), style: ts(20, 700)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(t.taka(due), style: ts(36, 800, C.money(due), 1.2)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(t.day(khata.today, year: true)),
                  Text(t('ধন্যবাদ', 'Thank you'), style: hand(t.bangla, 27, C.ink)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
