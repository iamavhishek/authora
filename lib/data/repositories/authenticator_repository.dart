import 'dart:async';

import 'package:authora/data/services/enrollment_parser.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/domain/models/account_summary.dart';
import 'package:authora/domain/models/authenticator_account.dart';
import 'package:authora/domain/models/authenticator_config.dart';
import 'package:authora/domain/models/enrollment_preview.dart';
import 'package:authora/domain/models/generated_code.dart';
import 'package:authora/domain/models/hash_algorithm.dart';
import 'package:authora/domain/models/tag_names.dart';
import 'package:authora/domain/use_cases/generate_auth_code.dart';

/// Owns encrypted persistence and atomic state changes for authenticator
/// accounts. Returns plain models, never BLoC state. Throws typed
/// [FormatException]/[StateError] failures with UI-safe messages.
class AuthenticatorRepository {
  AuthenticatorRepository({
    required this.store,
    EnrollmentParser? enrollmentParser,
    GenerateAuthCode? generateAuthCode,
  }) : _parser = enrollmentParser ?? const EnrollmentParser(),
       _generate = generateAuthCode ?? const GenerateAuthCode();

  final SecureAccountStore store;
  final EnrollmentParser _parser;
  final GenerateAuthCode _generate;
  Future<void> _mutationQueue = Future<void>.value();

  static const int maxNotesLength = 10000;

  /// Validates user notes before they can be persisted or exported. Backups
  /// reject notes beyond this limit, so the editors and repository must too.
  static void validateNotes(String? notes) {
    if (notes != null && notes.trim().length > maxNotesLength) {
      throw const FormatException('Notes can be at most 10,000 characters.');
    }
  }

  Future<List<AuthenticatorAccount>> loadAccounts() async =>
      (await store.read()).where((a) => a.deletedAt == null).toList();

  Future<List<AccountSummary>> loadTrashedSummaries() async =>
      (await store.read())
          .where((a) => a.deletedAt != null)
          .map(AccountSummary.fromAccount)
          .toList();

  Future<void> saveAccounts(List<AuthenticatorAccount> accounts) =>
      store.write(accounts);

  Future<AccountSummary> accountDetails(String id) async {
    final account = (await loadAccounts()).where((a) => a.id == id).firstOrNull;
    if (account == null) throw const FormatException('Account not found.');
    return AccountSummary.fromAccount(account);
  }

  Future<void> updateDetails({
    required String id,
    String? issuer,
    String? label,
    List<String>? tags,
    String? notes,
    String? iconSlug,
  }) => _serializeMutation(() async {
    final accounts = List<AuthenticatorAccount>.from(await store.read());
    final index = accounts.indexWhere((a) => a.id == id && a.deletedAt == null);
    if (index < 0) throw const FormatException('Account not found.');
    if ((issuer != null && issuer.trim().isEmpty) ||
        (label != null && label.trim().isEmpty)) {
      throw const FormatException('Enter a service and account name.');
    }
    validateNotes(notes);
    accounts[index] = accounts[index].copyWith(
      issuer: issuer?.trim(),
      label: label?.trim(),
      tags: tags == null ? null : TagNames.normalize(tags),
      notes: notes?.trim(),
      iconSlug: iconSlug,
    );
    await saveAccounts(accounts);
  });

  Future<String> enrollmentUriFor(String id) async {
    final account = (await loadAccounts()).where((a) => a.id == id).firstOrNull;
    if (account == null) throw const FormatException('Account not found.');
    return enrollmentUriForAccount(account);
  }

  static String enrollmentUriForAccount(AuthenticatorAccount account) {
    final parameters = <String, String>{
      'issuer': account.issuer,
      'secret': account.secret,
    };
    switch (account.config) {
      case TotpConfig(:final algorithm, :final digits, :final periodSeconds):
        parameters.addAll({
          'algorithm': algorithm.wireName,
          'digits': '$digits',
          'period': '$periodSeconds',
        });
      case HotpConfig(:final algorithm, :final digits, :final counter):
        parameters.addAll({
          'algorithm': algorithm.wireName,
          'digits': '$digits',
          'counter': '$counter',
        });
      case SteamConfig():
        break;
      case LegacyConfig():
        throw const FormatException('Unsupported legacy account.');
    }
    return Uri(
      scheme: 'otpauth',
      host: account.kind,
      path: '${account.issuer}:${account.label}',
      queryParameters: parameters,
    ).toString();
  }

