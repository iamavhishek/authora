import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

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
}
