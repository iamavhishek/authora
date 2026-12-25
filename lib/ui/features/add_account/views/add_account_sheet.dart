import 'dart:async';

import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/services/temporary_file_cleanup.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/domain/models/account_editor_details.dart';
import 'package:authora/domain/models/authenticator_config.dart';
import 'package:authora/domain/models/enrollment_preview.dart';
import 'package:authora/domain/models/hash_algorithm.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/ui/core/account_icon_picker.dart';
import 'package:authora/ui/core/account_service_icon.dart';
import 'package:authora/ui/core/account_tag_picker.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/design/app_banner.dart';
import 'package:authora/ui/core/design/app_field.dart';
import 'package:authora/ui/core/design/app_section.dart';
import 'package:authora/ui/core/design/app_segmented.dart';
import 'package:authora/ui/core/design/app_submit_button.dart';
import 'package:authora/ui/core/the_svg_icon_catalog.dart';
import 'package:authora/l10n/app_localizations.dart';
import 'package:flutter/services.dart';

import 'package:authora/ui/core/bridged_reactive_form.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:authora/ui/core/design/app_message.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:reactive_forms/reactive_forms.dart';

class AddAccountSheet extends StatefulWidget {
  const AddAccountSheet({super.key})
    : _initialMode = _AddMode.manual,
      _pickGallery = false,
      galleryImagePath = null,
      account = null;
  const AddAccountSheet.scan({super.key})
    : _initialMode = _AddMode.scan,
      _pickGallery = false,
      galleryImagePath = null,
      account = null;
  const AddAccountSheet.manual({super.key})
    : _initialMode = _AddMode.manual,
      _pickGallery = false,
      galleryImagePath = null,
      account = null;
  const AddAccountSheet.gallery({super.key, this.galleryImagePath})
    : _initialMode = _AddMode.loading,
      _pickGallery = true,
      account = null;
  const AddAccountSheet.edit({super.key, required this.account})
    : _initialMode = _AddMode.manual,
      _pickGallery = false,
      galleryImagePath = null;
  final AccountEditorDetails? account;
  final bool _pickGallery;
  final String? galleryImagePath;

  final _AddMode _initialMode;
  @override
  State<AddAccountSheet> createState() => _AddAccountSheetState();
}

enum _AddMode { loading, scan, manual, review }

enum _ManualKind {
  totp,
  hotp,
  steam;

  String fullLabel(AppLocalizations l10n) => switch (this) {
    totp => l10n.totpLabel,
    hotp => l10n.hotpLabel,
    steam => l10n.steamLabel,
  };
}