  GeneratedCode codeFor(AuthenticatorAccount account, DateTime now) =>
      _generate(
        account,
        now: now,
      ).copyWith(tags: account.tags, iconSlug: account.iconSlug);

  /// Parses [uri] without persisting. Throws [EnrollmentFailure] on invalid
  /// input; weak secrets surface as a failure with
  /// [EnrollmentFailureKind.weakSecret] unless [confirmWeak] is true.
  EnrollmentDraft previewEnrollment(String uri, {bool confirmWeak = false}) {
    final result = _parser.parse(uri);
    if (result.failure != null) throw result.failure!;
    final draft = result.draft!;
    if (draft.requiresWeakConfirmation && !confirmWeak) {
      throw EnrollmentFailure(
        EnrollmentFailureKind.weakSecret,
        draft.secretStrength?.message ?? 'This key is weaker than recommended.',
      );
    }
    return draft;
  }

  Future<void> addFromUri(
    String uri, {
    bool confirmWeak = false,
  }) => _serializeMutation(() async {
    final draft = previewEnrollment(uri, confirmWeak: confirmWeak);
    await _insert(draft.account);
  });

  Future<void> addDraft(EnrollmentDraft draft) =>
      _serializeMutation(() => _insert(draft.account));

  /// The account that already holds [account]'s credential, if any
  /// (including one in Trash). Same rule [addDraft] uses to refuse duplicates.
  Future<({String id, bool inTrash})?> findExisting(
    AuthenticatorAccount account,
  ) async {
    for (final item in await store.read()) {
      if (_sameCredential(item, account)) {
        return (id: item.id, inTrash: item.deletedAt != null);
      }
    }
    return null;
  }

  static bool _sameCredential(
    AuthenticatorAccount a,
    AuthenticatorAccount b,
  ) =>
      a.issuer == b.issuer &&
      a.label == b.label &&
      a.kind == b.kind &&
      a.secret == b.secret;

  /// Builds a safe review-screen model from [uri] without persisting.
  /// Returns both the safe preview and the full draft (the draft stays in
  /// the BLoC's private memory until the user confirms).
  (EnrollmentPreview, EnrollmentDraft) preview(String uri) {
    final result = _parser.parse(uri);
    if (result.failure != null) throw result.failure!;
    final draft = result.draft!;
    final account = draft.account;
    final config = account.config;
    HashAlgorithm? algorithm;
    int? digits;
    int? period;
    int? counter;
    switch (config) {
      case TotpConfig(
        algorithm: final totpAlgorithm,
        digits: final totpDigits,
        periodSeconds: final totpPeriod,
      ):
        algorithm = totpAlgorithm;
        digits = totpDigits;
        period = totpPeriod;
      case HotpConfig(
        algorithm: final hotpAlgorithm,
        digits: final hotpDigits,
        counter: final hotpCounter,
      ):
        algorithm = hotpAlgorithm;
        digits = hotpDigits;
        counter = hotpCounter;
      case SteamConfig(periodSeconds: final steamPeriod):
        period = steamPeriod;
      case LegacyConfig():
        throw const FormatException('Unsupported legacy account.');
    }
    return (
      EnrollmentPreview(
        issuer: account.issuer,
        label: account.label,
        kind: account.kind,
        algorithm: algorithm?.wireName.toUpperCase(),
        digits: digits,
        periodSeconds: period,
        counter: counter,
        strengthMessage: draft.secretStrength?.message,
        requiresWeakConfirmation: draft.requiresWeakConfirmation,
        legacyMessage: draft.legacyMessage,
      ),
      draft,
    );
  }

