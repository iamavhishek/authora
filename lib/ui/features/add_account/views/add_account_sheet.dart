import 'dart:async';

import 'package:auth_app/data/services/temporary_file_cleanup.dart';
import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:reactive_forms/reactive_forms.dart';

class AddAccountSheet extends StatefulWidget {
  const AddAccountSheet({super.key});
  @override
  State<AddAccountSheet> createState() => _AddAccountSheetState();
}

enum _AddMode { choices, scan, manual }

class _AddAccountSheetState extends State<AddAccountSheet> {
  late final FormGroup form;
  final MobileScannerController _scannerController = MobileScannerController();
  final ImagePicker _imagePicker = ImagePicker();
  _AddMode _mode = _AddMode.choices;
  bool _captured = false;
  bool _showSecret = false;
  bool _importing = false;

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
    unawaited(_scannerController.dispose());
    form.dispose();
    super.dispose();
  }

  void _setMode(_AddMode mode) {
    context.read<AuthenticatorMutationBloc>().add(
      const AuthenticatorMutationEvent.reset(),
    );
    setState(() {
      _mode = mode;
      _captured = false;
    });
  }

  Future<void> _pickFromGallery() async {
    if (_importing) return;
    setState(() => _importing = true);
    XFile? image;
    try {
      image = await context.read<NativeInteractionTracker>().run(
        () => _imagePicker.pickImage(source: ImageSource.gallery),
      );
      if (image == null) return;
      final capture = await _scannerController.analyzeImage(image.path);
      final value = capture?.barcodes.firstOrNull?.rawValue;
      if (value == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No QR code found in that image.')),
          );
        }
        return;
      }
      if (!mounted) return;
      context.read<AuthenticatorMutationBloc>().add(
        AuthenticatorMutationEvent.addFromUri(value),
      );
    } finally {
      if (image != null) {
        await deleteTemporaryPickedImage(image.path);
      }
      if (mounted) setState(() => _importing = false);
    }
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
        issuer: (form.control('issuer').value as String).trim(),
        label: (form.control('label').value as String).trim(),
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
        context.pop();
      } else if (state.status == AuthenticatorMutationStatus.failure) {
        setState(() => _captured = false);
      }
    },
    child: ReactiveForm(
      formGroup: form,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.add_moderator_outlined,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add an account',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text('Your secret stays encrypted on this device'),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: context.pop,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_mode != _AddMode.choices) ...[
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<_AddMode>(
                  segments: const [
                    ButtonSegment(
                      value: _AddMode.scan,
                      icon: Icon(Icons.qr_code_scanner_rounded),
                      label: Text('Scan QR'),
                    ),
                    ButtonSegment(
                      value: _AddMode.manual,
                      icon: Icon(Icons.keyboard_alt_outlined),
                      label: Text('Setup key'),
                    ),
                  ],
                  selected: {_mode},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) => _setMode(selection.first),
                ),
              ),
              const SizedBox(height: 16),
            ],
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: switch (_mode) {
                _AddMode.choices => _AddMethodChoices(
                  key: const ValueKey('choices'),
                  importing: _importing,
                  onScan: () => _setMode(_AddMode.scan),
                  onGallery: _pickFromGallery,
                  onManual: () => _setMode(_AddMode.manual),
                ),
                _AddMode.manual => _ManualAccountForm(
                  key: const ValueKey('manual'),
                  showSecret: _showSecret,
                  onToggleSecret: () =>
                      setState(() => _showSecret = !_showSecret),
                ),
                _AddMode.scan => _Scanner(
                  key: const ValueKey('scanner'),
                  controller: _scannerController,
                  onDetect: _scan,
                ),
              },
            ),
            BlocBuilder<AuthenticatorMutationBloc, AuthenticatorMutationState>(
              builder: (context, state) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.status == AuthenticatorMutationStatus.failure) ...[
                    const SizedBox(height: 12),
                    _ErrorBanner(
                      message: state.message ?? 'Could not add account.',
                    ),
                  ],
                  if (_mode == _AddMode.manual) ...[
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed:
                          state.status == AuthenticatorMutationStatus.inProgress
                          ? null
                          : _saveManual,
                      child:
                          state.status == AuthenticatorMutationStatus.inProgress
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Save account'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Scanner extends StatelessWidget {
  const _Scanner({
    super.key,
    required this.controller,
    required this.onDetect,
  });
  final MobileScannerController controller;
  final ValueChanged<BarcodeCapture> onDetect;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 300,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MobileScanner(controller: controller, onDetect: onDetect),
              Center(
                child: Container(
                  width: 212,
                  height: 212,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .68),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Place the QR code inside the frame',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            'Scanning happens only on your device',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ],
  );
}

