import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../cloud.dart';
import '../model.dart';
import '../words.dart';
import 'forms.dart';
import 'khata.dart';
import 'parts.dart';


/// Every page of a khata as a list, newest first.
class ListScreen extends StatelessWidget {
  const ListScreen(this.customer, {super.key});
  final String customer;
  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, c = s.customer(customer), pages = s.pages(customer);
    return Scaffold(
      backgroundColor: C.ground,
      body: Column(
        children: [
          TopBar(t('সব লেখা', 'All entries'), face: c.face),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: pages.length,
              separatorBuilder: (_, _) => const SizedBox(height: 9),
              itemBuilder: (context, i) {
                final e = pages[pages.length - 1 - i], money = e.kind == Kind.money;
                final strike = e.crossed ? const TextStyle(decoration: TextDecoration.lineThrough) : const TextStyle();
                final (sum, color) = e.crossed
                    ? (t.taka(e.total), C.quiet)
                    : money
                    ? ('−${t.taka(e.amount)}', C.green)
                    : e.left > 0
                    ? ('+${t.taka(e.left)}', C.red)
                    : (t.taka(e.total), C.green);
                return Tap(
                  onTap: () => Navigator.pushAndRemoveUntil(
                    context,
                    PageRouteBuilder<void>(
                      settings: const RouteSettings(name: KhataScreen.route),
                      transitionDuration: const Duration(milliseconds: 160),
                      pageBuilder: (_, _, _) => KhataScreen(customer, page: e.id),
                    ),
                    (r) => r.isFirst,
                  ),
                  color: Colors.white,
                  border: C.edge,
                  height: 72,
                  pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: money ? C.green : C.red),
                        child: Ic(money ? 'cash' : e.kind == Kind.goods ? 'bag' : 'book', color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              money
                                  ? t('টাকা দিল', 'Gave money')
                                  : e.kind == Kind.goods
                                  ? t('মাল নিল', 'Took goods')
                                  : t('আগের বাকি', 'Earlier due'),
                              style: ts(19, 700).merge(strike),
                            ),
                            Text(
                              '${t.day(e.date, today: s.today)}${e.crossed ? ' (${t('বাতিল', 'cancelled')})' : ''}',
                              style: ts(16),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (!e.crossed && e.kind == Kind.goods && e.left == 0) const Ic('tick', size: 22, color: C.green),
                      Text(sum, style: ts(21, 800, color).merge(strike)),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 10), child: DueBar(customer: c)),
          Foot(
            child: SizedBox(
              width: double.infinity,
              child: MainButton(
                icon: 'share',
                text: t('হিসাবের কাগজ', 'Statement'),
                onTap: () => push(context, StatementScreen(customer)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
    final s = AppState.read(context);
    try {
      await work();
    } catch (e) {
      debugPrint('$e');
      s.warn(s.t('এই ফোনে এটা করা গেল না', 'This phone could not do that'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, c = s.customer(widget.customer), due = s.due(c.id);
    var opening = 0, goods = 0, money = 0;
    for (final e in s.pages(c.id).where((e) => !e.crossed)) {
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
                    s.shop.name.isEmpty ? t('আমার দোকান', 'My shop') : s.shop.name,
                    textAlign: TextAlign.center,
                    style: ts(25, 800),
                  ),
                  if (s.shop.address.isNotEmpty) Text(s.shop.address, textAlign: TextAlign.center),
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
                  Text(t.day(s.today, year: true)),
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

/// A polite message, ready to send. The shopkeeper presses send in the other app.
class RemindScreen extends StatelessWidget {
  const RemindScreen(this.customer, {super.key});
  final String customer;

  /// 01711-223344 becomes 8801711223344, as WhatsApp wants it.
  static String abroad(String tel) {
    final d = latinDigits(tel).replaceAll(RegExp(r'\D'), '');
    return d.startsWith('0') ? '88$d' : d;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, c = s.customer(customer), due = s.due(customer);
    final shop = s.shop.name.isEmpty ? t('আমাদের দোকান', 'our shop') : s.shop.name;
    final text = t(
      'আসসালামু আলাইকুম ${c.name}। $shop-এ আপনার বাকি ${t.taka(due)}। সুবিধামতো দিয়ে যাবেন। ধন্যবাদ।',
      'Hello ${c.name}. Your due at $shop is ${t.taka(due)}. Please pay when it suits you. Thank you.',
    );
    Future<void> open(Uri uri) async {
      var ok = false;
      try {
        ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (e) {
        debugPrint('$e');
      }
      if (!ok) s.warn(t('এই ফোনে খোলা গেল না', 'This phone could not open it'));
    }

    final tel = latinDigits(c.tel).replaceAll(RegExp(r'[^0-9+]'), ''), body = Uri.encodeComponent(text);
    return Sheet(
      top: TopBar(t('তাগাদা পাঠান', 'Send a reminder'), face: c.face),
      children: due <= 0
          ? [
              const SizedBox(height: 60),
              const Center(child: Ic('full', size: 76, color: C.green)),
              Text(
                t('কোনো বাকি নেই। তাগাদা লাগবে না।', 'Nothing is due, so no reminder is needed.'),
                textAlign: TextAlign.center,
                style: ts(20),
              ),
            ]
          : [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: C.edge),
                ),
                child: Text(text, style: ts(20)),
              ),
              Text(
                tel.isEmpty
                    ? t('মোবাইল নম্বর লেখা নেই। পাঠানোর সময় বেছে নিন।', 'No mobile number is saved. Choose one when sending.')
                    : t('যাবে এই নম্বরে: ${t.digits(c.tel)}', 'It goes to: ${c.tel}'),
                style: ts(17, 500, C.quiet),
              ),
              RowButton(
                icon: 'share',
                text: 'WhatsApp',
                onTap: () => open(Uri.parse('https://wa.me/${tel.isEmpty ? '' : abroad(tel)}?text=$body')),
              ),
              RowButton(icon: 'msg', text: 'SMS', onTap: () => open(Uri.parse('smsto:$tel?body=$body'))),
              if (tel.isNotEmpty) RowButton(icon: 'phone', text: t('ফোন করুন', 'Call'), onTap: () => open(Uri.parse('tel:$tel'))),
            ],
    );
  }
}

class TodayTab extends StatelessWidget {
  const TodayTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, sums = s.todaySums, slow = s.slowPayers;
    Widget figure(String icon, String label, int value, [Color? color]) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color ?? C.edge),
      ),
      child: DefaultTextStyle.merge(
        style: ts(18, 700, color == null ? C.ink : Colors.white),
        child: Row(
          children: [
            Ic(icon, size: 30, color: color == null ? C.ink : Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(label)),
            const SizedBox(width: 8),
            Text(t.taka(value), style: ts(30, 800, null, 1.2)),
          ],
        ),
      ),
    );
    return Sheet(
      top: TopBar(t('আজকের হিসাব', 'Today'), back: false, end: Text(t.day(s.today), style: ts(17))),
      gap: 9,
      children: [
        figure('cash', t('হাতে টাকা পেলেন', 'Money you got'), sums.got, C.green),
        figure('bag', t('বাকি গেল', 'Went on due'), sums.onDue, C.red),
        figure('sum', t('মোট বিক্রি', 'Total sold'), sums.sold),
        const SizedBox(height: 2),
        Text(t('অনেক দিন টাকা দেয়নি', 'Not paid for a long time'), style: ts(19, 700)),
        if (slow.isEmpty) Text(t('কেউ নেই। সবাই এক সপ্তাহের মধ্যে দিয়েছে।', 'Nobody. Everyone has paid within a week.')),
        for (final c in slow)
          Tap(
            onTap: () => push(context, RemindScreen(c.id)),
            color: Colors.white,
            border: C.edge,
            height: 66,
            pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Row(
              children: [
                Face(c.face, size: 44),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(19, 700)),
                      Text(
                        s.sum(c.id)!.lastPaid == null
                            ? t('এখনো টাকা দেয়নি', 'Has not paid yet')
                            : t('শেষ দিয়েছে ${t.day(s.sum(c.id)!.lastPaid!)}', 'Last paid ${t.day(s.sum(c.id)!.lastPaid!)}'),
                        style: ts(16),
                      ),
                    ],
                  ),
                ),
                Text(t.taka(s.due(c.id)), style: ts(21, 800, C.red)),
                const SizedBox(width: 8),
                const Ic('msg'),
              ],
            ),
          ),
      ],
    );
  }
}

(String, String, Color) _safety(AppState s) {
  final t = s.t, last = s.copier.lastCopy;
  final when = last == null
      ? ''
      : t(
          'শেষ কপি ${t.day(dayOf(last), today: s.today)}',
          'Last copy ${t.day(dayOf(last), today: s.today)}',
        );
  return switch (s.copier.safety) {
    Safety.none => (t('খাতা শুধু এই ফোনে', 'Only on this phone'), t('অনলাইন কপি এখনো চালু হয়নি', 'Online copy is not set up yet'), C.amber),
    Safety.untied => (t('খাতা এখনো বাঁধা হয়নি', 'Not tied to you yet'), t('ফোন হারালে খাতা হারাবে। চাপ দিন।', 'A lost phone means a lost khata. Press here.'), C.amber),
    Safety.waiting => (t('কিছু লেখা কপি হয়নি', 'Some entries are not copied yet'), t('ইন্টারনেট পেলে নিজেই হবে', 'It happens by itself with internet'), C.amber),
    Safety.safe => (t('খাতা নিরাপদ আছে', 'Your khata is safe'), when, C.green),
  };
}

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, shop = s.shop;
    final (title, sub, color) = _safety(s);
    Widget choice(String icon, String label, (bool, String) a, (bool, String) b, bool value, ValueChanged<bool> pick) => Row(
      children: [
        Ic(icon),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: ts(17, 700))),
        SizedBox(width: 196, child: Choices(of: [a, b], value: value, onPick: pick)),
      ],
    );
    return Sheet(
      top: TopBar(t('সেটিংস', 'Settings'), back: false),
      children: [
        Tap(
          onTap: () => push(context, const SafeScreen()),
          color: color,
          ink: Colors.white,
          radius: 16,
          height: 78,
          pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              const Ic('cloud', size: 38, color: Colors.white),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(title, style: ts(20, 700)), if (sub.isNotEmpty) Text(sub, style: ts(16))],
                ),
              ),
              const Ic('fwd', color: Colors.white),
            ],
          ),
        ),
        choice('globe', t('ভাষা', 'Language'), (true, 'বাংলা'), (false, 'English'), shop.bangla, (v) => s.setShop(shop.copyWith(bangla: v))),
        choice('say', t('পড়ে শোনাবে', 'Read aloud'), (true, t('হ্যাঁ', 'Yes')), (false, t('না', 'No')), shop.voice, (v) => s.setShop(shop.copyWith(voice: v))),
        choice('book', t('খাতার চেহারা', 'Khata look'), (false, t('চামড়া', 'Leather')), (true, t('হালখাতা', 'Halkhata')), shop.halkhata, (v) => s.setShop(shop.copyWith(halkhata: v))),
        RowButton(icon: 'bag', text: t('আমার মাল ও দাম', 'My goods and prices'), end: const Ic('fwd'), onTap: () => push(context, const GoodsScreen())),
        RowButton(icon: 'pen', text: t('দোকানের নাম ও ঠিকানা', 'Shop name and address'), end: const Ic('fwd'), onTap: () => push(context, const ShopForm())),
        RowButton(icon: 'lock', text: t('গোপন নম্বর (পিন)', 'PIN lock'), end: const Ic('fwd'), onTap: () => _pin(context)),
      ],
    );
  }

  Future<void> _pin(BuildContext context) async {
    final s = AppState.read(context), t = s.t;
    if (await s.pin.isSet()) {
      if (!context.mounted) return;
      final off = await sure(
        context,
        t('গোপন নম্বর বন্ধ করবেন?', 'Turn the PIN off?'),
        more: t('তখন যে কেউ এই ফোনে খাতা দেখতে পারবে।', 'Anyone holding this phone could then see the khata.'),
        yes: t('হ্যাঁ, বন্ধ করুন', 'Yes, turn it off'),
        no: t('না, থাক', 'No, keep it'),
      );
      if (!off || !context.mounted) return;
      final ok = await push<bool>(context, const PinScreen());
      if (ok != true) return;
      await s.pin.clear();
      return s.say(t('গোপন নম্বর বন্ধ হয়েছে', 'The PIN is off'));
    }
    // Without Google there would be no way back in after forgetting the PIN.
    final safety = s.copier.safety;
    if (safety == Safety.none || safety == Safety.untied) {
      return s.warn(t('আগে খাতা Google দিয়ে বাঁধুন। নম্বর ভুললে তখন খোলা যাবে।', 'First tie the khata to Google, so a forgotten PIN can be reset.'));
    }
    if (context.mounted) await push(context, const PinScreen(setting: true));
  }
}

