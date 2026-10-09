import 'package:flutter/material.dart';
import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/data/services/transfer_password_cipher.dart';

class TransferPasswordDialog extends StatefulWidget {
  const TransferPasswordDialog({
    super.key,
    required this.creating,
    this.vault = false,
  });
  final bool creating;
  final bool vault;
  @override
  State<TransferPasswordDialog> createState() => _TransferPasswordDialogState();
}

class _TransferPasswordDialogState extends State<TransferPasswordDialog> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _form = GlobalKey<FormState>();
  @override
  void dispose() {
    _password.clear();
    _confirmation.clear();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.vault
          ? (widget.creating
                ? context.l10n.vaultPasswordTitle
                : context.l10n.unlock)
          : (widget.creating
                ? context.l10n.protectExportTitle
                : context.l10n.decryptTransferTitle),
    ),
    content: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.creating
                  ? '${context.l10n.vaultPasswordRules}\n${widget.vault ? context.l10n.vaultPasswordSetupHint : context.l10n.exportPasswordHint}'
                  : (widget.vault
                        ? context.l10n.vaultPasswordUnlockHint
                        : context.l10n.importPasswordHint),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: context.l10n.passwordLabel,
              ),
              validator: (value) => widget.creating
                  ? (TransferPasswordCipher.validate(value ?? '') == null
                        ? null
                        : context.l10n.vaultPasswordRules)
                  : ((value ?? '').isEmpty
                        ? context.l10n.passwordRequired
                        : null),
            ),
            if (widget.creating)
              TextFormField(
                controller: _confirmation,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: context.l10n.confirmPasswordLabel,
                ),
                validator: (value) => value == _password.text
                    ? null
                    : context.l10n.passwordMismatch,
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.transferCancel),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, _password.text);
          }
        },
        child: Text(
          widget.vault
              ? (widget.creating
                    ? context.l10n.createPasswordAction
                    : context.l10n.unlock)
              : (widget.creating
                    ? context.l10n.encryptExportAction
                    : context.l10n.decryptAction),
        ),
      ),
    ],
  );
}