class _AddMethodChoices extends StatelessWidget {
  const _AddMethodChoices({
    super.key,
    required this.importing,
    required this.onScan,
    required this.onGallery,
    required this.onManual,
  });
  final bool importing;
  final VoidCallback onScan;
  final VoidCallback onGallery;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _MethodTile(
        icon: Icons.qr_code_scanner_rounded,
        title: 'Scan QR code',
        subtitle: 'Use your camera to scan a setup code',
        onTap: onScan,
        emphasized: true,
      ),
      const SizedBox(height: 10),
      _MethodTile(
        icon: Icons.photo_library_outlined,
        title: 'Add from gallery',
        subtitle: 'Choose a QR code image from your phone',
        onTap: importing ? null : onGallery,
        trailing: importing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : null,
      ),
      const SizedBox(height: 10),
      _MethodTile(
        icon: Icons.keyboard_alt_outlined,
        title: 'Enter setup key',
        subtitle: 'Type the service details and secret manually',
        onTap: onManual,
      ),
    ],
  );
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    this.emphasized = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: emphasized
          ? scheme.primaryContainer.withValues(alpha: .6)
          : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: emphasized
              ? scheme.primary.withValues(alpha: .25)
              : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: emphasized
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: emphasized
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ?? const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManualAccountForm extends StatelessWidget {
  const _ManualAccountForm({
    super.key,
    required this.showSecret,
    required this.onToggleSecret,
  });
  final bool showSecret;
  final VoidCallback onToggleSecret;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ReactiveTextField<String>(
        formControlName: 'issuer',
        textCapitalization: TextCapitalization.words,
        validationMessages: {
          ValidationMessage.required: (_) => 'Enter the service name',
        },
        decoration: const InputDecoration(
          labelText: 'Service',
          hintText: 'GitHub, Dropbox, Microsoft…',
          prefixIcon: Icon(Icons.business_rounded),
        ),
      ),
      const SizedBox(height: 12),
      ReactiveTextField<String>(
        formControlName: 'label',
        keyboardType: TextInputType.emailAddress,
        validationMessages: {
          ValidationMessage.required: (_) => 'Enter the account name',
        },
        decoration: const InputDecoration(
          labelText: 'Account name',
          hintText: 'name@example.com',
          prefixIcon: Icon(Icons.alternate_email_rounded),
        ),
      ),
      const SizedBox(height: 12),
      ReactiveTextField<String>(
        formControlName: 'secret',
        autocorrect: false,
        obscureText: !showSecret,
        textCapitalization: TextCapitalization.characters,
        validationMessages: {
          ValidationMessage.required: (_) => 'Enter the setup key',
        },
        decoration: InputDecoration(
          labelText: 'Setup key',
          hintText: '8 or more Base32 characters',
          prefixIcon: const Icon(Icons.key_rounded),
          suffixIcon: IconButton(
            tooltip: showSecret ? 'Hide setup key' : 'Show setup key',
            onPressed: onToggleSecret,
            icon: Icon(
              showSecret
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
        ),
      ),
    ],
  );
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(
          Icons.error_outline_rounded,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
        ),
      ],
    ),
  );
}
