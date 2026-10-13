import 'dart:async';

import 'package:auth_app/domain/models/tag_names.dart';

import 'package:auth_app/data/services/enrollment_parser.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/domain/models/account_summary.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/enrollment_preview.dart';
import 'package:auth_app/domain/models/generated_code.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:auth_app/domain/use_cases/generate_auth_code.dart';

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
      case MotpConfig():
        break;
      case YaotpConfig():
        break;
    }
    return Uri(
      scheme: 'otpauth',
      host: account.kind,
      path: '${account.issuer}:${account.label}',
      queryParameters: parameters,
    ).toString();
  }

  GeneratedCode codeFor(
    AuthenticatorAccount account,
    DateTime now, {
    String? pin,
  }) => _generate(
    account,
    now: now,
    pin: pin ?? account.storedPin,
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
      case MotpConfig(periodSeconds: final motpPeriod):
        period = motpPeriod;
      case YaotpConfig(periodSeconds: final yaotpPeriod):
        period = yaotpPeriod;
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
    if (accounts.any(
      (item) =>
          item.issuer == account.issuer &&
          item.label == account.label &&
          item.kind == account.kind &&
          item.secret == account.secret,
    )) {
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
      if (accounts.any(
        (item) => item.kind == account.kind && item.secret == account.secret,
      )) {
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

  Future<void> addManualMotp({
    required String issuer,
    required String label,
    required String initSecret,
    String? pin,
  }) => _serializeMutation(() async {
    final result = _parser.parse(
      Uri(
        scheme: 'otpauth',
        host: 'motp',
        path: '$issuer:$label',
        queryParameters: {
          'secret': initSecret,
          'issuer': issuer,
          if (pin != null && pin.isNotEmpty) 'pin': pin,
        },
      ).toString(),
    );
    if (result.failure != null) throw result.failure!;
    await _insert(result.draft!.account);
  });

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

  /// Stores a legacy PIN inside the encrypted vault. Callers must have
  /// authenticated the user and shown the possession warning first.
  Future<void> setStoredPin(String accountId, String pin) =>
      _serializeMutation(() async {
        final accounts = await store.read();
        final index = accounts.indexWhere((a) => a.id == accountId);
        if (index == -1) throw const FormatException('Account not found.');
        final account = accounts[index];
        if (account.config is! MotpConfig && account.config is! YaotpConfig) {
          throw const FormatException('This account does not use a PIN.');
        }
        final config = account.config;
        final candidate = account.copyWith(
          storedPin: pin,
          config: config is MotpConfig
              ? const MotpConfig(
                  pinPolicy: MotpPinPolicy.stored,
                  hasStoredPin: true,
                )
              : config,
        );
        SecureAccountStore.validateAccount(candidate);
        final updated = List<AuthenticatorAccount>.from(accounts)
          ..[index] = candidate;
        await saveAccounts(updated);
      });

  Future<void> clearStoredPin(String accountId) => _serializeMutation(() async {
    final accounts = await store.read();
    final index = accounts.indexWhere((a) => a.id == accountId);
    if (index == -1) throw const FormatException('Account not found.');
    final updated = List<AuthenticatorAccount>.from(accounts)
      ..[index] = accounts[index].copyWith(
        clearStoredPin: true,
        config: accounts[index].config is MotpConfig
            ? const MotpConfig(pinPolicy: MotpPinPolicy.askEveryTime)
            : accounts[index].config,
      );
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
    pinRequired: pinRequired,
    tags: tags,
    iconSlug: iconSlug,
  );
}
