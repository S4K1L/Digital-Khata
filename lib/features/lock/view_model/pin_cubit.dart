import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/pin_repository.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../data/repositories/sync_repository.dart';
import '../../../data/services/notice_service.dart';

class PinState {
  const PinState({this.typed = '', this.again = false, this.wrong, this.opened = false});
  final String typed;

  /// Setting a PIN: the first entry is done and it is asked a second time.
  final bool again;
  final String? wrong;

  /// The screen may close.
  final bool opened;
}

/// A cubit, not a bloc: each key press changes the screen at once.
class PinCubit extends Cubit<PinState> {
  PinCubit(this._pin, this._sync, this._notices, this._shop, {required this.setting}) : super(const PinState());

  final PinRepository _pin;
  final SyncRepository _sync;
  final NoticeService _notices;
  final ShopRepository _shop;
  final bool setting;

  String _first = '';
  bool _busy = false;

  Future<void> press(String k) async {
    if (_busy || k == '00') return;
    final typed = k == 'x'
        ? (state.typed.isEmpty ? '' : state.typed.substring(0, state.typed.length - 1))
        : state.typed + k;
    emit(PinState(typed: typed, again: state.again));
    if (typed.length < 4) return;
    _busy = true;
    final t = _shop.words;
    await Future<void>.delayed(const Duration(milliseconds: 120));
    String? wrong;
    if (setting) {
      if (_first.isEmpty) {
        _first = typed;
      } else if (_first == typed) {
        await _pin.set(typed);
        _notices.say(t('গোপন নম্বর চালু হয়েছে', 'The PIN is on'));
        return _open();
      } else {
        _first = '';
        wrong = t('দুইবার এক হয়নি। আবার দিন।', 'The two did not match. Start again.');
      }
    } else if (await _pin.check(typed)) {
      return _open();
    } else {
      final wait = await _pin.wait();
      wrong = wait > Duration.zero
          ? t('৫ বার ভুল। ${t.digits(wait.inSeconds + 1)} সেকেন্ড পরে দিন।', 'Wrong 5 times. Wait ${wait.inSeconds + 1} seconds.')
          : t('ভুল নম্বর। আবার দিন।', 'Wrong number. Try again.');
    }
    _busy = false;
    if (!isClosed) emit(PinState(again: _first.isNotEmpty, wrong: wrong));
  }

  void _open() {
    if (!isClosed) emit(PinState(typed: state.typed, again: state.again, opened: true));
  }

  /// Signing in to the shop's Google account removes a forgotten PIN.
  Future<void> forgot() async {
    final t = _shop.words;
    try {
      await _sync.remote!.confirmOwner();
      await _pin.clear();
      _notices.say(t('গোপন নম্বর বন্ধ হয়েছে। আবার দিতে পারেন।', 'The PIN is off. You can set a new one.'));
      _open();
    } catch (e) {
      addError(e);
      _notices.warn(t('দোকানের Google অ্যাকাউন্ট মিলল না', 'That was not the shop’s Google account'));
    }
  }
}