  Future<void> _insert(AuthenticatorAccount account) async {
    final accounts = await store.read();
    if (accounts.any((item) => _sameCredential(item, account))) {
      throw const FormatException(
        'That account already exists, including in Trash.',
      );
    }
    await saveAccounts([
      ...accounts,
      account.copyWith(createdAt: DateTime.now().toUtc()),
    ]);
  }

  Future<({int added, int skipped})> importAccounts(
    List<AuthenticatorAccount> imported, {
    List<String> tags = const [],
  }) => _serializeMutation(() async {
    final epoch = store.accessEpoch;
    for (final account in imported) {
      SecureAccountStore.validateAccount(account);
    }
    final accounts = [...await store.read()];
    _requireEpoch(epoch);
    var added = 0;
    for (final account in imported) {
      // Never overwrite an existing credential or rewind its HOTP counter,
      // even when the existing account is in Trash or has been renamed.
      final existingIndex = accounts.indexWhere(
        (item) => item.kind == account.kind && item.secret == account.secret,
      );
      if (existingIndex >= 0) {
        // A trashed account is brought back untouched (its own counter and
        // settings are kept); a live one is skipped as before.
        if (accounts[existingIndex].deletedAt != null) {
          accounts[existingIndex] = accounts[existingIndex].copyWith(
            clearDeletedAt: true,
          );
          added++;
        }
        continue;
      }
      var id = account.id;
      var suffix = 1;
      while (accounts.any((item) => item.id == id)) {
        id = '${account.id}-import-${suffix++}';
      }
      accounts.add(
        account.copyWith(
          id: id,
          createdAt: account.createdAt ?? DateTime.now().toUtc(),
          clearDeletedAt: true,
        ),
      );
      added++;
    }
    await store.writeWithTags(accounts, tags);
    _requireEpoch(epoch);
    return (added: added, skipped: imported.length - added);
  });

  Future<void> addManualTotp({
    required String issuer,
    required String label,
    required String secret,
    HashAlgorithm algorithm = HashAlgorithm.sha1,
    int digits = 6,
    int periodSeconds = 30,
    bool confirmWeak = false,
  }) => addFromUri(
    Uri(
      scheme: 'otpauth',
      host: 'totp',
      path: '$issuer:$label',
      queryParameters: {
        'secret': secret,
        'issuer': issuer,
        'algorithm': algorithm.wireName,
        'digits': '$digits',
        'period': '$periodSeconds',
      },
    ).toString(),
    confirmWeak: confirmWeak,
  );

  Future<void> addManualHotp({
    required String issuer,
    required String label,
    required String secret,
    required int counter,
    HashAlgorithm algorithm = HashAlgorithm.sha1,
    int digits = 6,
    bool confirmWeak = false,
  }) => addFromUri(
    Uri(
      scheme: 'otpauth',
      host: 'hotp',
      path: '$issuer:$label',
      queryParameters: {
        'secret': secret,
        'issuer': issuer,
        'algorithm': algorithm.wireName,
        'digits': '$digits',
        'counter': '$counter',
      },
    ).toString(),
    confirmWeak: confirmWeak,
  );

  Future<void> addManualSteam({
    required String issuer,
    required String label,
    required String sharedSecret,
  }) => addFromUri(
    Uri(
      scheme: 'otpauth',
      host: 'steam',
      path: '$issuer:$label',
      queryParameters: {'secret': sharedSecret, 'issuer': issuer},
    ).toString(),
  );

  /// The single explicit HOTP state transition. The imported counter is the
  /// next counter to use: returns the code for it and atomically persists
  /// `counter + 1`. Never triggered by rebuilds, refreshes, or timer ticks —
  /// only by an explicit user Generate action.
  Future<GeneratedCode> advanceHotp(String accountId) =>
      _serializeMutation(() async {
        final epoch = store.accessEpoch;
        final accounts = await store.read();
        _requireEpoch(epoch);
        final index = accounts.indexWhere((a) => a.id == accountId);
        if (index == -1) {
          throw const FormatException('Account not found.');
        }
        final account = accounts[index];
        final config = account.config;
        if (config is! HotpConfig) {
          throw const FormatException('Not an HOTP account.');
        }
        if (account.deletedAt != null) {
          throw const FormatException('Account is in Trash.');
        }
        if (config.counter > 0x7FFFFFFFFFFFFFFE) {
          throw const FormatException('HOTP counter overflow.');
        }
        final code = _generate(account, now: DateTime.now());
        final updated = List<AuthenticatorAccount>.from(accounts)
          ..[index] = account.copyWith(
            config: HotpConfig(
              algorithm: config.algorithm,
              digits: config.digits,
              counter: config.counter + 1,
            ),
          );
        await saveAccounts(updated);
        _requireEpoch(epoch);
        return code.copyWithCounter(config.counter);
      });

