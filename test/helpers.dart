import 'dart:io';
import 'dart:ui' as ui;

import 'package:digital_khata/app/app.dart';
import 'package:digital_khata/core/widgets/widgets.dart';
import 'package:digital_khata/data/services/local_store.dart';
import 'package:digital_khata/data/services/voice_service.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_shop.dart';

export 'test_shop.dart';

class QuietVoice extends VoiceService {
  final spoken = <String>[];
  String? hears = 'রহিম';
  @override
  Future<void> speak(String text, {required bool bangla}) async => spoken.add(text);
  @override
  Future<String?> listen({required bool bangla}) async => hears;
}

Future<void> loadFonts() async {
  for (final (family, file) in const [
    ('Anek', 'AnekBangla.ttf'),
    ('Baloo', 'BalooDa2.ttf'),
    ('Galada', 'Galada-Regular.ttf'),
    ('Kalam', 'Kalam-Bold.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

final clock = DateTime(2026, 12, 29, 10);

/// A shop with a few customers. Rahim owes 710.
TestShop sampleShop({bool bangla = true}) {
  var now = clock.subtract(const Duration(days: 12));
  final s = TestShop(Store.memory(), now: () => now = now.add(const Duration(milliseconds: 1)))
    ..begin(bangla ? 'মান্নান স্টোর' : 'Mannan Store')
    ..setShop(Shop(name: bangla ? 'মান্নান স্টোর' : 'Mannan Store', address: 'Savar', bangla: bangla, ready: true));
  for (final (i, p) in [7000, 18000, 13000, 12000, 1200, 6000, 4500, 1000, 4000].indexed) {
    final g = s.goods[i];
    s.saveGood(old: g, name: s.t.name(g.bn, g.en), unit: g.unit, price: p, pic: g.pic);
  }
  String add(String bn, String en, int face, int cover, int opening) => s.addCustomer(
    name: bangla ? bn : en, face: face, cover: cover, opening: opening, tel: '01555-010101', //
  );
  add('সালমা আক্তার', 'Salma Akter', 2, 1, 125000);
  final karim = add('করিম', 'Karim', 1, 2, 30000);
  s.addEntry(s.newMoney(karim, 30000, Method.cash));
  add('জাহিদ হাসান', 'Zahid Hasan', 3, 3, 0);
  now = clock.subtract(const Duration(days: 9));
  final rahim = add('রহিম', 'Rahim', 0, 0, 45000);
  s.addEntry(s.newMoney(rahim, 20000, Method.cash));
  now = clock.subtract(const Duration(hours: 1));
  s.addEntry(
    s.newGoods(rahim, [
      Line.of(s.goodNamed('চাল')!, qty: 5000),
      Line.of(s.goodNamed('তেল')!),
      Line.of(s.goodNamed('চিনি')!),
    ], 20000),
  );
  now = clock;
  s.app.entries.fresh = null;
  return s;
}

String idOf(TestShop s, String name) => s.customers.firstWhere((c) => c.name == name).id;

extension Phone on WidgetTester {
  Future<QuietVoice> open(TestShop s, {Size size = const Size(360, 740), double text = 1, bool locked = false}) async {
    view.physicalSize = size * 2;
    view.devicePixelRatio = 2;
    platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
    final voice = QuietVoice();
    await pumpWidget(KhataApp(app: s.app, voice: voice, locked: locked));
    await settle();
    return voice;
  }

  /// Lets pictures decode and movements finish.
  Future<void> settle() async {
    await runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    for (var i = 0; i < 12; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> go(Object what) async {
    final f = switch (what) {
      final String s => find.text(s),
      final Finder f => f,
      _ => throw ArgumentError(what),
    };
    await ensureVisible(f.last);
    await pump();
    await tap(f.last);
    await settle();
  }

  Future<void> type(String digits) async {
    for (final d in digits.split('')) {
      await tap(find.descendant(of: find.byType(Pad), matching: find.text(d)).last);
      await pump();
    }
  }

  /// Saves what is on screen when LOOK names a folder.
  Future<void> look(String name) async {
    final dir = Platform.environment['LOOK'];
    if (dir == null) return;
    await runAsync(() async {
      final v = binding.renderViews.first;
      final image = await (v.debugLayer! as OffsetLayer).toImage(Offset.zero & view.physicalSize);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> close() async {
    await pumpWidget(const SizedBox());
  }
}
