import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tracks a native interaction and always clears it', () async {
    final tracker = NativeInteractionTracker();

    await expectLater(
      tracker.run(() async {
        expect(tracker.isActive, isTrue);
        throw StateError('cancelled');
      }),
      throwsStateError,
    );

    expect(tracker.isActive, isFalse);
  });
}
