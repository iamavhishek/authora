import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/domain/models/generated_code.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/ui/features/home/views/account_code_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements SecurityRepository {}

Future<_Repository> _pump(
  WidgetTester tester, {
  bool tapToCopy = true,
  double width = 390,
  double textScale = 1,
}) async {
  final repository = _Repository();
  when(() => repository.copySensitiveCode(any())).thenAnswer((_) async {});
  await tester.pumpWidget(
    RepositoryProvider<SecurityRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (_) => SecurityQueryBloc(repository),
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: AccountCodeCard(
                  item: const GeneratedCode(
                    accountId: 'a',
                    issuer: 'GitHub',
                    label: 'user@example.com',
                    kind: 'totp',
                    code: '123456',
                    nextCode: '654321',
                    secondsRemaining: 20,
                    progress: .6,
                  ),
                  hideCode: false,
                  showNextCode: true,
                  tapToCopyEnabled: tapToCopy,
                  showAccountName: true,
                  onMore: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return repository;
}

void main() {
  testWidgets('the next code sits below and copies only itself', (
    tester,
  ) async {
    final repository = await _pump(tester);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('next-token'))).dy,
      greaterThan(tester.getBottomLeft(find.text('123 456')).dy),
    );

    await tester.tap(find.text('654 321'));
    await tester.pump();
    await tester.pump();
    verify(() => repository.copySensitiveCode('654321')).called(1);
    verifyNever(() => repository.copySensitiveCode('123456'));
    // The tick is on the next code's line.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('next-token')),
        matching: find.byIcon(LucideIcons.check),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(LucideIcons.check), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.byIcon(LucideIcons.check), findsNothing);

    await tester.tap(find.text('123 456'));
    await tester.pump();
    await tester.pump();
    verify(() => repository.copySensitiveCode('123456')).called(1);
    expect(find.bySemanticsLabel(RegExp('GitHub code copied')), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('with tap to copy off, the card copies nothing', (
    tester,
  ) async {
    final repository = await _pump(tester, tapToCopy: false);
    expect(find.byIcon(LucideIcons.copy), findsNothing);
    await tester.tap(find.text('123 456'));
    await tester.tap(find.text('654 321'));
    await tester.pump();
    verifyNever(() => repository.copySensitiveCode(any()));
  });

  testWidgets('both codes fit a narrow card with large text', (tester) async {
    await _pump(tester, width: 280, textScale: 2);
    await tester.tap(find.text('123 456'));
    await tester.pump();
    await tester.pump();
    expect(find.byIcon(LucideIcons.check), findsOneWidget);
    expect(find.text('654 321'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 4));
  });
}
