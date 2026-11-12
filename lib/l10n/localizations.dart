import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as legacy_l10n;
import 'package:material_ui/material_ui.dart' as material_ui;

import 'package:authora/l10n/app_localizations.dart';

export 'app_localizations.dart';

/// Localization delegates for the app.
///
/// Includes both the `material_ui` delegates and the legacy
/// `flutter_localizations` delegates so packages still built on
/// `package:flutter/material.dart` (such as `reactive_forms`) can resolve
/// their localizations from overlay routes.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...material_ui.GlobalMaterialLocalizations.delegates,
      // ignore: deprecated_member_use
      legacy_l10n.GlobalMaterialLocalizations.delegate,
      // ignore: deprecated_member_use
      legacy_l10n.GlobalCupertinoLocalizations.delegate,
    ];
