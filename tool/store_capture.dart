import 'package:authora/core/router/app_router.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_driver/driver_extension.dart';

import '../integration_test/support/test_app.dart';

Future<void> main() async {
  final harness = TestAppHarness();
  enableFlutterDriverExtension(
    handler: (command) async {
      if (command == 'light' || command == 'dark') {
        await harness.security.setThemeMode(command!);
        final context = appRouter.routerDelegate.navigatorKey.currentContext!;
        if (!context.mounted) return 'not mounted';
        context.read<SecurityQueryBloc>().add(const SecurityQueryEvent.load());
      } else if (command != null && command.startsWith('/')) {
        appRouter.go('/');
        if (command != '/') appRouter.push(command);
      }
      return 'ok';
    },
  );
  WidgetsFlutterBinding.ensureInitialized();
  harness.settingsData.addAll({
    'authly.theme_mode': 'light',
    'authly.onboarding.complete': 'true',
    'authly.tap_to_copy.enabled': 'true',
  });
  await harness.initialize();
  await harness.accounts.saveAccounts([]);
  const names = [
    'Google',
    'GitHub',
    'Microsoft',
    'Dropbox',
    'Proton',
    'Amazon',
  ];
  for (var i = 0; i < names.length; i++) {
    await harness.accounts.addFromUri(
      'otpauth://totp/${names[i]}:alex%40example.com?secret=${TestAppHarness.publicTestSecret}&issuer=${names[i]}&period=${30 + i * 5}',
    );
  }
  final accounts = await harness.accounts.loadAccounts();
  await harness.accounts.saveAccounts([
    for (var i = 0; i < accounts.length; i++)
      accounts[i].copyWith(tags: [i < 3 ? 'Work' : 'Personal']),
  ]);
  await harness.security.setupVaultPassword(() async => 'DemoVault2026!');
  runApp(harness.app);
}
