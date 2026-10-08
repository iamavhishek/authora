import 'package:auth_app/presentation/authenticator/bloc/query/account_details_query_bloc.dart';
import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/domain/models/account_summary.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_event.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_state.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:auth_app/ui/core/account_tag_picker.dart';
import 'package:auth_app/ui/core/adaptive_popup.dart';
import 'package:auth_app/ui/features/add_account/views/add_account_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr/qr.dart';

Future<void> showAccountEditor(
  BuildContext context,
  String id, {
  bool tagsOnly = false,
}) async {
  final l10n = context.l10n;
  final repository = context.read<AuthenticatorRepository>();
  final mutation = context.read<AuthenticatorMutationBloc>();
  final query = context.read<SecurityQueryBloc>();
  final tagQuery = context.read<TagQueryBloc>();
  final tagMutation = context.read<TagMutationBloc>();
  try {
    if (!tagsOnly && !query.state.showAccountName) {
      if (!await context.read<SecurityRepository>().authenticate()) return;
      if (!query.state.secretsAccessible) {
        await query.stream
            .firstWhere((state) => state.secretsAccessible)
            .timeout(const Duration(seconds: 5));
      }
    }
    if (!context.mounted) return;
    mutation.add(const AuthenticatorMutationEvent.reset());
    Widget editor(BuildContext overlayContext) => BlocProvider(
      create: (_) =>
          AccountDetailsQueryBloc(repository)..add(AccountDetailsRequested(id)),
      child: BlocBuilder<AccountDetailsQueryBloc, AccountDetailsQueryState>(
        builder: (context, state) {
          if (state.details case final details?) {
            if (tagsOnly) {
              return _AccountEditor(
                details: details.summary,
                tagsOnly: true,
                mutation: mutation,
                tagQuery: tagQuery,
                tagMutation: tagMutation,
              );
            }
            return MultiBlocProvider(
              providers: [
                BlocProvider.value(value: mutation),
                BlocProvider.value(value: tagQuery),
                BlocProvider.value(value: tagMutation),
              ],
              child: AddAccountSheet.edit(account: details),
            );
          }
          final body = SizedBox(
            height: tagsOnly ? 120 : null,
            child: Center(
              child: state.status == AccountDetailsStatus.failure
                  ? Text(context.l10n.accountDetailsFailed)
                  : const CircularProgressIndicator(),
            ),
          );
          return tagsOnly
              ? body
              : Scaffold(
                  appBar: AppBar(title: Text(context.l10n.editAccount)),
                  body: body,
                );
        },
      ),
    );
    if (tagsOnly) {
      await showAdaptivePopup<void>(
        context: context,
        contentPadding: EdgeInsets.zero,
        builder: editor,
      );
    } else {
      await Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: editor));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.accountDetailsFailed)));
    }
  }
}

Future<void> showAccountQr(BuildContext context, String id) async {
  final l10n = context.l10n;
  final security = context.read<SecurityRepository>();
  final query = context.read<SecurityQueryBloc>();
  final repository = context.read<AuthenticatorRepository>();
  try {
    if (!await security.canAuthenticate() || !await security.authenticate()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.qrAuthRequired)));
      }
      return;
    }
    if (!query.state.secretsAccessible) {
      await query.stream
          .firstWhere((state) => state.secretsAccessible)
          .timeout(const Duration(seconds: 5));
    }
    final uri = await repository.enrollmentUriFor(id);
    final image = QrImage(QrCode(payload: QrPayload.fromString(uri)));
    if (!context.mounted) return;
    await showAdaptivePopup<void>(
      context: context,
      contentPadding: EdgeInsets.zero,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.qrCodeAction,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Semantics(
                    label: l10n.qrCodeAction,
                    image: true,
                    child: CustomPaint(painter: AccountQrPainter(image)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.qrCodeDescription, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.accountDetailsFailed)));
    }
  }
}