class _AddAccountSheetState extends State<AddAccountSheet> {
  late final FormGroup form;
  final MobileScannerController _scannerController = MobileScannerController();
  final ImagePicker _imagePicker = ImagePicker();
  _AddMode _mode = _AddMode.loading;
  bool _captured = false;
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
      ]) {
        form.control(name).markAsDisabled();
      }
    }
    if (widget._pickGallery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pickFromGallery(imagePath: widget.galleryImagePath);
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
                          return AppSubmitButton(
                            label: context.l10n.saveAccount,
                            busy: busy,
                            onPressed: _saveForm,
                          );
                        },
                      ),
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _pickFromGallery({String? imagePath}) async {
    if (_importing) return;
    setState(() => _importing = true);
    XFile? image;
    try {
      image = imagePath != null
          ? XFile(imagePath)
          : await context.read<NativeInteractionTracker>().run(
              () => _imagePicker.pickImage(source: ImageSource.gallery),
            );
      if (image == null) {
        if (mounted && widget._pickGallery) context.pop();
        return;
      }
      final capture = await _scannerController.analyzeImage(image.path);
      final value = capture?.barcodes.firstOrNull?.rawValue;
      if (value == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showMessage(context.l10n.noQrInImage);
          if (widget._pickGallery) context.pop();
        }
        return;
      }
      if (!mounted) return;
      context.read<AuthenticatorMutationBloc>().add(
        AuthenticatorMutationEvent.previewEnrollment(value),
      );
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showMessage(context.l10n.couldNotOpenPhotos);
        if (widget._pickGallery) context.pop();
      }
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
    final parameters = <String, String>{
      'secret': secret,
      'issuer': issuer,
      if (_manualKind == _ManualKind.totp ||
          _manualKind == _ManualKind.hotp) ...{
        'algorithm': algorithm.wireName,
        'digits': '$digits',
      },
      if (_manualKind == _ManualKind.totp) ...{
        'period': (form.control('period').value as String?) ?? '',
        // Force plain TOTP even when the service is called "Steam".
        'encoder': 'totp',
      },
      if (_manualKind == _ManualKind.hotp)
        'counter': (form.control('counter').value as String?) ?? '',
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
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.weakKeyTitle,
      message: l10n.importAnyway(message),
      confirmLabel: l10n.importWeakKey,
      cancelLabel: l10n.cancel,
    );
    if (confirmed) onImport();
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
        // Home is covered by this route, so it no longer reacts to mutations:
        // refresh the shared lists before closing.
        context.read<AuthenticatorQueryBloc>().add(
          const AuthenticatorQueryEvent.refresh(),
        );
        context.read<TagQueryBloc>().add(const TagQueryEvent.refresh());
        // Close enrollment after the account is saved.
        context.pop(true);
      } else if (state.status == AuthenticatorMutationStatus.failure) {
        if (widget._pickGallery && _mode == _AddMode.loading) {
          ScaffoldMessenger.of(context)
              .showMessage(localizeMessage(context.l10n, state.message));
          context.pop();
          return;
        }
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
    child: PopScope(
      // From the review, Back returns to the scanner or form, like the arrow.
      canPop: _mode != _AddMode.review || widget._pickGallery,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setMode(widget._initialMode);
      },
      child: _surface(
        appBar: AppBar(
          leading: BackButton(
            onPressed: () {
              if (_mode == _AddMode.review && !widget._pickGallery) {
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
        body: BridgedReactiveForm(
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
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: switch (_mode) {
                    _AddMode.loading => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    _AddMode.manual => _ManualAccountForm(
                      key: const ValueKey('manual'),
                      editing: widget.account != null,
                    ),
                    _AddMode.scan => _Scanner(
                      key: const ValueKey('scanner'),
                      controller: _scannerController,
                      onDetect: _scan,
                    ),
                    _AddMode.review => _ReviewScreen(
                      key: const ValueKey('review'),
                      onBack: () => widget._pickGallery
                          ? context.pop()
                          : _setMode(widget._initialMode),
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
                        AppBanner(
                          tone: AppBannerTone.danger,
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
    ),
  );
}

class _ReviewScreen extends StatelessWidget {
  const _ReviewScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<AuthenticatorMutationBloc, AuthenticatorMutationState>(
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
        _ => preview.kind,
      };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppGroup(
            dividerIndent: Space.s2,
            children: [
              AppTile.value(
                title: l10n.reviewService,
                trailingValue: preview.issuer,
              ),
              AppTile.value(
                title: l10n.reviewAccount,
                trailingValue: preview.label,
              ),
              AppTile.value(
                title: l10n.reviewType,
                trailingValue: kindLabel,
              ),
              if (preview.algorithm != null)
                AppTile.value(
                  title: l10n.reviewAlgorithm,
                  trailingValue: preview.algorithm!,
                ),
              if (preview.digits != null)
                AppTile.value(
                  title: l10n.reviewDigits,
                  trailingValue: '${preview.digits}',
                ),
              if (preview.periodSeconds != null)
                AppTile.value(
                  title: l10n.reviewPeriod,
                  trailingValue: '${preview.periodSeconds}s',
                ),
              if (preview.counter != null)
                AppTile.value(
                  title: l10n.reviewCounter,
                  trailingValue: '${preview.counter}',
                ),
            ],
          ),
          const SizedBox(height: Space.s2),
          if (preview.alreadyExists) ...[
            _ExistingAccountNotice(preview: preview),
            const SizedBox(height: Space.s2),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy ? null : onBack,
                    child: Text(l10n.cancel),
                  ),
                ),
                if (preview.existingInTrash) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppSubmitButton(
                      buttonKey: const ValueKey('restore-existing-account'),
                      busy: busy,
                      onPressed: busy
                          ? null
                          : () => context.read<AuthenticatorMutationBloc>().add(
                              AuthenticatorMutationEvent.restore(
                                preview.existingAccountId!,
                              ),
                            ),
                      label: l10n.restoreAction,
                    ),
                  ),
                ],
              ],
            ),
          ] else ...[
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
                  child: AppSubmitButton(
                    busy: busy,
                    onPressed: () =>
                        context.read<AuthenticatorMutationBloc>().add(
                          AuthenticatorMutationEvent.confirmPreview(
                            confirmWeak: preview.requiresWeakConfirmation,
                          ),
                        ),
                    label: preview.requiresWeakConfirmation
                        ? l10n.importWeakKey
                        : l10n.importAction,
                  ),
                ),
              ],
            ),
          ],
        ],
      );
    },
  );
}

