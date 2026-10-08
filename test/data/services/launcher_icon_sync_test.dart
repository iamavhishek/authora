import 'package:auth_app/core/branding/launcher_icon_palette.dart';
import 'package:auth_app/data/services/security_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('authly/security');
  late SecurityService service;
  late Map<String, String> saved;
  late List<String> icons;
  late bool failIcon;
  late List<MethodCall> calls;
  late int deviceColor;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    saved = {};
    icons = [];
    failIcon = false;
    calls = [];
    deviceColor = 0xFF1479E8;
    final storage = _Storage();
    when(() => storage.read(key: any(named: 'key'))).thenAnswer(
      (call) async => saved[call.namedArguments[#key]],
    );
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((call) async {
      saved[call.namedArguments[#key] as String] =
          call.namedArguments[#value] as String;
    });
    service = SecurityService(storage: storage);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getDeviceAccent') return deviceColor;
          if (failIcon) throw PlatformException(code: 'icon_failed');
          calls.add(call);
          icons.add((call.arguments as Map)['name'] as String);
          return null;
        });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('default stays emerald until sync is explicitly enabled', () async {
    expect(await service.isLauncherIconSyncEnabled(), isFalse);
    await service.setAccentColor('sunset');
    expect(icons, isEmpty);
    await service.setLauncherIconSyncEnabled(true);
    expect(icons, ['sunset']);
    expect(await service.isLauncherIconSyncEnabled(), isTrue);
    await service.setAccentColor('ocean');
    await service.setLauncherIconSyncEnabled(false);
    await service.setAccentColor('rose');
    expect(icons, ['sunset', 'ocean', 'default']);
    expect(await service.isLauncherIconSyncEnabled(), isFalse);
  });

  test('native failure does not save enabled or a different accent', () async {
    failIcon = true;
    await expectLater(
      service.setLauncherIconSyncEnabled(true),
      throwsA(isA<PlatformException>()),
    );
    expect(await service.isLauncherIconSyncEnabled(), isFalse);
    saved['authly.launcher_icon.sync'] = 'true';
    await expectLater(
      service.setAccentColor('rose'),
      throwsA(isA<PlatformException>()),
    );
    expect(await service.accentColor(), 'emerald');
  });

  test('device color resolves to a packaged variant', () async {
    saved['authly.accent_color'] = 'system';
    await service.setLauncherIconSyncEnabled(true);
    expect(icons, ['ocean']);
    expect(LauncherIconPalette.resolve('system', null), 'emerald');
    expect(LauncherIconPalette.resolve('unknown', null), 'emerald');
    expect(LauncherIconPalette.resolve('system', 0xFF147AE8), 'ocean');
  });

  test(
    'rapid changes apply in order and recover after a failed update',
    () async {
      failIcon = true;
      await expectLater(
        service.setLauncherIconSyncEnabled(true),
        throwsA(isA<PlatformException>()),
      );
      failIcon = false;
      await Future.wait([
        service.setLauncherIconSyncEnabled(true),
        service.setAccentColor('violet'),
        service.setLauncherIconSyncEnabled(false),
      ]);
      expect(icons, ['emerald', 'violet', 'default']);
      expect(await service.accentColor(), 'violet');
      expect(await service.isLauncherIconSyncEnabled(), isFalse);
    },
  );

  test('unsupported platforms keep their launcher icon unchanged', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await expectLater(
      service.setLauncherIconSyncEnabled(true),
      throwsUnsupportedError,
    );
    await service.setAccentColor('sunset');
    expect(icons, isEmpty);
  });

  test(
    'macOS restores saved sync on launch and resets the default icon',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      saved['authly.launcher_icon.sync'] = 'true';
      saved['authly.accent_color'] = 'sunset';
      await service.restoreLauncherIcon();
      expect(icons, ['sunset']);
      final arguments = calls.single.arguments as Map;
      expect(arguments['color'], LauncherIconPalette.colors['sunset']);
      expect(arguments['image'], isNotEmpty);
      await service.setLauncherIconSyncEnabled(false);
      expect(icons, ['sunset', 'default']);
      expect(await service.isLauncherIconSyncEnabled(), isFalse);
    },
  );

  test(
    'macOS passes the device accent and restoration failure is nonfatal',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      deviceColor = 0xFF123456;
      saved['authly.accent_color'] = 'system';
      await service.setLauncherIconSyncEnabled(true);
      expect((calls.single.arguments as Map)['color'], 0xFF123456);
      failIcon = true;
      await service.restoreLauncherIcon();
      expect(await service.isLauncherIconSyncEnabled(), isTrue);
    },
  );
}
