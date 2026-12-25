import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/router/route_names.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/domain/models/account_summary.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/authenticator/bloc/query/account_details_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_event.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_state.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/ui/core/account_tag_picker.dart';
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/design/app_banner.dart';
import 'package:authora/ui/core/design/app_sheet.dart';
import 'package:authora/ui/core/design/app_submit_button.dart';
import 'package:authora/ui/core/design/app_message.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:qr/qr.dart';

Future<void> showAccountEditor(
  BuildContext context,
  String id, {
  bool tagsOnly = false,
}) async {
  final l10n = context.l10n;
  final mutation = context.read<AuthenticatorMutationBloc>();
  final query = context.read<AuthBloc>();
  final tagQuery = context.read<TagQueryBloc>();
  final tagMutation = context.read<TagMutationBloc>();
  try {
    // Before the critical settings load, behave as if account names are
    // hidden so a name can never be revealed without the challenge.
    final security = context.read<SecurityQueryBloc>().state;
    if (!tagsOnly &&
        (security.status != SecurityQueryStatus.loaded ||
            !security.showAccountName)) {
      if (!await context.read<SecurityRepository>().authenticate()) return;
      if (!query.state.secretsAccessible) {
        await query.stream
            .firstWhere((state) => state.secretsAccessible)
            .timeout(const Duration(seconds: 5));
      }
    }
    if (!context.mounted) return;
    mutation.add(const AuthenticatorMutationEvent.reset());
    if (tagsOnly) {
      final repository = context.read<AuthenticatorRepository>();
      await showAdaptivePopup<void>(
        context: context,
        builder: (_) => BlocProvider(
          create: (_) =>
              AccountDetailsQueryBloc(repository)
                ..add(AccountDetailsRequested(id)),
          child: BlocBuilder<AccountDetailsQueryBloc, AccountDetailsQueryState>(
            builder: (context, state) {
              final details = state.details;
              if (details != null) {
                return _TagsSheet(
                  details: details.summary,
                  tagQuery: tagQuery,
                  tagMutation: tagMutation,
                );
              }
              return SizedBox(
                height: 120,
                child: Center(
                  child: state.status == AccountDetailsStatus.failure
                      ? Text(context.l10n.accountDetailsFailed)
                      : const CircularProgressIndicator(),
                ),
              );
            },
          ),
        ),
      );
      return;
    }
    if (!context.mounted) return;
    await context.pushNamed(
      RouteNames.editAccount,
      pathParameters: {'id': id},
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showMessage(l10n.accountDetailsFailed);
    }
  }
}

Future<void> showAccountQr(BuildContext context, String id) async {
  final l10n = context.l10n;
  final security = context.read<SecurityRepository>();
  final query = context.read<AuthBloc>();
  final repository = context.read<AuthenticatorRepository>();
  try {
    if (!await security.canAuthenticate() || !await security.authenticate()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showMessage(l10n.qrAuthRequired);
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
      builder: (_) => AppSheet(
        title: l10n.qrCodeAction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.s2,
          children: [
            Center(
              child: ConstrainedBox(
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
            ),
            AppBanner(message: l10n.qrCodeDescription),
          ],
        ),
      ),
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showMessage(l10n.accountDetailsFailed);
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

class _TagsSheet extends StatefulWidget {
  const _TagsSheet({
    required this.details,
    required this.tagQuery,
    required this.tagMutation,
  });
  final AccountSummary details;
  final TagQueryBloc tagQuery;
  final TagMutationBloc tagMutation;
  @override
  State<_TagsSheet> createState() => _TagsSheetState();
}

class _TagsSheetState extends State<_TagsSheet> {
  late List<String> _tags = List.of(widget.details.tags);
  bool _saving = false;
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<TagMutationBloc, TagMutationState>(
      bloc: widget.tagMutation,
      listener: (context, state) {
        if (!_saving) return;
        if (state.status == TagMutationStatus.success &&
            state.accountId == widget.details.id) {
          // Home is covered by this sheet, so it no longer reacts to
          // mutations: refresh the shared lists here.
          context.read<AuthenticatorQueryBloc>().add(
            const AuthenticatorQueryEvent.refresh(),
          );
          context.read<TagQueryBloc>().add(const TagQueryEvent.refresh());
          Navigator.of(context).pop();
        } else if (state.status == TagMutationStatus.failure) {
          setState(() {
            _saving = false;
            _failed = true;
          });
        }
      },
      child: AppSheet(
        title: l10n.addTagAction,
        subtitle: widget.details.issuer,
        canClose: !_saving,
        action: AppSubmitButton(
          label: l10n.save,
          busy: _saving,
          onPressed: () {
            setState(() {
              _saving = true;
              _failed = false;
            });
            widget.tagMutation.add(
              TagMutationEvent.assign(
                accountId: widget.details.id,
                tags: _tags,
              ),
            );
          },
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.s2,
          children: [
            if (_failed)
              AppBanner(
                tone: AppBannerTone.danger,
                message: l10n.tagSaveFailed,
              ),
            AccountTagPicker(
              value: _tags,
              queryBloc: widget.tagQuery,
              mutationBloc: widget.tagMutation,
              onChanged: (tags) => setState(() => _tags = tags),
              enabled: !_saving,
            ),
          ],
        ),
      ),
    );
  }
}