class _ExistingAccountNotice extends StatelessWidget {
  const _ExistingAccountNotice({required this.preview});
  final EnrollmentPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final inTrash = preview.existingInTrash;
    return AppBanner(
      key: const ValueKey('existing-account-notice'),
      tone: AppBannerTone.info,
      icon: inTrash ? LucideIcons.trash2 : LucideIcons.circleCheck,
      title: inTrash ? l10n.accountInTrashTitle : l10n.accountAlreadyAddedTitle,
      message: inTrash
          ? l10n.accountInTrashBody(preview.issuer)
          : l10n.accountAlreadyAddedBody,
    );
  }
}

/// Only a weak key is red: it is the one result the person should act on.
class _SecurityStatus extends StatelessWidget {
  const _SecurityStatus({required this.preview});
  final EnrollmentPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (preview.requiresWeakConfirmation) {
      return AppBanner(
        tone: AppBannerTone.danger,
        icon: LucideIcons.triangleAlert,
        title: l10n.weakSecret,
        message: preview.strengthMessage ?? l10n.weakRecommended,
      );
    }
    return AppBanner(
      tone: AppBannerTone.info,
      icon: preview.isLegacy ? LucideIcons.history : LucideIcons.circleCheck,
      title: preview.isLegacy ? l10n.legacyFormat : l10n.standardLabel,
      message: preview.isLegacy
          ? preview.legacyMessage ?? l10n.keptForCompatibility
          : preview.strengthMessage ?? l10n.readyToImport,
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
            borderRadius: BorderRadius.circular(Radii.lg),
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
                          AppBanner(
                            tone: AppBannerTone.danger,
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

/// Three fields are enough for almost every service. Organising an account is
/// optional and comes next; code settings only matter when a service asks for
/// them, so they stay folded.
class _ManualAccountForm extends StatelessWidget {
  const _ManualAccountForm({super.key, this.editing = false});
  final bool editing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s3,
      children: [
        if (editing) const _IconSetting(),
        AppReactiveField(
          name: 'issuer',
          label: l10n.serviceLabel,
          hint: l10n.serviceHint,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          validationMessages: {
            ValidationMessage.required: (_) => l10n.enterServiceName,
          },
        ),
        AppReactiveField(
          name: 'label',
          label: l10n.accountNameLabel,
          hint: l10n.accountNameHint,
          textInputAction: TextInputAction.next,
          keyboardType: TextInputType.emailAddress,
          validationMessages: {
            ValidationMessage.required: (_) => l10n.enterAccountName,
          },
        ),
        // A saved key is never shown again, so editing has no field for it.
        if (!editing)
          ReactiveValueListenableBuilder<_ManualKind>(
            formControlName: 'kind',
            builder: (context, kind, _) {
              final steam = kind.value == _ManualKind.steam;
              return AppReactiveField(
                name: 'secret',
                label: steam ? l10n.sharedSecret : l10n.setupKeyLabel,
                hint: steam ? l10n.steamHint : l10n.base32Hint,
                secret: true,
                showTooltip: l10n.showSetupKey,
                hideTooltip: l10n.hideSetupKey,
                textInputAction: TextInputAction.next,
                textCapitalization: steam
                    ? TextCapitalization.none
                    : TextCapitalization.characters,
                validationMessages: {
                  ValidationMessage.required: (_) =>
                      l10n.enterSetupKeyValidation,
                },
              );
            },
          ),
        ReactiveValueListenableBuilder<List<String>>(
          formControlName: 'tags',
          builder: (context, control, _) => AccountTagPicker(
            value: control.value ?? const [],
            onChanged: control.updateValue,
            queryBloc: context.read<TagQueryBloc>(),
            mutationBloc: context.read<TagMutationBloc>(),
          ),
        ),
        AppReactiveField(
          name: 'notes',
          label: l10n.optionalField(l10n.notesLabel),
          minLines: 2,
          maxLines: 4,
          maxLength: 10000,
        ),
        if (editing) const _LockedCodeSettings() else const _CodeSettings(),
      ],
    );
  }
}

class _IconSetting extends StatelessWidget {
  const _IconSetting();

