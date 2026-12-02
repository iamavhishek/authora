import 'package:authora/data/services/crypto_compute.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final originalInvoker = CryptoCompute.nativeInvoker;

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    CryptoCompute.nativeInvoker = originalInvoker;
  });

  test(
    'native key derivation returns a writable buffer that can be wiped',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      Map<String, Object?>? received;
      CryptoCompute.nativeInvoker = (arguments) async {
        received = arguments;
        // The real Android channel hands back a read-only view.
        return Uint8List.fromList(List.filled(32, 7)).asUnmodifiableView();
      };

      final key = await CryptoCompute.derive('Test@123', [1, 2, 3, 4], 1000);

      expect(key, hasLength(32));
      expect(received?['iterations'], 1000);
      expect(received?['password'], 'Test@123');
      // Callers zero their keys; this throws on a read-only view and, in the
      // app, turned a correct vault password into "incorrect password".
      key.fillRange(0, key.length, 0);
      expect(key.every((byte) => byte == 0), isTrue);
    },
  );

  test('falls back to pure Dart when the native call fails', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    CryptoCompute.nativeInvoker = (arguments) async =>
        throw StateError('native failed');

    final key = await CryptoCompute.derive(
      'Test@123',
      List.filled(16, 9),
      1000,
    );

    expect(key, hasLength(32));
    key.fillRange(0, key.length, 0);
  });

  test('non-ASCII passwords never use the native path', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    var nativeCalls = 0;
    CryptoCompute.nativeInvoker = (arguments) async {
      nativeCalls++;
      return Uint8List(32);
    };

    final key = await CryptoCompute.derive(
      'Pässword@1',
      List.filled(16, 1),
      1000,
    );

    expect(key, hasLength(32));
    expect(nativeCalls, 0);
  });
}
