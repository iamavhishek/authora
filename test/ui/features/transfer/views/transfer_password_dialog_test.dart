import 'package:authora/l10n/localizations.dart';
import 'package:authora/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reactive_forms/reactive_forms.dart';

bool checked(WidgetTester tester, String id) => tester
    .widget<Semantics>(
      find.byKey(ValueKey('password-requirement-$id')),
    )
    .properties
    .checked!;

void main() {
  testWidgets(
    'checklist updates immediately while typing and rejects invalid passwords',
    (tester) async {
      String? result;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showAdaptivePopup<String>(
                    context: context,
                    builder: (_) => const TransferPasswordDialog(
                      creating: true,
                      vault: true,
                    ),
                  );
                },
                child: const Text('Setup'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Setup'));
      await tester.pumpAndSettle();
      expect(find.byType(ReactiveFormBuilder), findsOneWidget);
      for (final id in [
        'length',
        'uppercase',
        'lowercase',
        'number',
        'special',
        'match',
      ]) {
        expect(checked(tester, id), isFalse);
      }
      final password = find.byKey(const ValueKey('vault-password-input'));
      final confirmation = find.byKey(
        const ValueKey('vault-password-confirmation'),
      );
      await tester.enterText(password, 'a');
      await tester.pump();
      expect(checked(tester, 'lowercase'), isTrue);
      expect(checked(tester, 'uppercase'), isFalse);
      await tester.enterText(password, 'Aa1!');
      await tester.pump();
      for (final id in ['uppercase', 'lowercase', 'number', 'special']) {
        expect(checked(tester, id), isTrue);
      }
      expect(checked(tester, 'length'), isFalse);
      await tester.enterText(password, 'Aa1!aaaa');
      await tester.pump();
      expect(checked(tester, 'length'), isTrue);
      await tester.enterText(confirmation, 'Aa1!aaaa');
      await tester.pump();
      expect(checked(tester, 'match'), isTrue);
      await tester.enterText(password, 'Aa1!${'a' * 61}');
      await tester.pump();
      expect(checked(tester, 'length'), isFalse);
      expect(checked(tester, 'match'), isFalse);
      final submit = find.descendant(
        of: find.byType(TransferPasswordDialog),
        matching: find.byType(FilledButton),
      );
      await tester.tap(submit);
      await tester.pump();
      expect(result, isNull);
      expect(find.byType(TransferPasswordDialog), findsOneWidget);
      await tester.enterText(password, 'Aa1!aaaa');
      await tester.pump();
      expect(checked(tester, 'match'), isTrue);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(result, 'Aa1!aaaa');
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'verification failure stays open and successful verification submits',
    (tester) async {
      String? result;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                child: const Text('Enable'),
                onPressed: () async {
                  result = await showAdaptivePopup<String>(
                    context: context,
                    builder: (_) => TransferPasswordDialog(
                      creating: false,
                      vault: true,
                      verifyPassword: (password) async {
                        if (password != 'Vault123!') {
                          throw const FormatException(
                            'Password does not match.',
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Enable'));
      await tester.pumpAndSettle();
      // The only field is ready to type in.
      expect(
        tester
            .state<EditableTextState>(find.byType(EditableText))
            .widget
            .focusNode
            .hasFocus,
        isTrue,
      );
      // Confirming an existing password is not an unlock.
      expect(find.text('Confirm vault password'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
      expect(find.text('Unlock'), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('vault-password-input')),
        'Wrong123!',
      );
      await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      await tester.pumpAndSettle();
      expect(
        find.text('Password does not match. Try your vault password again.'),
        findsOneWidget,
      );
      expect(result, isNull);
      expect(find.byType(TransferPasswordDialog), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('vault-password-input')),
        'Vault123!',
      );
      await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      await tester.pumpAndSettle();
      expect(result, 'Vault123!');
      expect(find.byType(TransferPasswordDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('plain unlock keeps the unlock title and button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              child: const Text('Unlock vault'),
              onPressed: () => showAdaptivePopup<String>(
                context: context,
                builder: (_) =>
                    const TransferPasswordDialog(creating: false, vault: true),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Unlock vault'));
    await tester.pumpAndSettle();
    expect(find.text('Unlock'), findsNWidgets(2));
    expect(find.text('Confirm vault password'), findsNothing);
    expect(find.text('Confirm'), findsNothing);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('vault-password-submit')),
          )
          .onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });
}
