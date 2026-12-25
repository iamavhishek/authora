import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/ui/core/bridged_reactive_form.dart';
import 'package:authora/ui/core/design/app_banner.dart';
import 'package:authora/ui/core/design/app_field.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_sheet.dart';
import 'package:authora/ui/core/design/app_submit_button.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';

/// Brings a counter-based account back in step with its service.
class CounterResyncSheet extends StatefulWidget {
  const CounterResyncSheet({
    super.key,
    required this.accountId,
    required this.currentCounter,
  });

  final String accountId;
  final int? currentCounter;

  @override
  State<CounterResyncSheet> createState() => _CounterResyncSheetState();
}

class _CounterResyncSheetState extends State<CounterResyncSheet> {
  late final FormGroup _form = FormGroup({
    'counter': FormControl<String>(
      // The next value is right most of the time.
      value: widget.currentCounter == null
          ? ''
          : '${widget.currentCounter! + 1}',
      validators: [Validators.required, Validators.pattern(r'^\d+$')],
    ),
  });
  bool _allowBackward = false;
  bool _submitted = false;

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _submit() {
    final counter = int.tryParse(
      (_form.control('counter').value as String? ?? '').trim(),
    );
    if (!_form.valid || counter == null) return;
    setState(() => _submitted = true);
    context.read<AuthenticatorMutationBloc>().add(
      AuthenticatorMutationEvent.updateHotpCounter(
        id: widget.accountId,
        counter: counter,
        allowBackward: _allowBackward,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<AuthenticatorMutationBloc, AuthenticatorMutationState>(
      listener: (context, state) {
        if (state.status != AuthenticatorMutationStatus.success) return;
        Navigator.of(context).pop();
        context.read<AuthenticatorQueryBloc>().add(
          const AuthenticatorQueryEvent.refresh(),
        );
      },
      builder: (context, state) => BridgedReactiveForm(
        formGroup: _form,
        child: AppSheet(
          title: l10n.resyncCounterTitle,
          action: ReactiveFormConsumer(
            builder: (context, form, _) => AppSubmitButton(
              label: l10n.save,
              busy: state.status == AuthenticatorMutationStatus.inProgress,
              onPressed: form.valid ? _submit : null,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.s2,
            children: [
              if (_submitted &&
                  state.status == AuthenticatorMutationStatus.failure)
                AppBanner(
                  tone: AppBannerTone.danger,
                  message: localizeMessage(l10n, state.message),
                ),
              AppReactiveField(
                name: 'counter',
                label: l10n.counterField,
                helper: widget.currentCounter == null
                    ? l10n.enterNextCounter
                    : l10n.currentCounterEnterHigher(widget.currentCounter!),
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              AppGroup(
                children: [
                  AppTile.toggle(
                    title: l10n.allowBackward,
                    value: _allowBackward,
                    onChanged: (value) =>
                        setState(() => _allowBackward = value),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
