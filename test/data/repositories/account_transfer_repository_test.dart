import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/repositories/account_transfer_repository.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/data/services/account_transfer_codec.dart';
import 'package:auth_app/data/services/transfer_file_service.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'authenticator_repository_test.dart' show makeHarness;

class _Security extends Mock implements SecurityRepository {}

class _Files extends TransferFileService {
  _Files() : super(NativeInteractionTracker());
  TransferFile? selected;
  String? saved;
  bool savedDemo = false;
  int saves = 0;
  @override
  Future<TransferFile?> pick() async => selected;
  @override
  Future<bool> save(
    String content,
    TransferFormat format, {
    bool demo = false,
  }) async {
    saved = content;
    savedDemo = demo;
    saves++;
    return true;
  }
}

void main() {
  const codec = AccountTransferCodec();
  final demo = codec.demo();

  test(
    'text export authenticates and saves active accounts as URI lines',
    () async {
      final h = makeHarness();
      await h.store.write([
        demo.accounts.single,
        demo.accounts.single.copyWith(id: 'trash', deletedAt: DateTime.now()),
      ]);
      final security = _Security();
      when(security.canAuthenticate).thenAnswer((_) async => true);
      when(security.authenticate).thenAnswer((_) async => true);
      final files = _Files();
      final repository = AccountTransferRepository(
        accounts: h.repository,
        security: security,
        files: files,
        waitForAccess: () async {},
      );
      expect(
        await repository.export(TransferFormat.txt, isActive: () => true),
        true,
      );
      verify(security.authenticate).called(1);
      expect(files.saves, 1);
      expect(files.saved!.trim().split('\n'), hasLength(1));
      expect(files.saved, startsWith('otpauth://totp/'));
    },
  );

  test(
    'real export authenticates, filters Trash and preserves the tag catalog',
    () async {
      final h = makeHarness();
      await h.store.writeWithTags(
        [
          demo.accounts.single,
          demo.accounts.single.copyWith(id: 'trash', deletedAt: DateTime.now()),
        ],
        ['Unused'],
      );
      final security = _Security();
      when(security.canAuthenticate).thenAnswer((_) async => true);
      when(security.authenticate).thenAnswer((_) async => true);
      final files = _Files();
      final repository = AccountTransferRepository(
        accounts: h.repository,
        security: security,
        files: files,
        waitForAccess: () async {},
      );
      expect(
        await repository.export(TransferFormat.json, isActive: () => true),
        isTrue,
      );
      verify(security.authenticate).called(1);
      final restored = codec.decode(files.saved!, TransferFormat.json);
      expect(restored.accounts, [demo.accounts.single]);
      expect(restored.tags, contains('Unused'));
    },
  );

  test(
    'authentication denial and cancellation never export credential bytes',
    () async {
      final h = makeHarness();
      await h.store.write(demo.accounts);
      final security = _Security();
      when(security.canAuthenticate).thenAnswer((_) async => true);
      when(security.authenticate).thenAnswer((_) async => false);
      final files = _Files();
      final repository = AccountTransferRepository(
        accounts: h.repository,
        security: security,
        files: files,
        waitForAccess: () async {},
      );
      await expectLater(
        repository.export(TransferFormat.json, isActive: () => true),
        throwsFormatException,
      );
      when(security.authenticate).thenAnswer((_) async => true);
      expect(
        await repository.export(TransferFormat.json, isActive: () => false),
        isFalse,
      );
      expect(files.saves, 0);
    },
  );

  test(
    'demo export does not read the vault or require authentication',
    () async {
      final h = makeHarness();
      h.guard.lock();
      final security = _Security();
      final files = _Files();
      final repository = AccountTransferRepository(
        accounts: h.repository,
        security: security,
        files: files,
        waitForAccess: () async {},
      );
      expect(
        await repository.export(
          TransferFormat.sql,
          demo: true,
          isActive: () => true,
        ),
        isTrue,
      );
      expect(
        codec.decode(files.saved!, TransferFormat.sql).accounts,
        demo.accounts,
      );
      expect(files.savedDemo, isTrue);
      verifyNever(security.authenticate);
    },
  );

  test(
    'preview authenticates without persisting; confirmation appends atomically',
    () async {
      final h = makeHarness();
      final security = _Security();
      when(security.canAuthenticate).thenAnswer((_) async => true);
      when(security.authenticate).thenAnswer((_) async => true);
      final files = _Files()
        ..selected = TransferFile(
          codec.encode(demo, TransferFormat.sql),
          TransferFormat.sql,
        );
      final repository = AccountTransferRepository(
        accounts: h.repository,
        security: security,
        files: files,
        waitForAccess: () async {},
      );
      final preview = await repository.preview(isActive: () => true);
      expect(await h.store.read(), isEmpty);
      final result = await repository.import(preview!, isActive: () => true);
      expect(result, (added: 1, skipped: 0));
      expect(await h.store.read(), demo.accounts);
      expect(await h.store.readTags(), containsAll(demo.tags));
      verify(security.authenticate).called(2);
    },
  );

  test(
    'duplicates including renamed and trashed HOTP are never rewound',
    () async {
      final h = makeHarness();
      final existing = demo.accounts.single.copyWith(
        issuer: 'Renamed',
        label: 'Different label',
        deletedAt: DateTime.now(),
        config: const HotpConfig(
          algorithm: HashAlgorithm.sha1,
          digits: 6,
          counter: 80,
        ),
      );
      await h.store.write([existing]);
      final imported = existing.copyWith(
        clearDeletedAt: true,
        config: const HotpConfig(
          algorithm: HashAlgorithm.sha1,
          digits: 6,
          counter: 1,
        ),
      );
      final result = await h.repository.importAccounts([imported, imported]);
      expect(result, (added: 0, skipped: 2));
      expect((await h.store.read()).single, existing);
    },
  );

  test(
    'ID collision is resolved and import keeps unrelated accounts',
    () async {
      final h = makeHarness();
      await h.store.write(demo.accounts);
      final second = demo.accounts.single.copyWith(secret: 'JBSWY3DPEHPK3PXP');
      final result = await h.repository.importAccounts([second]);
      expect(result, (added: 1, skipped: 0));
      final records = await h.store.read();
      expect(records.first, demo.accounts.single);
      expect(records.last.id, 'demo-account-import-1');
      expect(records.last.secret, second.secret);
    },
  );

  test('invalid batch does not partially import', () async {
    final h = makeHarness();
    await expectLater(
      h.repository.importAccounts([
        demo.accounts.single,
        demo.accounts.single.copyWith(id: 'bad', secret: '!'),
      ]),
      throwsFormatException,
    );
    expect(await h.store.read(), isEmpty);
  });

  test(
    'invalid independent tags cannot corrupt the vault during import',
    () async {
      final h = makeHarness();
      await expectLater(
        h.repository.importAccounts(demo.accounts, tags: ['x' * 65]),
        throwsFormatException,
      );
      expect(await h.store.read(), isEmpty);
      expect(await h.store.readTags(), isEmpty);
    },
  );

  test('import queue preserves concurrent account additions', () async {
    final h = makeHarness();
    await Future.wait([
      h.repository.importAccounts(demo.accounts),
      h.repository.addManualTotp(
        issuer: 'Other',
        label: 'other@example.com',
        secret: 'JBSWY3DPEHPK3PXP',
        confirmWeak: true,
      ),
    ]);
    expect((await h.store.read()).length, 2);
  });
}