class ShopForm extends StatefulWidget {
  const ShopForm({super.key});
  @override
  State<ShopForm> createState() => _ShopFormState();
}

class _ShopFormState extends State<ShopForm> {
  late final _name = TextEditingController(text: AppState.read(context).shop.name);
  late final _address = TextEditingController(text: AppState.read(context).shop.address);
  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, voice = Voice.of(context);
    return Sheet(
      top: TopBar(t('দোকানের নাম ও ঠিকানা', 'Shop name and address')),
      foot: MainButton(
        icon: 'tick',
        text: t('ঠিক করে রাখুন', 'Save change'),
        onTap: () {
          s.setShop(s.shop.copyWith(name: _name.text.trim(), address: _address.text.trim()));
          Navigator.pop(context);
        },
      ),
      children: [
        Field(label: t('দোকানের নাম', 'Shop name'), controller: _name, onMic: () => voice.fill(context, _name)),
        Field(label: t('ঠিকানা', 'Address'), controller: _address, onMic: () => voice.fill(context, _address)),
        Text(t('হিসাবের কাগজ আর তাগাদায় এই নাম থাকে।', 'This name is on statements and reminders.')),
      ],
    );
  }
}

/// Brings a khata from the shopkeeper's Google account to this phone.
Future<void> bringBackKhata(BuildContext context) async {
  final s = AppState.read(context), t = s.t, n = s.customers.length;
  if (s.copier.remote == null) return s.warn(t('অনলাইন কপি এখনো চালু হয়নি', 'Online copy is not set up yet'));
  if (n > 0) {
    final ok = await sure(
      context,
      t('এই ফোনের ${t.digits(n)}টি খাতা মুছে যাবে', 'The $n khatas on this phone will be replaced'),
      more: t('Google-এ রাখা খাতা এখানে আসবে। এটা আর ফেরানো যায় না।', 'The khata kept with Google comes here instead. This cannot be undone.'),
      yes: t('হ্যাঁ, আনুন', 'Yes, bring it'),
      no: t('না, থাক', 'No, keep these'),
    );
    if (!ok) return;
  }
  s.say(t('খাতা আনা হচ্ছে…', 'Bringing the khata…'));
  try {
    final found = await s.bringBack();
    s.say(
      found
          ? t('খাতা এসে গেছে', 'The khata is here')
          : t('এই Google অ্যাকাউন্টে কোনো খাতা নেই', 'This Google account has no khata'),
    );
  } catch (e) {
    debugPrint('$e');
    s.warn(t('হলো না। ইন্টারনেট দেখে আবার চেষ্টা করুন।', 'It did not work. Check the internet and try again.'));
  }
}

