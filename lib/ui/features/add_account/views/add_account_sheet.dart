import 'package:auth_app/ui/core/account_icon_picker.dart';
import 'package:auth_app/ui/core/account_service_icon.dart';
import 'package:auth_app/domain/models/account_editor_details.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';

import 'dart:async';

import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/core/router/route_names.dart';
import 'package:auth_app/data/services/temporary_file_cleanup.dart';
import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/domain/models/enrollment_preview.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:auth_app/ui/core/account_tag_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AddAccountSheet extends StatefulWidget {
  const AddAccountSheet({super.key})
    : _initialMode = _AddMode.choices,
      _pickGallery = false,
      account = null;
  const AddAccountSheet.scan({super.key})
    : _initialMode = _AddMode.scan,
      _pickGallery = false,
      account = null;
  const AddAccountSheet.manual({super.key})
    : _initialMode = _AddMode.manual,
      _pickGallery = false,
      account = null;
  const AddAccountSheet.gallery({super.key})
    : _initialMode = _AddMode.choices,
      _pickGallery = true,
      account = null;
  const AddAccountSheet.edit({super.key, required this.account})
    : _initialMode = _AddMode.manual,
      _pickGallery = false;
  final AccountEditorDetails? account;
  final bool _pickGallery;

  final _AddMode _initialMode;
  @override
  State<AddAccountSheet> createState() => _AddAccountSheetState();
}

enum _AddMode { choices, scan, manual, review }

enum _ManualKind { totp, hotp, steam, motp, yaotp }

class _AddAccountSheetState extends State<AddAccountSheet> {
  late final FormGroup form;
  final MobileScannerController _scannerController = MobileScannerController();
  final ImagePicker _imagePicker = ImagePicker();
  _AddMode _mode = _AddMode.choices;
  bool _captured = false;
  bool _showSecret = false;
  bool _importing = false;

  _ManualKind get _manualKind {
    final value = form.control('kind').value;
    return value is _ManualKind ? value : _ManualKind.totp;
  }

