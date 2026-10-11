import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/ui/core/account_icon_picker.dart';
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _SecurityRepository extends Mock implements SecurityRepository {}

void main() {
  test('custom icon persists and old accounts default to automatic', () {
    const account = AuthenticatorAccount(
      id: 'a',
      issuer: 'Custom',
      label: 'User',
      secret: 'JBSWY3DPEHPK3PXP',
      config: TotpConfig(
        algorithm: HashAlgorithm.sha1,
        digits: 6,
        periodSeconds: 30,
      ),
      iconSlug: 'github',
    );
    expect(AuthenticatorAccount.fromJson(account.toJson()).iconSlug, 'github');
    expect(account.copyWith(notes: 'Updated').iconSlug, 'github');
    final legacy = account.toJson()..remove('iconSlug');
    expect(AuthenticatorAccount.fromJson(legacy).iconSlug, '');
    expect(account.copyWith(iconSlug: '').iconSlug, '');
  });

  testWidgets('search and selection return a custom icon', (tester) async {
    String? selection;
    await tester.pumpWidget(
      MaterialApp.router(
        builder: (context, child) => BlocProvider(
          create: (_) => SecurityQueryBloc(_SecurityRepository()),
          child: child!,
        ),
        theme: AppTheme.dark('emerald'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () async {
                      selection = await showDialog<String>(
                        context: context,
                        builder: (_) => const AccountIconPicker(),
                      );
                    },
                    child: const Text('Choose'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Git Hub');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('icon-choice-github')));
    await tester.pumpAndSettle();
    expect(selection, 'github');
    expect(tester.takeException(), isNull);
  });
}