class SafeScreen extends StatelessWidget {
  const SafeScreen({super.key});

  Future<void> _tie(BuildContext context) async {
    final s = AppState.read(context), t = s.t;
    try {
      if (await s.copier.tie()) return s.say(t('খাতা Google দিয়ে বাঁধা হয়েছে', 'The khata is tied to Google'));
      // That account already holds a khata, so ask which one to keep.
      if (context.mounted) await bringBackKhata(context);
    } catch (e) {
      debugPrint('$e');
      s.warn(t('হলো না। ইন্টারনেট দেখে আবার চেষ্টা করুন।', 'It did not work. Check the internet and try again.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, safety = s.copier.safety;
    final (title, _, color) = _safety(s);
    final tied = safety == Safety.safe || safety == Safety.waiting;
    return Sheet(
      top: TopBar(t('খাতার কপি', 'Safe copy')),
      children: [
        const SizedBox(height: 40),
        Center(child: Ic('cloud', size: 84, color: color)),
        Text(title, textAlign: TextAlign.center, style: ts(26, 700)),
        Text(
          switch (safety) {
            Safety.none => t('এই অ্যাপে অনলাইন কপি এখনো চালু হয়নি। লেখা সব এই ফোনেই আছে।', 'The online copy is not set up in this app yet. Every entry is on this phone.'),
            Safety.untied => t('Google অ্যাকাউন্ট দিয়ে একবার বেঁধে রাখুন। তখন নতুন ফোনেও খাতা পাবেন।', 'Tie it to your Google account once. Then it can come back on a new phone.'),
            _ => t('ফোন হারালেও খাতা হারাবে না। ইন্টারনেট পেলে কপি নিজে নিজে হয়।', 'Even if the phone is lost, the khata is not. Copies are made by themselves when there is internet.'),
          },
          textAlign: TextAlign.center,
          style: ts(19),
        ),
        const SizedBox(height: 24),
        if (safety == Safety.untied)
          MainButton(icon: 'lock', text: t('Google দিয়ে বাঁধুন', 'Tie to Google'), onTap: () => _tie(context)),
        if (tied)
          RowButton(
            icon: 'cloud',
            text: t('এখনই কপি রাখুন', 'Copy now'),
            onTap: () async => s.say(
              await s.copier.copy()
                  ? t('সব কপি হয়েছে', 'Everything is copied')
                  : t('ইন্টারনেট নেই। পরে নিজেই হবে।', 'No internet. It will happen by itself later.'),
            ),
          ),
        if (safety == Safety.untied)
          RowButton(icon: 'book', text: t('পুরনো খাতা এই ফোনে আনুন', 'Bring my khata to this phone'), onTap: () => bringBackKhata(context)),
      ],
    );
  }
}

/// Asks for the PIN, or sets a new one by asking twice.
class PinScreen extends StatefulWidget {
  const PinScreen({super.key, this.setting = false, this.onOpen});
  final bool setting;

  /// Given when this is the lock at the door, instead of closing the screen.
  final VoidCallback? onOpen;
  @override
  State<PinScreen> createState() => _PinState();
}

class _PinState extends State<PinScreen> {
  String _typed = '', _first = '';
  String? _wrong;
  bool _busy = false;

  Future<void> _key(String k) async {
    if (_busy || k == '00') return;
    setState(() {
      _wrong = null;
      if (k == 'x') {
        _typed = _typed.isEmpty ? '' : _typed.substring(0, _typed.length - 1);
      } else {
        _typed += k;
      }
    });
    if (_typed.length < 4) return;
    _busy = true;
    final s = AppState.read(context), t = s.t, typed = _typed;
    await Future<void>.delayed(const Duration(milliseconds: 120));
    String? wrong;
    if (widget.setting) {
      if (_first.isEmpty) {
        _first = typed;
      } else if (_first == typed) {
        await s.pin.set(typed);
        if (mounted) Navigator.pop(context);
        return s.say(t('গোপন নম্বর চালু হয়েছে', 'The PIN is on'));
      } else {
        _first = '';
        wrong = t('দুইবার এক হয়নি। আবার দিন।', 'The two did not match. Start again.');
      }
    } else if (await s.pin.check(typed)) {
      if (!mounted) return;
      return widget.onOpen == null ? Navigator.pop(context, true) : widget.onOpen!();
    } else {
      final wait = await s.pin.wait();
      wrong = wait > Duration.zero
          ? t('৫ বার ভুল। ${t.digits(wait.inSeconds + 1)} সেকেন্ড পরে দিন।', 'Wrong 5 times. Wait ${wait.inSeconds + 1} seconds.')
          : t('ভুল নম্বর। আবার দিন।', 'Wrong number. Try again.');
    }
    if (!mounted) return;
    setState(() {
      _typed = '';
      _wrong = wrong;
      _busy = false;
    });
  }

  Future<void> _forgot() async {
    final s = AppState.read(context), t = s.t;
    try {
      await s.copier.remote!.confirmOwner();
      await s.pin.clear();
      s.say(t('গোপন নম্বর বন্ধ হয়েছে। আবার দিতে পারেন।', 'The PIN is off. You can set a new one.'));
      if (mounted) widget.onOpen == null ? Navigator.pop(context, true) : widget.onOpen!();
    } catch (e) {
      debugPrint('$e');
      s.warn(t('দোকানের Google অ্যাকাউন্ট মিলল না', 'That was not the shop’s Google account'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.of(context), t = s.t, main = C.main(s);
    return Scaffold(
      backgroundColor: C.ground,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(26, 20, 26, 16),
                child: Column(
                  children: [
                    Ic('lock', size: 52, color: main),
                    const SizedBox(height: 10),
                    Text(
                      !widget.setting
                          ? t('গোপন নম্বর দিন', 'Enter your PIN')
                          : _first.isEmpty
                          ? t('৪ সংখ্যার নম্বর বাছুন', 'Choose 4 digits')
                          : t('নম্বরটা আবার দিন', 'Enter them again'),
                      textAlign: TextAlign.center,
                      style: ts(26, 700),
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      label: '${t.digits(_typed.length)}/${t.digits(4)}',
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 4; i++)
                            Container(
                              width: 22,
                              height: 22,
                              margin: const EdgeInsets.symmetric(horizontal: 9),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i < _typed.length ? main : null,
                                border: Border.all(color: main, width: 3),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 46,
                      child: Center(
                        child: Text(_wrong ?? '', textAlign: TextAlign.center, style: ts(17, 700, C.red)),
                      ),
                    ),
                    Pad(onKey: _key, height: 64),
                    const SizedBox(height: 10),
                    if (!widget.setting)
                      Tap(onTap: _forgot, ink: C.brown, child: Text(t('নম্বর ভুলে গেছি', 'I forgot it'))),
                  ],
                ),
              ),
            ),
            if (widget.onOpen == null)
              RoundIcon('back', label: t('পেছনে', 'Back'), onTap: () => Navigator.maybePop(context)),
          ],
        ),
      ),
    );
  }
}
