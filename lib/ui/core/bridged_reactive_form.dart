import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';

import 'package:authora/ui/core/legacy_material_bridge.dart';

/// A [ReactiveForm] whose subtree is hosted inside a [LegacyMaterialBridge].
///
/// `reactive_forms` still builds `package:flutter/material.dart` widgets, so it
/// needs the legacy `Material`, theme, and localizations to be available.
class BridgedReactiveForm extends StatelessWidget {
  const BridgedReactiveForm({
    super.key,
    required this.formGroup,
    required this.child,
  });

  final FormGroup formGroup;
  final Widget child;

  @override
  Widget build(BuildContext context) => LegacyMaterialBridge(
    child: ReactiveForm(formGroup: formGroup, child: child),
  );
}

/// A [ReactiveFormBuilder] whose subtree is hosted inside a
/// [LegacyMaterialBridge].
class BridgedReactiveFormBuilder extends StatelessWidget {
  const BridgedReactiveFormBuilder({
    super.key,
    required this.form,
    required this.builder,
  });

  final ReactiveFormBuilderCreator form;
  final ReactiveFormConsumerBuilder builder;

  @override
  Widget build(BuildContext context) => LegacyMaterialBridge(
    child: ReactiveFormBuilder(form: form, builder: builder),
  );
}
