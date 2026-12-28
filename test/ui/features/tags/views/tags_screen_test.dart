import 'package:authora/data/repositories/tag_repository.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/ui/features/tags/views/tags_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _Tags extends Mock implements TagRepository {}

class _Accounts extends Mock implements AuthenticatorQueryBloc {}

void main() {
  testWidgets(
    'create, rename, cancel removal and confirm removal refresh the list',
    (tester) async {
      final repository = _Tags();
      var tags = <String>[];
      when(repository.loadTags).thenAnswer((_) async => tags);
      when(() => repository.createTag('Work')).thenAnswer((_) async {
        tags = ['Work'];
        return 'Work';
      });
      when(() => repository.renameTag('Work', 'Personal'))
          .thenAnswer((_) async {
            tags = ['Personal'];
          });
      when(() => repository.deleteTag('Personal')).thenAnswer((_) async {
        tags = [];
      });
      await tester.pumpWidget(
        RepositoryProvider<TagRepository>.value(
          value: repository,
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => TagQueryBloc(repository)),
              BlocProvider<AuthenticatorQueryBloc>.value(value: _Accounts()),
            ],
            child: MaterialApp.router(
              routerConfig: GoRouter(
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (context, state) => const TagsScreen(),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No tags yet'), findsOneWidget);
      await tester.tap(find.text('New tag'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Work');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Work'), findsOneWidget);
      await tester.tap(find.byTooltip('Rename tag'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Personal');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Personal'), findsOneWidget);
      expect(find.text('Work'), findsNothing);
      await tester.tap(find.byTooltip('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => repository.deleteTag('Personal'));
      await tester.tap(find.byTooltip('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(find.text('No tags yet'), findsOneWidget);
      verify(() => repository.deleteTag('Personal')).called(1);
    },
  );
}
