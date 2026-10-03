import 'package:auth_app/data/repositories/tag_repository.dart';
import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'authenticator_repository_test.dart' show makeHarness;

void main() {
  test(
    'created unused tags persist, deduplicate and survive account writes',
    () async {
      final harness = makeHarness();
      final repository = TagRepository(harness.repository);
      expect(await repository.createTag(' Work '), 'Work');
      expect(await repository.createTag('work'), 'Work');
      await harness.repository.addFromUri(
        'otpauth://hotp/Example:user?secret=JBSWY3DPEHPK3PXP&counter=7',
        confirmWeak: true,
      );
      final account = (await harness.repository.loadAccounts()).single;
      await repository.assignTags(account.id, ['Personal']);
      final reopened = TagRepository(
        AuthenticatorRepository(store: harness.store),
      );
      expect(await reopened.loadTags(), ['Work', 'Personal']);
      expect(
        (await harness.repository.loadAccounts()).single.secret,
        account.secret,
      );
      await reopened.assignTags(account.id, []);
      expect(await reopened.loadTags(), ['Work', 'Personal']);
      await harness.repository.remove(account.id);
      await harness.repository.permanentlyDelete(account.id);
      expect(await reopened.loadTags(), ['Work', 'Personal']);
      harness.guard.lock();
      await expectLater(reopened.loadTags(), throwsStateError);
      await expectLater(reopened.createTag('Private'), throwsStateError);
    },
  );
  test('rejects empty and oversized tag names without writing', () async {
    final harness = makeHarness();
    final repository = TagRepository(harness.repository);
    await expectLater(repository.createTag('  '), throwsFormatException);
    await expectLater(repository.createTag('x' * 65), throwsFormatException);
    expect(await repository.loadTags(), isEmpty);
  });
}