  @override
  Widget build(BuildContext context) => ReactiveValueListenableBuilder<String>(
    formControlName: 'iconSlug',
    builder: (context, control, _) {
      final l10n = context.l10n;
      final slug = control.value ?? '';
      final form = ReactiveForm.of(context)! as FormGroup;
      return AppGroup(
        children: [
          AppTile.navigation(
            leading: ConfiguredAccountServiceIcon(
              issuer: form.control('issuer').value as String? ?? '',
              iconSlug: slug,
            ),
            title: l10n.accountIcon,
            subtitle: slug.isEmpty
                ? l10n.automaticIcon
                : TheSvgIconCatalog.label(slug),
            onTap: () async {
              final selected = await showAccountIconPicker(context);
              if (selected != null && context.mounted) {
                control.updateValue(selected);
              }
            },
          ),
        ],
      );
    },
  );
}

/// The settings of a saved account. Changing them would only produce wrong
/// codes, so they are shown as facts instead of greyed-out inputs.
class _LockedCodeSettings extends StatelessWidget {
  const _LockedCodeSettings();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final form = ReactiveForm.of(context, listen: false)! as FormGroup;
    final kind = form.control('kind').value as _ManualKind;
    final algorithm = form.control('algorithm').value as HashAlgorithm;
    return AppSection(
      title: l10n.codeSettings,
      footer: l10n.codeSettingsLockedHint,
      dividerIndent: Space.s2,
      children: [
        AppTile.value(
          title: l10n.reviewType,
          trailingValue: kind.fullLabel(l10n),
        ),
        if (kind != _ManualKind.steam) ...[
          AppTile.value(
            title: l10n.reviewAlgorithm,
            trailingValue: _algorithmLabel(algorithm),
          ),
          AppTile.value(
            title: l10n.reviewDigits,
            trailingValue: '${form.control('digits').value}',
          ),
        ],
        if (kind == _ManualKind.totp)
          AppTile.value(
            title: l10n.reviewPeriod,
            trailingValue: '${form.control('period').value}s',
          ),
      ],
    );
  }
}

/// Folded by default: the defaults are what nearly every service uses.
class _CodeSettings extends StatefulWidget {
  const _CodeSettings();

  @override
  State<_CodeSettings> createState() => _CodeSettingsState();
}