  /// Resynchronization: set a higher counter explicitly. Moving backwards
  /// requires [allowBackward] (UI must authenticate + warn first).
  Future<void> updateHotpCounter(
    String accountId,
    int newCounter, {
    bool allowBackward = false,
  }) => _serializeMutation(() async {
    if (newCounter < 0 || newCounter > 0x7FFFFFFFFFFFFFFF) {
      throw const FormatException('The HOTP counter is invalid.');
    }
    final accounts = await store.read();
    final index = accounts.indexWhere((a) => a.id == accountId);
    if (index == -1) throw const FormatException('Account not found.');
    final account = accounts[index];
    final config = account.config;
    if (config is! HotpConfig) {
      throw const FormatException('Not an HOTP account.');
    }
    if (newCounter < config.counter && !allowBackward) {
      throw const FormatException(
        'Moving the counter backwards requires confirmation.',
      );
    }
    final updated = List<AuthenticatorAccount>.from(accounts)
      ..[index] = account.copyWith(
        config: HotpConfig(
          algorithm: config.algorithm,
          digits: config.digits,
          counter: newCounter,
        ),
      );
    await saveAccounts(updated);
  });

  /// Credential replacement: validates a new secret/config before
  /// atomically saving. Never reinterprets a secret in place.
  Future<void> replaceCredential(
    String accountId, {
    String? secret,
    AuthenticatorConfig? config,
    String? issuer,
    String? label,
  }) => _serializeMutation(() async {
    final accounts = await store.read();
    final index = accounts.indexWhere((a) => a.id == accountId);
    if (index == -1) throw const FormatException('Account not found.');
    final current = accounts[index];
    final candidate = current.copyWith(
      secret: secret,
      config: config,
      issuer: issuer,
      label: label,
    );
    SecureAccountStore.validateAccount(candidate);
    final updated = List<AuthenticatorAccount>.from(accounts)
      ..[index] = candidate;
    await saveAccounts(updated);
  });

  Future<void> remove(String id) => _serializeMutation(() async {
    final accounts = await store.read();
    await saveAccounts(
      accounts
          .map(
            (account) => account.id == id
                ? account.copyWith(deletedAt: DateTime.now())
                : account,
          )
          .toList(growable: false),
    );
  });

  Future<void> restore(String id) => _serializeMutation(() async {
    final accounts = await store.read();
    await saveAccounts(
      accounts
          .map(
            (account) => account.id == id
                ? account.copyWith(clearDeletedAt: true)
                : account,
          )
          .toList(growable: false),
    );
  });

  Future<void> permanentlyDelete(String id) => _serializeMutation(() async {
    final accounts = await store.read();
    await saveAccounts(
      accounts.where((account) => account.id != id).toList(growable: false),
    );
  });

  void _requireEpoch(int epoch) {
    if (epoch != store.accessEpoch) {
      throw StateError('Account access session expired.');
    }
  }

  Future<T> _serializeMutation<T>(Future<T> Function() operation) {
    final completer = Completer<T>();
    _mutationQueue = _mutationQueue.then((_) async {
      try {
        completer.complete(await operation());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }
}

extension on GeneratedCode {
  GeneratedCode copyWithCounter(int counter) => GeneratedCode(
    accountId: accountId,
    issuer: issuer,
    label: label,
    kind: kind,
    code: code,
    nextCode: nextCode,
    counter: counter,
    secondsRemaining: secondsRemaining,
    progress: progress,
    tags: tags,
    iconSlug: iconSlug,
  );
}
