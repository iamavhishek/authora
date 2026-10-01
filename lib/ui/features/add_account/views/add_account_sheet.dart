import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:reactive_forms/reactive_forms.dart';

import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';

class AddAccountSheet extends StatefulWidget {
  const AddAccountSheet({super.key});
  @override
  State<AddAccountSheet> createState() => _AddAccountSheetState();
}

class _AddAccountSheetState extends State<AddAccountSheet> {
  late final FormGroup form;
  bool _manual = false;
  bool _captured = false;
  @override
  void initState() {
    super.initState();
    form = FormGroup({
      'issuer': FormControl<String>(validators: [Validators.required]),
      'label': FormControl<String>(validators: [Validators.required]),
      'secret': FormControl<String>(validators: [Validators.required]),
    });
  }

  @override
  void dispose() {
    form.dispose();
    super.dispose();
  }

  void _scan(BarcodeCapture capture) {
    if (_captured) return;
    final value = capture.barcodes.firstOrNull?.rawValue;
    if (value == null) return;
    _captured = true;
    context.read<AuthenticatorMutationBloc>().add(
      AuthenticatorMutationEvent.addFromUri(value),
    );
  }

  void _saveManual() {
    form.markAllAsTouched();
    if (!form.valid) return;
    context.read<AuthenticatorMutationBloc>().add(
      AuthenticatorMutationEvent.addManual(
        issuer: form.control('issuer').value as String,
        label: form.control('label').value as String,
        secret: (form.control('secret').value as String).replaceAll(' ', ''),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<AuthenticatorMutationBloc, AuthenticatorMutationState>(
    listener: (context, state) {
      if (state.status == AuthenticatorMutationStatus.success) {
        Navigator.pop(context);
      } else if (state.status == AuthenticatorMutationStatus.failure) {
        setState(() => _captured = false);
      }
    },
    child: ReactiveForm(
      formGroup: form,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _manual ? 'Enter setup key' : 'Scan QR code',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_manual) ...[
              ReactiveTextField<String>(
                formControlName: 'issuer',
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Service (e.g. GitHub)'),
              ),
              const SizedBox(height: 12),
              ReactiveTextField<String>(
                formControlName: 'label',
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Account name'),
              ),
              const SizedBox(height: 12),
              ReactiveTextField<String>(
                formControlName: 'secret',
                autocorrect: false,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Setup key'),
              ),
            ] else
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 320,
                  child: MobileScanner(onDetect: _scan),
                ),
              ),
            BlocBuilder<AuthenticatorMutationBloc, AuthenticatorMutationState>(
              builder: (context, state) => Column(
                children: [
                  if (state.status == AuthenticatorMutationStatus.failure) ...[
                    const SizedBox(height: 12),
                    Text(
                      state.message ?? 'Could not add account.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (_manual)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed:
                            state.status ==
                                AuthenticatorMutationStatus.inProgress
                            ? null
                            : _saveManual,
                        child: Text(
                          state.status == AuthenticatorMutationStatus.inProgress
                              ? 'Saving…'
                              : 'Save account',
                        ),
                      ),
                    ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                context.read<AuthenticatorMutationBloc>().add(
                  const AuthenticatorMutationEvent.reset(),
                );
                setState(() {
                  _manual = !_manual;
                  _captured = false;
                });
              },
              child: Text(
                _manual
                    ? 'Scan a QR code instead'
                    : 'Enter a setup key instead',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
