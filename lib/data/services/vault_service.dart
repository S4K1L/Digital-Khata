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
