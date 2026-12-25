import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy show InputDecoration;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';

/// A label above any input, with optional help below it.
///
/// The label never moves into the box: it stays readable while typing, long
/// Nepali labels can wrap, and the example inside the box is visible before
/// the field is touched.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    required this.child,
    this.helper,
  });

  final String label;
  final Widget child;
  final String? helper;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: Space.s1,
    children: [
      // The input announces this text itself.
      ExcludeSemantics(child: Text(label, style: context.text.labelLarge)),
      Semantics(label: label, child: child),
      if (helper case final helper?)
        Text(
          helper,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
    ],
  );
}

/// Labelled text input for plain [Form]s.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.autofocus = false,
    this.enabled = true,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final bool autofocus;
  final bool enabled;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => AppField(
    label: label,
    child: TextFormField(
      controller: controller,
      autofocus: autofocus,
      enabled: enabled,
      maxLength: maxLength,
      textCapitalization: textCapitalization,
      validator: validator,
      onFieldSubmitted: onSubmitted,
      // The limit is enforced; counting every letter of a short name is noise.
      decoration: const InputDecoration(counterText: ''),
    ),
  );
}

/// Labelled text input for reactive forms.
class AppReactiveField extends StatefulWidget {
  const AppReactiveField({
    super.key,
    this.fieldKey,
    required this.name,
    required this.label,
    this.hint,
    this.helper,
    this.secret = false,
    this.showTooltip,
    this.hideTooltip,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.validationMessages,
    this.showErrors,
    this.onChanged,
    this.onSubmitted,
  });

  final Key? fieldKey;

  /// Name of the control in the enclosing form group.
  final String name;
  final String label;
  final String? hint;
  final String? helper;

  /// Hides the text and adds a button to show it, so a typing mistake can be
  /// found instead of guessed. Also turns off keyboard learning.
  final bool secret;
  final String? showTooltip;
  final String? hideTooltip;
  final bool readOnly;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final int? minLines;
  final int maxLines;
  final int? maxLength;
  final Map<String, ValidationMessageFunction>? validationMessages;
  final ShowErrorsFunction<String>? showErrors;
  final ReactiveFormFieldCallback<String>? onChanged;
  final ReactiveFormFieldCallback<String>? onSubmitted;

  @override
  State<AppReactiveField> createState() => _AppReactiveFieldState();
}

class _AppReactiveFieldState extends State<AppReactiveField> {
  late bool _obscured = widget.secret;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppField(
      label: widget.label,
      helper: widget.helper,
      child: ReactiveTextField<String>(
        key: widget.fieldKey,
        formControlName: widget.name,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        obscureText: _obscured,
        autocorrect: !widget.secret,
        enableSuggestions: !widget.secret,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        inputFormatters: widget.inputFormatters,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        maxLength: widget.maxLength,
        validationMessages: widget.validationMessages,
        showErrors: widget.showErrors,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        decoration: legacy.InputDecoration(
          hintText: widget.hint,
          counterText: '',
          suffixIcon: !widget.secret
              ? null
              : IconButton(
                  tooltip: _obscured
                      ? widget.showTooltip ?? l10n.showPassword
                      : widget.hideTooltip ?? l10n.hidePassword,
                  onPressed: () => setState(() => _obscured = !_obscured),
                  icon: Icon(_obscured ? LucideIcons.eye : LucideIcons.eyeOff),
                ),
        ),
      ),
    );
  }
}

/// Labelled segmented choice bound to a reactive control.
///
/// Used instead of a dropdown when there are up to five short options: all of
/// them are visible and picking one takes a single tap.
class AppReactiveChoice<T> extends StatelessWidget {
  const AppReactiveChoice({
    super.key,
    required this.name,
    required this.label,
    this.helper,
    required this.builder,
  });

  final String name;
  final String label;
  final String? helper;
  final Widget Function(T? value, ValueChanged<T> onChanged) builder;

  @override
  Widget build(BuildContext context) => ReactiveValueListenableBuilder<T>(
    formControlName: name,
    builder: (context, control, _) => AppField(
      label: label,
      helper: helper,
      child: builder(control.value, control.updateValue),
    ),
  );
}
