import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/pin_repository.dart';
import '../../../data/repositories/sync_repository.dart';

sealed class LockEvent {
  const LockEvent();
}

class LockAppPaused extends LockEvent {
  const LockAppPaused();
}

class LockAppResumed extends LockEvent {
  const LockAppResumed();
}

class LockOpened extends LockEvent {
  const LockOpened();
}

class LockState {
  const LockState({required this.locked});
  final bool locked;
}

/// Locks the app after it has been away, and nudges the copy along when it leaves or returns.
class LockBloc extends Bloc<LockEvent, LockState> {
  LockBloc(this._pin, this._sync, {required bool locked}) : super(LockState(locked: locked)) {
    DateTime? left;
    on<LockAppPaused>((e, emit) {
      left = DateTime.now();
      if (_sync.store.waiting > 0) unawaited(_sync.copy());
    });
    on<LockAppResumed>((e, emit) async {
      if (_sync.store.waiting > 0) _sync.nudge();
      final away = left == null ? Duration.zero : DateTime.now().difference(left!);
      if (away > const Duration(minutes: 2) && await _pin.isSet()) emit(const LockState(locked: true));
    });
    on<LockOpened>((e, emit) => emit(const LockState(locked: false)));
  }

  final PinRepository _pin;
  final SyncRepository _sync;

  Future<bool> hasPin() => _pin.isSet();
  Future<void> removePin() => _pin.clear();
}
