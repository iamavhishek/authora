import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/services/account_access_guard.dart';
import 'package:authora/data/services/enrollment_parser.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/domain/models/authenticator_config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/two_fas_fixture.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

/// Real store + real repository over an in-memory storage map.
class Harness {
  Harness(this.backing, this.guard, this.store, this.repository);
  final Map<String, String?> backing;
  final AccountAccessGuard guard;
  final SecureAccountStore store;
  final AuthenticatorRepository repository;
}

Harness makeHarness() {
  final storage = _MockSecureStorage();
  final backing = <String, String?>{};
  when(
    () => storage.read(key: any(named: 'key')),
  ).thenAnswer((invocation) async {
    final key = invocation.namedArguments[const Symbol('key')] as String;
    return backing[key];
  });
  when(
    () => storage.write(
      key: any(named: 'key'),
      value: any(named: 'value'),
    ),
  ).thenAnswer((invocation) async {
    final key = invocation.namedArguments[const Symbol('key')] as String;
    final value = invocation.namedArguments[const Symbol('value')] as String?;
    backing[key] = value;
  });
  when(
    () => storage.delete(key: any(named: 'key')),
  ).thenAnswer((invocation) async {
    final key = invocation.namedArguments[const Symbol('key')] as String;
    backing.remove(key);
  });
  final guard = AccountAccessGuard()..unlock();
  final store = SecureAccountStore(guard, storage: storage);
  return Harness(
    backing,
    guard,
    store,
    AuthenticatorRepository(store: store),
  );
}

const _hotpUri =
    'otpauth://hotp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example&counter=7';

