import 'dart:convert';
import 'dart:math';

import 'package:auth_app/data/services/account_payload_storage.dart';
import 'package:auth_app/data/services/account_vault_cipher.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:crypto/crypto.dart';

class AccountRowVault {
  AccountRowVault(this.storage, this.cipher);
  final DriftAccountPayloadStorage storage;
  final AccountVaultCipher cipher;
  final _random = Random.secure();
  String? _manifest;
  String? _keyId;
  Map<String, ({String json, Map<String, dynamic> reference})> _cache = {};
  List<AuthenticatorAccount>? _accounts;
  String? _tagsJson;

  List<AuthenticatorAccount>? cachedAccounts(String manifest) =>
      _manifest == manifest ? _accounts : null;

  static bool isManifest(Object? value) =>
      value is Map<String, dynamic> &&
      value['schemaVersion'] == 3 &&
      value['format'] == 'tokn-account-rows';

  void clear() {
    _manifest = null;
    _keyId = null;
    _cache = {};
    _accounts = null;
    _tagsJson = null;
  }

  Future<List<AuthenticatorAccount>> read(
    Map<String, dynamic> manifest,
    String encryptedManifest,
    void Function() checkSession,
  ) async {
    checkSession();
    if (_manifest == encryptedManifest && _accounts != null) return _accounts!;
    final references = manifest['accounts'];
    if (references is! List) {
      throw const FormatException('Invalid account manifest.');
    }
    final mode = cipher.envelope(encryptedManifest);
    final accounts = <AuthenticatorAccount>[];
    final cache = <String, ({String json, Map<String, dynamic> reference})>{};
    final keys = <String>{};
    final ids = <String>{};
    final validated = <Map<String, dynamic>>[];
    for (final reference in references) {
      if (reference is! Map<String, dynamic> ||
          reference['id'] is! String ||
          reference['key'] is! String ||
          reference['hash'] is! String ||
          !ids.add(reference['id'] as String) ||
          !keys.add(reference['key'] as String)) {
        throw const FormatException('Invalid account manifest.');
      }
      validated.add(reference);
    }
    final rows = await storage.readAccountRows(keys);
    checkSession();
    final payloads = <String>[];
    for (final reference in validated) {
      final raw = rows[reference['key']];
      if (raw == null ||
          sha256.convert(utf8.encode(raw)).toString() != reference['hash']) {
        throw const FormatException('Account row is missing or corrupted.');
      }
      payloads.add(raw);
    }
    // Load the key once through the current manifest's authentication mode,
    // then decrypt every row together in one background worker.
    final plaintexts = await cipher.decryptMany(
      payloads,
      keyAccessPayload: encryptedManifest,
    );
    checkSession();
    for (var index = 0; index < validated.length; index++) {
      final reference = validated[index];
      final json = plaintexts[index];
      final account = AuthenticatorAccount.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
      if (account.id != reference['id']) {
        throw const FormatException('Invalid account identity.');
      }
      accounts.add(account);
      cache[account.id] = (json: json, reference: reference);
    }
    checkSession();
    _cache = cache;
    _keyId = mode['keyId'] as String;
    _manifest = encryptedManifest;
    _tagsJson = jsonEncode(manifest['tags']);
    return _accounts = List.unmodifiable(accounts);
  }

  Future<void> write(
    List<AuthenticatorAccount> accounts,
    List<String> tags,
    String previous,
    void Function() checkSession,
  ) async {
    checkSession();
    await cipher.prepare(previous);
    checkSession();
    final mode = cipher.envelope(previous);
    final changed = <String, String>{};
    final references = <Map<String, dynamic>>[];
    final cache = <String, ({String json, Map<String, dynamic> reference})>{};
    final jobs =
        <({String key, String json, Map<String, dynamic> reference})>[];
    for (final account in accounts) {
      if (cache.containsKey(account.id)) {
        throw const FormatException('Duplicate account ID.');
      }
      final json = jsonEncode(account.toJson());
      final old = _keyId == mode['keyId'] ? _cache[account.id] : null;
      final Map<String, dynamic> reference;
      if (old != null && old.json == json) {
        reference = old.reference;
      } else {
        final key =
            '${DriftAccountPayloadStorage.accountRowPrefix}${List.generate(16, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
        reference = {
          'id': account.id,
          'key': key,
        };
        jobs.add((key: key, json: json, reference: reference));
      }
      references.add(reference);
      cache[account.id] = (json: json, reference: reference);
    }
    final tagsJson = jsonEncode(tags);
    if (_manifest == previous &&
        jobs.isEmpty &&
        _tagsJson == tagsJson &&
        _accounts?.length == accounts.length &&
        List.generate(
          accounts.length,
          (index) => _accounts![index].id == accounts[index].id,
        ).every((same) => same)) {
      return;
    }
    final encryptedRows = await cipher.encryptMany(
      jobs.map((job) => job.json).toList(),
      authenticated: mode['authenticated'] as bool,
    );
    checkSession();
    for (var index = 0; index < jobs.length; index++) {
      final job = jobs[index];
      final encrypted = encryptedRows[index];
      changed[job.key] = encrypted;
      job.reference['hash'] = sha256.convert(utf8.encode(encrypted)).toString();
    }
    final encrypted = await cipher.encrypt(
      jsonEncode({
        'schemaVersion': 3,
        'format': 'tokn-account-rows',
        'accounts': references,
        'tags': tags,
      }),
      authenticated: mode['authenticated'] as bool,
    );
    checkSession();
    await storage.commitAccountRows(
      manifest: encrypted,
      changedRows: changed,
      retainedKeys: references.map((ref) => ref['key'] as String).toSet(),
      checkSession: checkSession,
    );
    checkSession();
    _manifest = encrypted;
    _keyId = mode['keyId'] as String;
    _cache = cache;
    _tagsJson = tagsJson;
    _accounts = List.unmodifiable(accounts);
  }
}
