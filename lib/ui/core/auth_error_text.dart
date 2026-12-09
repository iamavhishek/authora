import 'package:authora/l10n/app_localizations.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';

/// Maps a stable [AuthError] to user-facing copy.
String authErrorText(AppLocalizations l10n, AuthError error) => switch (error) {
  AuthError.settingsLoadFailed => l10n.couldNotLoadSecurity,
  AuthError.vaultMissing => l10n.vaultMissingError,
  AuthError.incorrectPassword => l10n.vaultPasswordIncorrect,
  AuthError.authenticationNotCompleted => l10n.authNotCompleted,
  AuthError.updateFailed => l10n.msgSecurityUpdateFailed,
};