void main() {
  test(
    'adding an account persists its added date through metadata edits',
    () async {
      final harness = makeHarness();
      final before = DateTime.now().toUtc();
      await harness.repository.addFromUri(_hotpUri, confirmWeak: true);
      final account = (await harness.repository.loadAccounts()).single;
      expect(account.createdAt, isNotNull);
      expect(account.createdAt!.isBefore(before), isFalse);
      expect(account.createdAt!.isAfter(DateTime.now().toUtc()), isFalse);
      await harness.repository.updateDetails(id: account.id, issuer: 'Renamed');
      final restored = (await AuthenticatorRepository(
        store: harness.store,
      ).loadAccounts()).single;
      expect(restored.createdAt, account.createdAt);
    },
  );

  test(
    '2FAS QR imports after weak-key confirmation and generates TOTP',
    () async {
      final harness = makeHarness();
      await expectLater(
        harness.repository.addFromUri(twoFasTestUri),
        throwsA(
          isA<EnrollmentFailure>().having(
            (failure) => failure.kind,
            'kind',
            EnrollmentFailureKind.weakSecret,
          ),
        ),
      );
      expect(await harness.repository.loadAccounts(), isEmpty);
      await harness.repository.addFromUri(twoFasTestUri, confirmWeak: true);
      final restored = await AuthenticatorRepository(store: harness.store)
          .loadAccounts();
      final account = restored.single;
      expect(account.issuer, '2FAS');
      expect(account.label, 'Test token');
      expect(account.secret, '2FASTEST');
      expect(
        harness.repository.codeFor(account, DateTime.utc(2026, 10, 11)).code,
        matches(RegExp(r'^\d{6}$')),
      );
    },
  );

  test('metadata survives encrypted storage, trash and restore without changing credentials', () async {
    final harness = makeHarness();
    await harness.repository.addFromUri(_hotpUri, confirmWeak: true);
    final original = (await harness.repository.loadAccounts()).single;
    await harness.repository.updateDetails(
      id: original.id,
      issuer: 'Updated',
      label: 'new@example.com',
      tags: ['Work', 'work', ' Personal ', ''],
      notes: 'Private note',
    );
    final updated = (await harness.repository.loadAccounts()).single;
    expect(updated.tags, ['Work', 'Personal']);
    expect(updated.notes, 'Private note');
    expect(updated.secret, original.secret);
    expect((updated.config as HotpConfig).counter, 7);
    await harness.repository.remove(updated.id);
    await harness.repository.restore(updated.id);
    final restored = await harness.repository.accountDetails(updated.id);
    expect(restored.tags, ['Work', 'Personal']);
    expect(restored.notes, 'Private note');
  });

  test(
    'QR enrollment URI preserves HOTP parameters and does not advance counter',
    () async {
      final harness = makeHarness();
      await harness.repository.addFromUri(_hotpUri, confirmWeak: true);
      final original = (await harness.repository.loadAccounts()).single;
      final uri = await harness.repository.enrollmentUriFor(original.id);
      final exported = harness.repository
          .previewEnrollment(uri, confirmWeak: true)
          .account;
      expect(exported.secret, original.secret);
      expect(exported.issuer, original.issuer);
      expect(exported.label, original.label);
      expect((exported.config as HotpConfig).counter, 7);
      expect(
        ((await harness.repository.loadAccounts()).single.config as HotpConfig)
            .counter,
        7,
      );
    },
  );
  test('concurrent advances increment exactly once per operation', () async {
    final harness = makeHarness();
    await harness.repository.addFromUri(_hotpUri, confirmWeak: true);

    final results = await Future.wait([
      harness.repository.advanceHotp(
        (await harness.repository.loadAccounts()).single.id,
      ),
      harness.repository.advanceHotp(
        (await harness.repository.loadAccounts()).single.id,
      ),
    ]);

    // Sequential queue: first consumed counter 7, second counter 8.
    expect(results[0].counter, 7);
    expect(results[1].counter, 8);
    expect(results[0].code, isNot(results[1].code));
    final accounts = await harness.repository.loadAccounts();
    expect(
      (accounts.single.config as HotpConfig).counter,
      9,
    );
  });

  test(
    'refresh after advance replays the persisted counter, not a tick',
    () async {
      final harness = makeHarness();
      await harness.repository.addFromUri(_hotpUri, confirmWeak: true);
      final id = (await harness.repository.loadAccounts()).single.id;

      final first = await harness.repository.advanceHotp(id);
      expect(first.counter, 7);

      // A fresh load (as a UI refresh would) sees counter 8 persisted.
      final reloaded = await harness.repository.loadAccounts();
      expect((reloaded.single.config as HotpConfig).counter, 8);
      // The revealed code stays available from the advance result.
      expect(first.code, isNotEmpty);
    },
  );

  test('trash round trip preserves the HOTP counter', () async {
    final harness = makeHarness();
    await harness.repository.addFromUri(_hotpUri, confirmWeak: true);
    final id = (await harness.repository.loadAccounts()).single.id;
    await harness.repository.advanceHotp(id);

    await harness.repository.remove(id);
    expect(await harness.repository.loadAccounts(), isEmpty);
    final trashed = await harness.repository.loadTrashedSummaries();
    expect(trashed.single.id, id);
    expect(trashed.single.kind, 'hotp');

    await harness.repository.restore(id);
    final restored = await harness.repository.loadAccounts();
    expect((restored.single.config as HotpConfig).counter, 8);
  });

  test('backward counter moves require explicit confirmation', () async {
    final harness = makeHarness();
    await harness.repository.addFromUri(_hotpUri, confirmWeak: true);
    final id = (await harness.repository.loadAccounts()).single.id;

    await expectLater(
      harness.repository.updateHotpCounter(id, 3),
      throwsFormatException,
    );
    await harness.repository.updateHotpCounter(
      id,
      3,
      allowBackward: true,
    );
    final accounts = await harness.repository.loadAccounts();
    expect((accounts.single.config as HotpConfig).counter, 3);
  });

  test(
    'notes over 10,000 characters are rejected and can be shortened',
    () async {
      final harness = makeHarness();
      await harness.repository.addFromUri(_hotpUri, confirmWeak: true);
      final id = (await harness.repository.loadAccounts()).single.id;
      await expectLater(
        harness.repository.updateDetails(
          id: id,
          notes: 'x' * (AuthenticatorRepository.maxNotesLength + 1),
        ),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            'Notes can be at most 10,000 characters.',
          ),
        ),
      );
      expect((await harness.repository.loadAccounts()).single.notes, isEmpty);

      await harness.repository.updateDetails(
        id: id,
        notes: 'x' * AuthenticatorRepository.maxNotesLength,
      );
      expect(
        (await harness.repository.loadAccounts()).single.notes.length,
        AuthenticatorRepository.maxNotesLength,
      );
      await harness.repository.updateDetails(id: id, notes: 'Short');
      expect((await harness.repository.loadAccounts()).single.notes, 'Short');
    },
  );

  test('enrollment preview rejects notes over 10,000 characters', () {
    final harness = makeHarness();
    expect(
      () => harness.repository.preview(
        'otpauth://totp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example',
      ),
      returnsNormally,
    );
    expect(
      () => AuthenticatorRepository.validateNotes('x' * 10000),
      returnsNormally,
    );
    expect(
      () => AuthenticatorRepository.validateNotes('x' * 10001),
      throwsFormatException,
    );
  });

  test('enrollment URIs never emit the manual encoder parameter', () {
    final harness = makeHarness();
    final account = harness.repository
        .previewEnrollment(
          'otpauth://totp/Steam:user?secret=JBSWY3DPEHPK3PXP&issuer=Steam&encoder=totp',
          confirmWeak: true,
        )
        .account;
    final uri = AuthenticatorRepository.enrollmentUriForAccount(account);
    expect(account.config, isA<TotpConfig>());
    expect(Uri.parse(uri).queryParameters.containsKey('encoder'), isFalse);
  });

  test(
    'findExisting reports live and trashed duplicates of a credential',
    () async {
      final harness = makeHarness();
      await harness.repository.addFromUri(_hotpUri, confirmWeak: true);
      final account = (await harness.repository.loadAccounts()).single;

      final live = await harness.repository.findExisting(account);
      expect(live, (id: account.id, inTrash: false));

      await harness.repository.remove(account.id);
      final trashed = await harness.repository.findExisting(account);
      expect(trashed, (id: account.id, inTrash: true));

      final other = account.copyWith(label: 'someone-else');
      expect(await harness.repository.findExisting(other), isNull);

      // Adding it again is still refused until it is restored or deleted.
      await expectLater(
        harness.repository.addFromUri(_hotpUri, confirmWeak: true),
        throwsA(isA<FormatException>()),
      );
      await harness.repository.restore(account.id);
      expect((await harness.repository.loadAccounts()).length, 1);
    },
  );
}
