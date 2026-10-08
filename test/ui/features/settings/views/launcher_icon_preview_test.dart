import 'dart:async';

import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:auth_app/ui/core/tokn_logo.dart';
import 'package:auth_app/ui/features/settings/views/settings_screen.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Query extends MockBloc<SecurityQueryEvent, SecurityQueryState>
    implements SecurityQueryBloc {}

class _Mutation extends MockBloc<SecurityMutationEvent, SecurityMutationState>
    implements SecurityMutationBloc {}

void main() {
  testWidgets(
    'launcher preview follows sync and dispatches toggle changes',
    (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final query = _Query();
      final mutation = _Mutation();
      final updates = StreamController<SecurityQueryState>();
      addTearDown(updates.close);
      const initial = SecurityQueryState(
        status: SecurityQueryStatus.loaded,
        accentColor: 'sunset',
      );
      whenListen(query, updates.stream, initialState: initial);
      whenListen(
        mutation,
        const Stream<SecurityMutationState>.empty(),
        initialState: const SecurityMutationState(),
      );
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SecurityQueryBloc>.value(value: query),
            BlocProvider<SecurityMutationBloc>.value(value: mutation),
          ],
          child: MaterialApp(
            theme: AppTheme.light('sunset'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Color? preview() => tester.widget<ToknLogo>(find.byType(ToknLogo)).color;
      expect(preview(), AppTheme.accent('emerald'));
      final toggle = find.byKey(const ValueKey('launcher-icon-sync'));
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: toggle, matching: find.byType(Switch)),
      );
      verify(
        () =>
            mutation.add(const SecurityMutationEvent.setLauncherIconSync(true)),
      ).called(1);
      updates.add(initial.copyWith(launcherIconSyncEnabled: true));
      await tester.pumpAndSettle();
      expect(preview(), AppTheme.accent('sunset'));
      updates.add(
        initial.copyWith(
          launcherIconSyncEnabled: true,
          accentColor: 'system',
          deviceAccent: 0xFF147AE8,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        preview(),
        Theme.of(tester.element(find.byType(ToknLogo))).platform ==
                TargetPlatform.macOS
            ? const Color(0xFF147AE8)
            : AppTheme.accent('ocean'),
      );
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );
}