class AccountQrPainter extends CustomPainter {
  AccountQrPainter(this.image);
  final QrImage image;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final cell = (size.shortestSide / (image.moduleCount + 8)).floorToDouble();
    final origin = Offset(
      (size.width - cell * image.moduleCount) / 2,
      (size.height - cell * image.moduleCount) / 2,
    );
    final paint = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var row = 0; row < image.moduleCount; row++) {
      for (var col = 0; col < image.moduleCount; col++) {
        if (image.isDark(row, col)) {
          canvas.drawRect(
            Rect.fromLTWH(
              origin.dx + col * cell,
              origin.dy + row * cell,
              cell,
              cell,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(AccountQrPainter oldDelegate) =>
      oldDelegate.image != image;
}

class _AccountEditor extends StatefulWidget {
  const _AccountEditor({
    required this.details,
    required this.tagsOnly,
    required this.mutation,
    required this.tagQuery,
    required this.tagMutation,
  });
  final AccountSummary details;
  final bool tagsOnly;
  final AuthenticatorMutationBloc mutation;
  final TagQueryBloc tagQuery;
  final TagMutationBloc tagMutation;
  @override
  State<_AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends State<_AccountEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _issuer;
  late final TextEditingController _label;
  late List<String> _tags;
  late final TextEditingController _notes;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _issuer = TextEditingController(text: widget.details.issuer);
    _label = TextEditingController(text: widget.details.label);
    _tags = List.of(widget.details.tags);
    _notes = TextEditingController(text: widget.details.notes);
  }

  @override
  void dispose() {
    _issuer.dispose();
    _label.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<TagMutationBloc, TagMutationState>(
      bloc: widget.tagMutation,
      listener: (context, state) {
        if (!_saving || !widget.tagsOnly) return;
        if (state.status == TagMutationStatus.success &&
            state.accountId == widget.details.id) {
          Navigator.pop(context);
        } else if (state.status == TagMutationStatus.failure) {
          setState(() {
            _saving = false;
            _error = l10n.tagSaveFailed;
          });
        }
      },
      child:
          BlocListener<AuthenticatorMutationBloc, AuthenticatorMutationState>(
            bloc: widget.mutation,
            listener: (context, state) {
              if (!_saving || widget.tagsOnly) return;
              if (state.status == AuthenticatorMutationStatus.success) {
                Navigator.pop(context);
              }
              if (state.status == AuthenticatorMutationStatus.failure) {
                setState(() {
                  _saving = false;
                  _error = localizeMessage(l10n, state.message);
                });
              }
            },
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  24,
                ),
                child: Form(
                  key: _form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.tagsOnly) ...[
                        Text(
                          l10n.addTagAction,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (!widget.tagsOnly) ...[
                        TextFormField(
                          controller: _issuer,
                          enabled: !_saving,
                          decoration: InputDecoration(
                            labelText: l10n.serviceLabel,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? l10n.enterServiceName
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _label,
                          enabled: !_saving,
                          decoration: InputDecoration(
                            labelText: l10n.accountNameLabel,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? l10n.enterAccountName
                              : null,
                        ),
                        const SizedBox(height: 12),
                      ],
                      AccountTagPicker(
                        value: _tags,
                        queryBloc: widget.tagQuery,
                        mutationBloc: widget.tagMutation,
                        onChanged: (tags) => setState(() => _tags = tags),
                        enabled: !_saving,
                      ),
                      if (!widget.tagsOnly) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notes,
                          enabled: !_saving,
                          minLines: 2,
                          maxLines: 4,
                          decoration: InputDecoration(
                            labelText: l10n.notesLabel,
                          ),
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _saving
                            ? null
                            : () {
                                if (!_form.currentState!.validate()) return;
                                setState(() {
                                  _saving = true;
                                  _error = null;
                                });
                                if (widget.tagsOnly) {
                                  widget.tagMutation.add(
                                    TagMutationEvent.assign(
                                      accountId: widget.details.id,
                                      tags: _tags,
                                    ),
                                  );
                                  return;
                                }
                                widget.mutation.add(
                                  AuthenticatorMutationEvent.updateDetails(
                                    id: widget.details.id,
                                    issuer: widget.tagsOnly
                                        ? null
                                        : _issuer.text,
                                    label: widget.tagsOnly ? null : _label.text,
                                    tags: _tags,
                                    notes: widget.tagsOnly ? null : _notes.text,
                                  ),
                                );
                              },
                        child: Text(l10n.save),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
