import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/design/app_banner.dart';
import 'package:authora/ui/core/design/app_field.dart';
import 'package:authora/ui/core/design/app_sheet.dart';
import 'package:authora/ui/core/design/app_submit_button.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for one short text and resolves to it, trimmed, or null if closed.
///
/// With [onSubmit] the sheet stays open while saving and shows the returned
/// error text, so a failure never costs the person what they typed.
Future<String?> showAppPromptSheet({
  required BuildContext context,
  required String title,
  required String label,
  required String requiredMessage,
  String? submitLabel,
  String initialValue = '',
  int? maxLength,
  Future<String?> Function(String value)? onSubmit,
}) => showAdaptivePopup<String>(
  context: context,
  builder: (_) => _PromptSheet(
    title: title,
    label: label,
    requiredMessage: requiredMessage,
    submitLabel: submitLabel,
    initialValue: initialValue,
    maxLength: maxLength,
    onSubmit: onSubmit,
  ),
);

class _PromptSheet extends StatefulWidget {
  const _PromptSheet({
    required this.title,
    required this.label,
    required this.requiredMessage,
    required this.submitLabel,
    required this.initialValue,
    required this.maxLength,
    required this.onSubmit,
  });

  final String title;
  final String label;
  final String requiredMessage;
  final String? submitLabel;
  final String initialValue;
  final int? maxLength;
  final Future<String?> Function(String value)? onSubmit;

  @override
  State<_PromptSheet> createState() => _PromptSheetState();
}

class _PromptSheetState extends State<_PromptSheet> {
  final _form = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.initialValue);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final value = _text.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onSubmit?.call(value);
    if (!mounted) return;
    if (error == null) return Navigator.of(context).pop(value);
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => AppSheet(
    title: widget.title,
    canClose: !_busy,
    action: AppSubmitButton(
      label: widget.submitLabel ?? context.l10n.save,
      busy: _busy,
      onPressed: _submit,
    ),
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s2,
        children: [
          if (_error case final error?)
            AppBanner(tone: AppBannerTone.danger, message: error),
          AppTextField(
            label: widget.label,
            controller: _text,
            autofocus: true,
            enabled: !_busy,
            maxLength: widget.maxLength,
            textCapitalization: TextCapitalization.words,
            validator: (value) => value == null || value.trim().isEmpty
                ? widget.requiredMessage
                : null,
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
    ),
  );
}
