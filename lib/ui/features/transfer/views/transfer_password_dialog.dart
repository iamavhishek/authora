import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/services/transfer_password_cipher.dart';
import 'package:authora/ui/core/bridged_reactive_form.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/design/design_tokens.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy show InputDecoration;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';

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
  bool _obscure = true;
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

  Widget _layout({
    required String title,
    required String description,
    required Widget content,
    required List<Widget> actions,
  }) {
    if (!widget.fullScreen) {
      return AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(description), const SizedBox(height: 16), content],
          ),
        ),
        actions: actions,
      );
    }
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppIconBadge(icon: LucideIcons.lockKeyhole),
                  const SizedBox(height: AppSpace.xl),
                  Text(title, style: theme.textTheme.headlineLarge),
                  const SizedBox(height: AppSpace.md),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  content,
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 12,
            children: actions,
          ),
        ),
      ),
    );
  }

  Widget _visibilityToggle(BuildContext context) => IconButton(
    tooltip: _obscure ? context.l10n.showPassword : context.l10n.hidePassword,
    onPressed: () => setState(() => _obscure = !_obscure),
    icon: Icon(_obscure ? LucideIcons.eye : LucideIcons.eyeOff),
  );

  @override
  Widget build(BuildContext context) => BridgedReactiveFormBuilder(
    form: () => _form,
    builder: (context, form, _) => _layout(
      title: widget.vault
          ? (widget.creating
                ? context.l10n.vaultPasswordTitle
                : widget.verifyPassword != null
                ? context.l10n.confirmVaultPasswordTitle
                : context.l10n.unlock)
          : (widget.creating
                ? context.l10n.protectExportTitle
                : context.l10n.decryptTransferTitle),
      description: widget.creating
          ? (widget.vault
                ? context.l10n.vaultPasswordSetupHint
                : context.l10n.exportPasswordHint)
          : (widget.vault
                ? context.l10n.vaultPasswordUnlockHint
                : context.l10n.importPasswordHint),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_submitting) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 16),
          ],
          if (_error != null) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
            const SizedBox(height: 16),
          ],
          ReactiveTextField<String>(
            key: const ValueKey('vault-password-input'),
            formControlName: 'password',
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            readOnly: _submitting,
            obscureText: _obscure,
            showErrors: (c) => _attempted && c.invalid,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: widget.creating
                ? TextInputAction.next
                : TextInputAction.done,
            onSubmitted: widget.creating ? null : (_) => _submit(),
            decoration: legacy.InputDecoration(
              labelText: context.l10n.passwordLabel,
              suffixIcon: _visibilityToggle(context),
            ),
            validationMessages: {
              ValidationMessage.required: (_) => context.l10n.passwordRequired,
              'passwordRules': (_) => context.l10n.passwordRequirementsNotMet,
            },
          ),
          if (widget.creating) ...[
            const SizedBox(height: 16),
            ReactiveTextField<String>(
              key: const ValueKey('vault-password-confirmation'),
              formControlName: 'confirmation',
              readOnly: _submitting,
              obscureText: _obscure,
              showErrors: (c) => _attempted && c.invalid,
              enableSuggestions: false,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: legacy.InputDecoration(
                labelText: context.l10n.confirmPasswordLabel,
                suffixIcon: _visibilityToggle(context),
              ),
              validationMessages: {
                ValidationMessage.required: (_) =>
                    context.l10n.passwordRequired,
                ValidationMessage.mustMatch: (_) =>
                    context.l10n.passwordMismatch,
              },
            ),
            const SizedBox(height: 20),
            ReactiveValueListenableBuilder<String>(
              formControlName: 'password',
              builder: (context, password, _) =>
                  ReactiveValueListenableBuilder<String>(
                    formControlName: 'confirmation',
                    builder: (context, confirmation, _) {
                      final value = password.value ?? '';
                      final checks = TransferPasswordCipher.requirements(
                        value,
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Requirement(
                            label: context.l10n.passwordChecklistLength,
                            met: checks.length,
                            id: 'length',
                          ),
                          _Requirement(
                            label: context.l10n.passwordChecklistUppercase,
                            met: checks.uppercase,
                            id: 'uppercase',
                          ),
                          _Requirement(
                            label: context.l10n.passwordChecklistLowercase,
                            met: checks.lowercase,
                            id: 'lowercase',
                          ),
                          _Requirement(
                            label: context.l10n.passwordChecklistNumber,
                            met: checks.number,
                            id: 'number',
                          ),
                          _Requirement(
                            label: context.l10n.passwordChecklistSpecial,
                            met: checks.special,
                            id: 'special',
                          ),
                          _Requirement(
                            label: context.l10n.passwordChecklistMatch,
                            met:
                                value.isNotEmpty && value == confirmation.value,
                            id: 'match',
                          ),
                        ],
                      );
                    },
                  ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('vault-password-cancel'),
          onPressed: _submitting ? null : () => Navigator.pop(context),
          child: Text(context.l10n.transferCancel),
        ),
        FilledButton(
          key: const ValueKey('vault-password-submit'),
          onPressed: _submitting ? null : _submit,
          child: Text(
            widget.vault
                ? (widget.creating
                      ? context.l10n.createPasswordAction
                      : widget.verifyPassword != null
                      ? context.l10n.confirmAction
                      : context.l10n.unlock)
                : (widget.creating
                      ? context.l10n.encryptExportAction
                      : context.l10n.decryptAction),
          ),
        ),
      ],
    ),
  );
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