class _CodeSettingsState extends State<_CodeSettings> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.s2,
    children: [
      AppGroup(
        children: [
          Semantics(
            expanded: _expanded,
            child: AppTile.action(
              key: const ValueKey('advanced-options'),
              icon: LucideIcons.slidersHorizontal,
              title: context.l10n.codeSettings,
              subtitle: context.l10n.codeSettingsHint,
              trailing: Icon(
                _expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                size: Sizes.iconMd,
                color: context.colors.textSecondary,
              ),
              onTap: () => setState(() => _expanded = !_expanded),
            ),
          ),
        ],
      ),
      if (_expanded)
        ReactiveValueListenableBuilder<_ManualKind>(
          formControlName: 'kind',
          builder: (context, control, _) =>
              _KindFields(kind: control.value ?? _ManualKind.totp),
        ),
    ],
  );
}

String _algorithmLabel(HashAlgorithm algorithm) => switch (algorithm) {
  HashAlgorithm.sha1 => 'SHA-1',
  HashAlgorithm.sha256 => 'SHA-256',
  HashAlgorithm.sha512 => 'SHA-512',
};

class _KindFields extends StatelessWidget {
  const _KindFields({required this.kind});
  final _ManualKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s3,
      children: [
        AppReactiveChoice<_ManualKind>(
          name: 'kind',
          label: l10n.accountType,
          helper: switch (kind) {
            _ManualKind.totp => l10n.kindTimeHint,
            _ManualKind.hotp => l10n.kindCounterHint,
            _ManualKind.steam => l10n.steamNotice,
          },
          builder: (value, onChanged) => AppSegmented<_ManualKind>(
            segments: [
              AppSegment(value: _ManualKind.totp, label: l10n.kindTime),
              AppSegment(value: _ManualKind.hotp, label: l10n.kindCounter),
              const AppSegment(value: _ManualKind.steam, label: 'Steam'),
            ],
            selected: kind,
            onChanged: (value) {
              final digits =
                  (ReactiveForm.of(context, listen: false)! as FormGroup)
                      .control('digits');
              // Counter codes have at most 8 digits.
              if (value == _ManualKind.hotp &&
                  (digits.value as int? ?? 6) > 8) {
                digits.updateValue(8);
              }
              onChanged(value);
            },
          ),
        ),
        if (kind != _ManualKind.steam) ...[
          AppReactiveChoice<HashAlgorithm>(
            name: 'algorithm',
            label: l10n.algorithmLabel,
            builder: (value, onChanged) => AppSegmented<HashAlgorithm>(
              segments: [
                for (final algorithm in HashAlgorithm.values)
                  AppSegment(
                    value: algorithm,
                    label: _algorithmLabel(algorithm),
                  ),
              ],
              selected: value ?? HashAlgorithm.sha1,
              onChanged: onChanged,
            ),
          ),
          AppReactiveChoice<int>(
            name: 'digits',
            label: l10n.digitsLabel,
            builder: (value, onChanged) => AppSegmented<int>(
              segments: [
                for (
                  var digits = 6;
                  digits <= (kind == _ManualKind.totp ? 10 : 8);
                  digits++
                )
                  AppSegment(value: digits, label: '$digits'),
              ],
              selected: value ?? 6,
              onChanged: onChanged,
            ),
          ),
        ],
        // Distinct keys: the period and counter fields share a type and a
        // position, so without them Flutter reuses one field and the counter
        // shows the stale period text ("30") while the saved value is 0.
        if (kind == _ManualKind.totp)
          AppReactiveField(
            key: const ValueKey('period'),
            fieldKey: const ValueKey('manual-period-field'),
            name: 'period',
            label: l10n.periodSeconds,
            hint: l10n.periodHint,
            keyboardType: TextInputType.number,
            inputFormatters: digitsOnly,
          ),
        if (kind == _ManualKind.hotp)
          AppReactiveField(
            key: const ValueKey('counter'),
            fieldKey: const ValueKey('manual-counter-field'),
            name: 'counter',
            label: l10n.initialCounter,
            hint: l10n.counterHint,
            keyboardType: TextInputType.number,
            inputFormatters: digitsOnly,
          ),
      ],
    );
  }
}
