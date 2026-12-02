import 'package:flutter/foundation.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/account_transfer_codec.dart';
import 'package:authora/data/services/transfer_file_service.dart';
import 'package:authora/data/services/transfer_password_cipher.dart';
import 'package:authora/domain/models/account_transfer.dart';

class AccountTransferRepository {
  AccountTransferRepository({
    required this.accounts,
    required this.security,
    required this.files,
    required this.waitForAccess,
    this.codec = const AccountTransferCodec(),
  });

  final AuthenticatorRepository accounts;
  final SecurityRepository security;
  final TransferFileService files;
  final Future<void> Function() waitForAccess;
  final AccountTransferCodec codec;

  /// In-memory staged import draft, shared by the transfer query bloc
  /// (which previews + stages) and the transfer mutation bloc (which
  /// confirms + consumes). Never persisted; holds secrets until consumed
  /// or cleared, so blocs never pass credential bytes through UI events.
  AccountTransfer? _staged;

  void stageBackup(AccountTransfer? backup) => _staged = backup;

  AccountTransfer? takeStagedBackup() {
    final backup = _staged;
    _staged = null;
    return backup;
  }

  void clearStagedBackup() => _staged = null;

  Future<void> _authenticate() async {
    if (!await security.canAuthenticate() || !await security.authenticate()) {
      throw const FormatException(
        'Authentication is required. Try again to continue.',
      );
    }
    await waitForAccess();
  }

  Future<bool> export(
    TransferFormat format, {
    bool demo = false,
    Future<String?> Function()? requestPassword,
    required bool Function() isActive,
  }) async {
    AccountTransfer backup;
    if (demo) {
      if (format == TransferFormat.html) {
        throw const FormatException('Choose JSON or SQL for a demo.');
      }
      backup = codec.demo();
    } else {
      if (format == TransferFormat.authora) {
        await waitForAccess();
      } else {
        await _authenticate();
      }
      if (!isActive()) return false;
      final epoch = accounts.store.accessEpoch;
      final records = await accounts.loadAccounts();
      final tags = await accounts.store.readTags();
      if (accounts.store.accessEpoch != epoch || !isActive()) return false;
      if (records.isEmpty) {
        throw const FormatException('There are no accounts to export.');
      }
      backup = AccountTransfer(records, tags);
    }
    codec.validateForExport(backup);
    String content;
    if (format == TransferFormat.authora) {
      final password = await requestPassword?.call();
      if ((requestPassword != null && password == null) || !isActive()) {
        return false;
      }
      // Encoded off the UI isolate and verified to decode before it is
      // encrypted, so the saved .authora file can always be restored.
      final plaintext = await _encodeOffMain(
        backup,
        TransferFormat.json,
        verifyAs: TransferFormat.json,
      );
      content = await accounts.store.encryptExport(
        plaintext,
        password: password,
      );
    } else {
      content = await _encodeOffMain(
        backup,
        format,
        verifyAs: format == TransferFormat.json || format == TransferFormat.sql
            ? format
            : null,
      );
    }
    if (!isActive()) return false;
    return files.save(content, format, demo: demo);
  }

  /// Encoding (and the decode check) can take long for large vaults or HTML
  /// with many QR codes, so it runs in a worker isolate, never on the UI one.
  Future<String> _encodeOffMain(
    AccountTransfer backup,
    TransferFormat format, {
    TransferFormat? verifyAs,
  }) {
    if (codec.runtimeType != AccountTransferCodec) {
      return Future.value(_encodeVerified(codec, backup, format, verifyAs));
    }
    return compute(
      _encodeInWorker,
      (backup: backup, format: format, verifyAs: verifyAs),
      debugLabel: 'transfer-encode',
    );
  }

  Future<AccountTransfer> _decodeOffMain(
    String content,
    TransferFormat format,
  ) {
    if (codec.runtimeType != AccountTransferCodec) {
      return Future.value(codec.decode(content, format));
    }
    return compute(
      _decodeInWorker,
      (content: content, format: format),
      debugLabel: 'transfer-decode',
    );
  }

  Future<AccountTransfer?> preview({
    required bool Function() isActive,
    Future<String?> Function()? requestPassword,
  }) async {
    final selected = await files.pick();
    if (selected == null || !isActive()) return null;
    var content = selected.content;
    if (selected.format == TransferFormat.authora) {
      final password = await requestPassword?.call();
      if (password == null || !isActive()) return null;
      content = await TransferPasswordCipher().decrypt(content, password);
      if (!isActive()) return null;
    }
    final backup = await _decodeOffMain(
      content,
      selected.format == TransferFormat.authora
          ? TransferFormat.json
          : selected.format,
    );
    // Preview only decodes the file; the confirmed import authenticates once.
    if (!isActive()) return null;
    return backup;
  }

  Future<({int added, int skipped})?> import(
    AccountTransfer backup, {
    required bool Function() isActive,
  }) async {
    await _authenticate();
    if (!isActive()) return null;
    return accounts.importAccounts(backup.accounts, tags: backup.tags);
  }
}

String _encodeVerified(
  AccountTransferCodec codec,
  AccountTransfer backup,
  TransferFormat format,
  TransferFormat? verifyAs,
) {
  final content = codec.encode(backup, format);
  if (verifyAs != null) codec.decode(content, verifyAs);
  return content;
}

String _encodeInWorker(
  ({AccountTransfer backup, TransferFormat format, TransferFormat? verifyAs})
  request,
) => _encodeVerified(
  const AccountTransferCodec(),
  request.backup,
  request.format,
  request.verifyAs,
);

AccountTransfer _decodeInWorker(
  ({String content, TransferFormat format}) request,
) => const AccountTransferCodec().decode(request.content, request.format);
