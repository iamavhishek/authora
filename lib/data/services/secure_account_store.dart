import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:auth_app/domain/models/auth_account.dart';

class SecureAccountStore {
  const SecureAccountStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  static const _accountsKey = 'authly.accounts.v1';
  final FlutterSecureStorage _storage;
  Future<List<AuthAccount>> read() async {
    final raw = await _storage.read(key: _accountsKey);
    if (raw == null || raw.isEmpty) return [];
    return (jsonDecode(raw) as List<dynamic>)
        .map((value) => AuthAccount.fromJson(value as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<void> write(List<AuthAccount> accounts) => _storage.write(
    key: _accountsKey,
    value: jsonEncode(accounts.map((a) => a.toJson()).toList()),
  );
}
