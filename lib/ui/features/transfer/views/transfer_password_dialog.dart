import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/services/transfer_password_cipher.dart';
import 'package:authora/ui/core/bridged_reactive_form.dart';
import 'package:authora/ui/core/design/app_banner.dart';
import 'package:authora/ui/core/design/app_field.dart';
import 'package:authora/ui/core/design/app_page.dart';
import 'package:authora/ui/core/design/app_sheet.dart';
import 'package:authora/ui/core/design/app_submit_button.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';

/// Password form: a sheet when asking for a password, a full page when
/// creating the vault password during setup.
class TransferPasswordDialog extends StatefulWidget {
  const TransferPasswordDialog({
    super.key,
    required this.creating,
    this.vault = false,
    this.fullScreen = false,
    this.verifyPassword,
  });
  final bool creating;
  final bool vault;
  final bool fullScreen;
  final Future<void> Function(String)? verifyPassword;
  @override
  State<TransferPasswordDialog> createState() => _TransferPasswordDialogState();
}

class _TransferPasswordDialogState extends State<TransferPasswordDialog> {
  late final FormGroup _form;
  bool _submitting = false;
  bool _attempted = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _form = FormGroup(
      {
        'password': FormControl<String>(
          value: '',
          validators: [
            Validators.required,
            if (widget.creating)
              Validators.delegate(
                (control) =>
                    TransferPasswordCipher.validate(
                          control.value as String? ?? '',
                        ) ==
                        null
                    ? null
                    : {'passwordRules': true},
              ),
          ],
        ),
        if (widget.creating)
          'confirmation': FormControl<String>(
            value: '',
            validators: [Validators.required],
          ),
      },
      validators: [
        if (widget.creating) Validators.mustMatch('password', 'confirmation'),
      ],
    );
  }

  @override
  void dispose() {
    _form.reset(
      value: {'password': '', if (widget.creating) 'confirmation': ''},
      emitEvent: false,
    );
    _form.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _attempted = true);
    _form.markAllAsTouched();
    if (!_form.valid) return;
    final password = _form.control('password').value as String;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.verifyPassword?.call(password);
      if (mounted) Navigator.pop(context, password);
    } on FormatException {
      if (mounted) setState(() => _error = context.l10n.vaultPasswordIncorrect);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.transferFailed);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = widget.vault
        ? (widget.creating
              ? l10n.vaultPasswordTitle
              : widget.verifyPassword != null
              ? l10n.confirmVaultPasswordTitle
              : l10n.unlock)
        : (widget.creating
              ? l10n.protectExportTitle
              : l10n.decryptTransferTitle);
    final description = Text(
      widget.creating
          ? (widget.vault
                ? l10n.vaultPasswordSetupHint
                : l10n.exportPasswordHint)
          : (widget.vault
                ? l10n.vaultPasswordUnlockHint
                : l10n.importPasswordHint),
      style: context.text.bodyLarge?.copyWith(
        color: context.colors.textSecondary,
      ),
    );
    final submit = AppSubmitButton(
      buttonKey: const ValueKey('vault-password-submit'),
      busy: _submitting,
      onPressed: _submit,
      label: widget.vault
          ? (widget.creating
                ? l10n.createPasswordAction
                : widget.verifyPassword != null
                ? l10n.confirmAction
                : l10n.unlock)
          : (widget.creating ? l10n.encryptExportAction : l10n.decryptAction),
    );
    return BridgedReactiveFormBuilder(
      form: () => _form,
      builder: (context, form, _) {
        final body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.s2,
          children: [description, ..._fields(context)],
        );
        if (!widget.fullScreen) {
          return AppSheet(
            title: title,
            canClose: !_submitting,
            closeKey: const ValueKey('vault-password-cancel'),
            action: submit,
            child: body,
          );
        }
        // Creating the password is a step of its own, not a side question.
        return Scaffold(
          body: SafeArea(
            child: AppPageWidth(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Space.s3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.s1,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title, style: context.text.headlineLarge),
                    ),
                    body,
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(
              Space.s3,
              Space.s1,
              Space.s3,
              Space.s3,
            ),
            child: AppPageWidth(
              heightFactor: 1,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.s1,
                children: [
                  submit,
                  TextButton(
                    key: const ValueKey('vault-password-cancel'),
                    onPressed: _submitting
                        ? null
                        : () => Navigator.pop(context),
                    child: Text(l10n.transferCancel),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _fields(BuildContext context) {
    final l10n = context.l10n;
    return [
      if (_error case final error?)
        Semantics(
          liveRegion: true,
          child: AppBanner(tone: AppBannerTone.danger, message: error),
        ),
      AppReactiveField(
        fieldKey: const ValueKey('vault-password-input'),
        name: 'password',
        label: l10n.passwordLabel,
        secret: true,
        autofocus: !widget.creating,
        readOnly: _submitting,
        showErrors: (c) => _attempted && c.invalid,
        textInputAction: widget.creating
            ? TextInputAction.next
            : TextInputAction.done,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: widget.creating ? null : (_) => _submit(),
        validationMessages: {
          ValidationMessage.required: (_) => l10n.passwordRequired,
          'passwordRules': (_) => l10n.passwordRequirementsNotMet,
        },
      ),
      if (widget.creating) ...[
        AppReactiveField(
          fieldKey: const ValueKey('vault-password-confirmation'),
          name: 'confirmation',
          label: l10n.confirmPasswordLabel,
          secret: true,
          readOnly: _submitting,
          showErrors: (c) => _attempted && c.invalid,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          validationMessages: {
            ValidationMessage.required: (_) => l10n.passwordRequired,
            ValidationMessage.mustMatch: (_) => l10n.passwordMismatch,
          },
        ),
        ReactiveFormConsumer(
          builder: (context, form, _) {
            final value = form.control('password').value as String? ?? '';
            final checks = TransferPasswordCipher.requirements(value);
            return Column(
              children: [
                for (final (id, label, met) in [
                  ('length', l10n.passwordChecklistLength, checks.length),
                  (
                    'uppercase',
                    l10n.passwordChecklistUppercase,
                    checks.uppercase,
                  ),
                  (
                    'lowercase',
                    l10n.passwordChecklistLowercase,
                    checks.lowercase,
                  ),
                  ('number', l10n.passwordChecklistNumber, checks.number),
                  ('special', l10n.passwordChecklistSpecial, checks.special),
                  (
                    'match',
                    l10n.passwordChecklistMatch,
                    value.isNotEmpty &&
                        value == form.control('confirmation').value,
                  ),
                ])
                  _Requirement(id: id, label: label, met: met),
              ],
            );
          },
        ),
      ],
    ];
  }
}

class _Requirement extends StatelessWidget {
  const _Requirement({
    required this.label,
    required this.met,
    required this.id,
  });
  final String label;
  final bool met;
  final String id;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      key: ValueKey('password-requirement-$id'),
      label: label,
      checked: met,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              met ? LucideIcons.circleCheck : LucideIcons.circle,
              size: 20,
              color: met ? colors.primary : colors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: met ? colors.onSurface : colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