  @override
  void initState() {
    super.initState();
    _mode = widget._initialMode;
    form = FormGroup({
      'issuer': FormControl<String>(validators: [Validators.required]),
      'label': FormControl<String>(validators: [Validators.required]),
      'secret': FormControl<String>(validators: [Validators.required]),
      'kind': FormControl<_ManualKind>(value: _ManualKind.totp),
      'algorithm': FormControl<HashAlgorithm>(value: HashAlgorithm.sha1),
      'digits': FormControl<int>(value: 6),
      'period': FormControl<String>(value: '30'),
      'counter': FormControl<String>(value: '0'),
      'pin': FormControl<String>(),
      'tags': FormControl<List<String>>(value: const []),
      'notes': FormControl<String>(),
      'iconSlug': FormControl<String>(value: widget.account?.iconSlug ?? ''),
    });
    final account = widget.account;
    if (account != null) {
      form.patchValue({
        'issuer': account.issuer,
        'label': account.label,
        'kind': _ManualKind.values.firstWhere(
          (kind) => kind.name == account.kind,
        ),
        'secret': '••••••••',
        'tags': account.tags,
        'notes': account.notes,
      });
      final config = account.config;
      if (config is TotpConfig) {
        form.patchValue({
          'algorithm': config.algorithm,
          'digits': config.digits,
          'period': '${config.periodSeconds}',
        });
      } else if (config is HotpConfig) {
        form.patchValue({
          'algorithm': config.algorithm,
          'digits': config.digits,
          'counter': '${config.counter}',
        });
      }
      for (final name in [
        'kind',
        'secret',
        'algorithm',
        'digits',
        'period',
        'counter',
        'pin',
      ]) {
        form.control(name).markAsDisabled();
      }
    }
    if (widget._pickGallery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pickFromGallery();
      });
    }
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

  Widget _surface({required PreferredSizeWidget appBar, required Widget body}) {
    if (widget._initialMode == _AddMode.choices && !widget._pickGallery) {
      return Material(
        color: Theme.of(context).bottomSheetTheme.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(top: false, child: body),
      );
    }
    if (_mode == _AddMode.scan) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SizedBox.expand(
          child: _Scanner(controller: _scannerController, onDetect: _scan),
        ),
      );
    }
    return Scaffold(
      appBar: appBar,
      body: body,
      bottomNavigationBar: _mode == _AddMode.manual
          ? Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Material(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child:
                      BlocBuilder<
                        AuthenticatorMutationBloc,
                        AuthenticatorMutationState
                      >(
                        builder: (context, state) {
                          final busy =
                              state.status ==
                              AuthenticatorMutationStatus.inProgress;
                          return FilledButton(
                            onPressed: busy ? null : () => _saveForm(),
                            child: busy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(context.l10n.saveAccount),
                          );
                        },
                      ),
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _openPage(_AddMode mode) async {
    context.read<AuthenticatorMutationBloc>().add(
      const AuthenticatorMutationEvent.reset(),
    );
    final saved = await context.pushNamed<bool>(
      RouteNames.addAccount,
      queryParameters: {'mode': mode == _AddMode.scan ? 'scan' : 'manual'},
    );
    if (!mounted) return;
    if (saved == true) {
      context.pop(true);
    } else {
      context.read<AuthenticatorMutationBloc>().add(
        const AuthenticatorMutationEvent.reset(),
      );
    }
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
            SnackBar(content: Text(context.l10n.noQrInImage)),
          );
        }
        return;
      }
      if (!mounted) return;
      context.read<AuthenticatorMutationBloc>().add(
        AuthenticatorMutationEvent.previewEnrollment(value),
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
      AuthenticatorMutationEvent.previewEnrollment(value),
    );
  }

  void _saveManual({bool confirmWeak = false}) {
    form.markAllAsTouched();
    if (!form.valid) return;
    final issuer = (form.control('issuer').value as String).trim();
    final label = (form.control('label').value as String).trim();
    final secret = (form.control('secret').value as String).replaceAll(
      ' ',
      '',
    );
    final algorithm =
        form.control('algorithm').value as HashAlgorithm? ?? HashAlgorithm.sha1;
    final digits = form.control('digits').value as int? ?? 6;
    final pin = ((form.control('pin').value as String?) ?? '').trim();
    final parameters = <String, String>{
      'secret': secret,
      'issuer': issuer,
      if (_manualKind == _ManualKind.totp ||
          _manualKind == _ManualKind.hotp) ...{
        'algorithm': algorithm.wireName,
        'digits': '$digits',
      },
      if (_manualKind == _ManualKind.totp)
        'period': (form.control('period').value as String?) ?? '',
      if (_manualKind == _ManualKind.hotp)
        'counter': (form.control('counter').value as String?) ?? '',
      if ((_manualKind == _ManualKind.motp ||
              _manualKind == _ManualKind.yaotp) &&
          pin.isNotEmpty)
        'pin': pin,
    };
    context.read<AuthenticatorMutationBloc>().add(
      AuthenticatorMutationEvent.previewEnrollment(
        Uri(
          scheme: 'otpauth',
          host: _manualKind.name,
          path: '$issuer:$label',
          queryParameters: parameters,
        ).toString(),
        tags: (form.control('tags').value as List<String>?) ?? const [],
        notes: (form.control('notes').value as String?) ?? '',
      ),
    );
  }

  void _saveForm() {
    final account = widget.account;
    if (account == null) {
      _saveManual();
      return;
    }
    form.markAllAsTouched();
    if (!form.valid) return;
    context.read<AuthenticatorMutationBloc>().add(
      AuthenticatorMutationEvent.updateDetails(
        id: account.id,
        issuer: form.control('issuer').value as String,
        label: form.control('label').value as String,
        tags: form.control('tags').value as List<String>,
        notes: form.control('notes').value as String,
        iconSlug: form.control('iconSlug').value as String,
      ),
    );
  }

  Future<void> _showWeakDialog(String message, VoidCallback onImport) async {
    final confirmed = await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.weakKeyTitle),
        content: Text(dialogContext.l10n.importAnyway(message)),
        actions: [
          TextButton(
            onPressed: () => dialogContext.pop(false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => dialogContext.pop(true),
            child: Text(dialogContext.l10n.importWeakKey),
          ),
        ],
      ),
    );
    if (confirmed == true) onImport();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<AuthenticatorMutationBloc, AuthenticatorMutationState>(
    listener: (context, state) {
      if (ModalRoute.of(context)?.isCurrent == false) return;
      if (state.preview != null && widget.account == null) {
        setState(() {
          _mode = _AddMode.review;
          _captured = false;
        });
      } else if (state.status == AuthenticatorMutationStatus.success) {
        // Close enrollment after the account is saved.
        context.pop(true);
      } else if (state.status == AuthenticatorMutationStatus.failure) {
        if (_mode == _AddMode.scan) {
          setState(() => _captured = false);
        }
        final weakWarning = state.weakWarning;
        if (weakWarning != null && _mode == _AddMode.manual) {
          _showWeakDialog(
            weakWarning,
            () => _saveManual(confirmWeak: true),
          );
        }
      }
    },
    child: _surface(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            if (_mode == _AddMode.review) {
              _setMode(widget._initialMode);
            } else {
              context.pop();
            }
          },
        ),
        title: Text(
          _mode == _AddMode.scan
              ? context.l10n.scanQrCode
              : _mode == _AddMode.manual
              ? (widget.account == null
                    ? context.l10n.enterSetupKey
                    : context.l10n.editAccount)
              : context.l10n.addAnAccount,
        ),
      ),
      body: ReactiveForm(
        formGroup: form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            16,
            12,
            16,
            24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_mode == _AddMode.choices) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.addAnAccount,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.closeAction,
                      onPressed: () => context.pop(),
                      icon: const Icon(LucideIcons.x),
                    ),
                  ],
                ),
                Text(context.l10n.secretStaysEncrypted),
                const SizedBox(height: 24),
              ],
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: switch (_mode) {
                  _AddMode.choices => _AddMethodChoices(
                    key: const ValueKey('choices'),
                    importing: _importing,
                    onScan: () => _openPage(_AddMode.scan),
                    onGallery: _pickFromGallery,
                    onManual: () => _openPage(_AddMode.manual),
                  ),
                  _AddMode.manual => _ManualAccountForm(
                    key: const ValueKey('manual'),
                    editing: widget.account != null,
                    showSecret: _showSecret,
                    onToggleSecret: () =>
                        setState(() => _showSecret = !_showSecret),
                  ),
                  _AddMode.scan => _Scanner(
                    key: const ValueKey('scanner'),
                    controller: _scannerController,
                    onDetect: _scan,
                  ),
                  _AddMode.review => _ReviewScreen(
                    key: const ValueKey('review'),
                    onBack: () => _setMode(widget._initialMode),
                  ),
                },
              ),
              BlocBuilder<
                AuthenticatorMutationBloc,
                AuthenticatorMutationState
              >(
                builder: (context, state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.status == AuthenticatorMutationStatus.failure &&
                        state.message != null) ...[
                      const SizedBox(height: 12),
                      _ErrorBanner(
                        message: localizeMessage(context.l10n, state.message),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ReviewScreen extends StatelessWidget {
  const _ReviewScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AuthenticatorMutationBloc, AuthenticatorMutationState>(
        builder: (context, state) {
          final EnrollmentPreview? preview = state.preview;
          if (preview == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final busy = state.status == AuthenticatorMutationStatus.inProgress;
          final l10n = context.l10n;
          final kindLabel = switch (preview.kind) {
            'totp' => l10n.totpLabel,
            'hotp' => l10n.hotpLabel,
            'steam' => l10n.steamLabel,
            'motp' => l10n.motpLabel,
            'yaotp' => l10n.yaotpLabel,
            _ => preview.kind,
          };
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ReviewRow(label: l10n.reviewService, value: preview.issuer),
              _ReviewRow(label: l10n.reviewAccount, value: preview.label),
              _ReviewRow(label: l10n.reviewType, value: kindLabel),
              if (preview.algorithm != null)
                _ReviewRow(
                  label: l10n.reviewAlgorithm,
                  value: preview.algorithm!,
                ),
              if (preview.digits != null)
                _ReviewRow(
                  label: l10n.reviewDigits,
                  value: '${preview.digits}',
                ),
              if (preview.periodSeconds != null)
                _ReviewRow(
                  label: l10n.reviewPeriod,
                  value: '${preview.periodSeconds}s',
                ),
              if (preview.counter != null)
                _ReviewRow(
                  label: l10n.reviewCounter,
                  value: '${preview.counter}',
                ),
              const SizedBox(height: 12),
              _SecurityStatus(preview: preview),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy ? null : onBack,
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: busy
                          ? null
                          : () => context.read<AuthenticatorMutationBloc>().add(
                              AuthenticatorMutationEvent.confirmPreview(
                                confirmWeak: preview.requiresWeakConfirmation,
                              ),
                            ),
                      child: busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              preview.requiresWeakConfirmation
                                  ? l10n.importWeakKey
                                  : l10n.importAction,
                            ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _SecurityStatus extends StatelessWidget {
  const _SecurityStatus({required this.preview});
  final EnrollmentPreview preview;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final (icon, color, title, body) = preview.requiresWeakConfirmation
        ? (
            LucideIcons.triangleAlert,
            scheme.error,
            l10n.weakSecret,
            preview.strengthMessage ?? l10n.weakRecommended,
          )
        : preview.isLegacy
        ? (
            LucideIcons.history,
            scheme.tertiary,
            l10n.legacyFormat,
            preview.legacyMessage ?? l10n.keptForCompatibility,
          )
        : (
            LucideIcons.circleCheck,
            scheme.primary,
            l10n.standardLabel,
            preview.strengthMessage ?? l10n.readyToImport,
          );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Scanner extends StatefulWidget {
  const _Scanner({
    super.key,
    required this.controller,
    required this.onDetect,
  });
  final MobileScannerController controller;
  final ValueChanged<BarcodeCapture> onDetect;

  @override
  State<_Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<_Scanner> with WidgetsBindingObserver {
  Future<void> _lifecycleOperation = Future<void>.value();
  MobileScannerController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    // MobileScanner only observes lifecycle for its internally owned controller.
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Permission dialogs can interrupt the initial start. Let it finish first.
    if (!controller.value.hasCameraPermission) return;
    _lifecycleOperation = _lifecycleOperation.then((_) async {
      if (!mounted || !controller.value.hasCameraPermission) return;
      try {
        if (state == AppLifecycleState.resumed) {
          if (!controller.value.isRunning && !controller.value.isStarting) {
            await controller.start();
          }
        } else {
          await controller.stop();
        }
      } on MobileScannerException {
        // The controller exposes start errors to MobileScanner's error UI.
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      MobileScanner(
        controller: controller,
        onDetect: widget.onDetect,
      ),
      const IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black54, Colors.transparent, Colors.black87],
              stops: [0, .45, 1],
            ),
          ),
        ),
      ),
      Center(
        child: Container(
          width: 248,
          height: 248,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 3),
            borderRadius: BorderRadius.circular(28),
          ),
        ),
      ),
      SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => context.pop(),
                    icon: const Icon(LucideIcons.arrowLeft),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      context.l10n.scanQrCode,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(24),
              child:
                  BlocBuilder<
                    AuthenticatorMutationBloc,
                    AuthenticatorMutationState
                  >(
                    builder: (context, state) => Column(
                      children: [
                        Text(
                          state.status == AuthenticatorMutationStatus.inProgress
                              ? context.l10n.readingCode
                              : context.l10n.placeQrInside,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          context.l10n.scanningOnlyDevice,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        if (state.status ==
                                AuthenticatorMutationStatus.failure &&
                            state.message != null) ...[
                          const SizedBox(height: 16),
                          _ErrorBanner(
                            message: localizeMessage(
                              context.l10n,
                              state.message,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
            ),
          ],
        ),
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        _MethodTile(
          icon: LucideIcons.scanQrCode,
          title: l10n.scanQrCode,
          subtitle: l10n.scanQrCodeSubtitle,
          onTap: onScan,
          emphasized: true,
        ),
        const SizedBox(height: 10),
        _MethodTile(
          icon: LucideIcons.images,
          title: l10n.addFromGallery,
          subtitle: l10n.addFromGallerySubtitle,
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
          icon: LucideIcons.keyboard,
          title: l10n.enterSetupKey,
          subtitle: l10n.enterSetupKeySubtitle,
          onTap: onManual,
        ),
      ],
    );
  }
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
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: emphasized
              ? scheme.primary.withValues(alpha: .25)
              : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(24),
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
              trailing ?? const Icon(LucideIcons.chevronRight),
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
    this.editing = false,
  });
  final bool editing;
  final bool showSecret;
  final VoidCallback onToggleSecret;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (editing) ...[
          ReactiveValueListenableBuilder<String>(
            formControlName: 'iconSlug',
            builder: (context, control, _) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ConfiguredAccountServiceIcon(
                issuer:
                    (ReactiveForm.of(context) as FormGroup)
                            .control('issuer')
                            .value
                        as String,
                iconSlug: control.value ?? '',
              ),
              title: Text(l10n.accountIcon),
              trailing: TextButton(
                onPressed: () async {
                  final selected = await showDialog<String>(
                    useRootNavigator: false,
                    context: context,
                    builder: (_) => const AccountIconPicker(),
                  );
                  if (selected != null && context.mounted) {
                    control.updateValue(selected);
                  }
                },
                child: Text(l10n.changeIcon),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        ReactiveDropdownField<_ManualKind>(
          isExpanded: true,
          selectedItemBuilder: (_) => [
            for (final label in [
              l10n.totpLabel,
              l10n.hotpLabel,
              l10n.steamLabel,
              l10n.motpLabel,
              l10n.yaotpLabel,
            ])
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
          icon: const Icon(LucideIcons.chevronDown),
          formControlName: 'kind',
          onChanged: (control) {
            if (control.value == _ManualKind.hotp) {
              final group = ReactiveForm.of(context) as FormGroup;
              final digits = group.control('digits');
              if ((digits.value as int? ?? 6) > 8) {
                digits.updateValue(8);
              }
            }
          },
          decoration: InputDecoration(
            labelText: l10n.accountType,
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(
              value: _ManualKind.totp,
              child: Text(l10n.totpLabel),
            ),
            DropdownMenuItem(
              value: _ManualKind.hotp,
              child: Text(l10n.hotpLabel),
            ),
            DropdownMenuItem(
              value: _ManualKind.steam,
              child: Text(l10n.steamLabel),
            ),
            DropdownMenuItem(
              value: _ManualKind.motp,
              child: Text(l10n.motpLabel),
            ),
            DropdownMenuItem(
              value: _ManualKind.yaotp,
              child: Text(l10n.yaotpLabel),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ReactiveTextField<String>(
          formControlName: 'issuer',
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          validationMessages: {
            ValidationMessage.required: (_) => l10n.enterServiceName,
          },
          decoration: InputDecoration(
            labelText: l10n.serviceLabel,
            hintText: l10n.serviceHint,
            prefixIcon: const Icon(LucideIcons.building2),
          ),
        ),
        const SizedBox(height: 12),
        ReactiveTextField<String>(
          formControlName: 'label',
          textInputAction: TextInputAction.next,
          keyboardType: TextInputType.emailAddress,
          validationMessages: {
            ValidationMessage.required: (_) => l10n.enterAccountName,
          },
          decoration: InputDecoration(
            labelText: l10n.accountNameLabel,
            hintText: l10n.accountNameHint,
            prefixIcon: const Icon(LucideIcons.atSign),
          ),
        ),
        const SizedBox(height: 12),
        ReactiveValueListenableBuilder<_ManualKind>(
          formControlName: 'kind',
          builder: (context, kindControl, _) {
            final kind = kindControl.value ?? _ManualKind.totp;
            return _KindFields(
              editing: editing,
              kind: kind,
              showSecret: showSecret,
              onToggleSecret: onToggleSecret,
            );
          },
        ),
        const SizedBox(height: 12),
        ReactiveValueListenableBuilder<List<String>>(
          formControlName: 'tags',
          builder: (context, control, child) => AccountTagPicker(
            value: control.value ?? const [],
            onChanged: control.updateValue,
            queryBloc: context.read<TagQueryBloc>(),
            mutationBloc: context.read<TagMutationBloc>(),
          ),
        ),
        const SizedBox(height: 12),
        ReactiveTextField<String>(
          formControlName: 'notes',
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: l10n.notesLabel,
            prefixIcon: const Icon(LucideIcons.notebookPen),
          ),
        ),
      ],
    );
  }
}

class _KindFields extends StatelessWidget {
  const _KindFields({
    this.editing = false,
    required this.kind,
    required this.showSecret,
    required this.onToggleSecret,
  });
  final bool editing;
  final _ManualKind kind;
  final bool showSecret;
  final VoidCallback onToggleSecret;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        ReactiveTextField<String>(
          formControlName: 'secret',
          textInputAction: TextInputAction.next,
          autocorrect: false,
          obscureText: !showSecret,
          textCapitalization:
              kind == _ManualKind.motp || kind == _ManualKind.steam
              ? TextCapitalization.none
              : TextCapitalization.characters,
          validationMessages: {
            ValidationMessage.required: (_) => l10n.enterSetupKeyValidation,
          },
          decoration: InputDecoration(
            labelText: switch (kind) {
              _ManualKind.steam => l10n.sharedSecret,
              _ManualKind.motp => l10n.initSecret,
              _ManualKind.yaotp => l10n.yandexPayload,
              _ => l10n.setupKeyLabel,
            },
            hintText: switch (kind) {
              _ManualKind.motp => l10n.motpHint,
              _ManualKind.steam => l10n.steamHint,
              _ => l10n.base32Hint,
            },
            prefixIcon: const Icon(LucideIcons.keyRound),
            suffixIcon: editing
                ? const Icon(LucideIcons.lockKeyhole)
                : IconButton(
                    tooltip: showSecret ? l10n.hideSetupKey : l10n.showSetupKey,
                    onPressed: onToggleSecret,
                    icon: Icon(
                      showSecret ? LucideIcons.eyeOff : LucideIcons.eye,
                    ),
                  ),
          ),
        ),
        if (kind == _ManualKind.totp || kind == _ManualKind.hotp) ...[
          const SizedBox(height: 12),
          _ResponsiveFieldPair(
            first: ReactiveDropdownField<HashAlgorithm>(
              isExpanded: true,
              icon: const Icon(LucideIcons.chevronDown),
              formControlName: 'algorithm',
              decoration: InputDecoration(
                labelText: l10n.algorithmLabel,
                border: const OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: HashAlgorithm.sha1,
                  child: Text('SHA-1'),
                ),
                DropdownMenuItem(
                  value: HashAlgorithm.sha256,
                  child: Text('SHA-256'),
                ),
                DropdownMenuItem(
                  value: HashAlgorithm.sha512,
                  child: Text('SHA-512'),
                ),
              ],
            ),
            second: ReactiveDropdownField<int>(
              isExpanded: true,
              icon: const Icon(LucideIcons.chevronDown),
              formControlName: 'digits',
              decoration: InputDecoration(
                labelText: l10n.digitsLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (
                  var digits = 6;
                  digits <= (kind == _ManualKind.totp ? 10 : 8);
                  digits++
                )
                  DropdownMenuItem(value: digits, child: Text('$digits')),
              ],
            ),
          ),
        ],
        if (kind == _ManualKind.totp) ...[
          const SizedBox(height: 12),
          ReactiveTextField<String>(
            formControlName: 'period',
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.periodSeconds,
              hintText: l10n.periodHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
        if (kind == _ManualKind.hotp) ...[
          const SizedBox(height: 12),
          ReactiveTextField<String>(
            formControlName: 'counter',
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.initialCounter,
              hintText: l10n.counterHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
        if (kind == _ManualKind.motp || kind == _ManualKind.yaotp) ...[
          const SizedBox(height: 12),
          ReactiveTextField<String>(
            formControlName: 'pin',
            obscureText: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: kind == _ManualKind.yaotp
                  ? l10n.pinOptionalFull
                  : l10n.pinOptional,
              hintText: kind == _ManualKind.yaotp
                  ? l10n.pinHintYandex
                  : l10n.pinHintDefault,
              prefixIcon: const Icon(LucideIcons.hash),
              border: const OutlineInputBorder(),
            ),
          ),
        ],
        if (kind == _ManualKind.steam)
          _LegacyNotice(
            text: l10n.steamNotice,
          ),
        if (kind == _ManualKind.motp)
          _LegacyNotice(
            text: l10n.motpNotice,
          ),
        if (kind == _ManualKind.yaotp)
          _LegacyNotice(
            text: l10n.yaotpNotice,
          ),
      ],
    );
  }
}

class _LegacyNotice extends StatelessWidget {
  const _LegacyNotice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(
        context,
      ).colorScheme.tertiaryContainer.withValues(alpha: .5),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          LucideIcons.history,
          size: 20,
          color: Theme.of(context).colorScheme.onTertiaryContainer,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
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
          LucideIcons.circleAlert,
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

class _ResponsiveFieldPair extends StatelessWidget {
  const _ResponsiveFieldPair({required this.first, required this.second});
  final Widget first, second;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final largeText = MediaQuery.textScalerOf(context).scale(16) > 24;
      if (constraints.maxWidth < 400 || largeText) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(height: 12), second],
        );
      }
      return Row(
        children: [
          Expanded(child: first),
          const SizedBox(width: 12),
          Expanded(child: second),
        ],
      );
    },
  );
}
