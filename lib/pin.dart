import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the PIN is kept: this phone's protected storage, never the cloud.
abstract class Vault {
  Future<String?> read(String key);
  Future<void> write(String key, String? value);
}

class PhoneVault implements Vault {
  static const _s = FlutterSecureStorage();
  @override
  Future<String?> read(String key) => _s.read(key: key);
  @override
  Future<void> write(String key, String? value) => value == null ? _s.delete(key: key) : _s.write(key: key, value: value);
}

class MemoryVault implements Vault {
  final _m = <String, String>{};
  @override
  Future<String?> read(String key) async => _m[key];
  @override
  Future<void> write(String key, String? value) async => value == null ? _m.remove(key) : _m[key] = value;
}

class Pin {
  Pin(this.vault, {this.now = DateTime.now});
  final Vault vault;
  final DateTime Function() now;

  String _hash(String salt, String pin) {
    var d = utf8.encode('$salt:$pin') as List<int>;
    for (var i = 0; i < 20000; i++) {
      d = sha256.convert(d).bytes;
    }
    return base64Encode(d);
  }

  Future<bool> isSet() async {
    try {
      return await vault.read('pin') != null;
    } catch (_) {
      return false; // protected storage is unavailable, so no PIN could have been set here
    }
  }

  Future<void> set(String pin) async {
    final r = Random.secure(), salt = base64Encode([for (var i = 0; i < 16; i++) r.nextInt(256)]);
    await vault.write('pin', '$salt|${_hash(salt, pin)}');
    await vault.write('pinWrong', null);
  }

  Future<void> clear() async {
    await vault.write('pin', null);
    await vault.write('pinWrong', null);
  }

  /// How long to wait after five wrong tries.
  Future<Duration> wait() async {
    final w = (await vault.read('pinWrong'))?.split('|');
    if (w == null || int.parse(w[0]) < 5) return Duration.zero;
    final left = DateTime.parse(w[1]).add(const Duration(minutes: 1)).difference(now());
    return left.isNegative ? Duration.zero : left;
  }

  Future<bool> check(String pin) async {
    if (await wait() > Duration.zero) return false;
    final p = (await vault.read('pin'))?.split('|');
    if (p == null) return true;
    if (_hash(p[0], pin) == p[1]) {
      await vault.write('pinWrong', null);
      return true;
    }
    final n = int.parse((await vault.read('pinWrong'))?.split('|').first ?? '0');
    await vault.write('pinWrong', '${n >= 5 ? 1 : n + 1}|${now().toIso8601String()}');
    return false;
  }
}
