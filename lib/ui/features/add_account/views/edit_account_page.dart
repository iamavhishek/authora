import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/presentation/authenticator/bloc/query/account_details_query_bloc.dart';
import 'package:authora/ui/features/add_account/views/add_account_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Full-page account editor served by the `editAccount` route.
///
/// Loads its details through the route-scoped [AccountDetailsQueryBloc]
/// (wired in the router builder) and renders the shared
/// [AddAccountSheet.edit] form once they arrive.
class EditAccountPage extends StatelessWidget {
  const EditAccountPage({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AccountDetailsQueryBloc, AccountDetailsQueryState>(
      builder: (context, state) {
        final details = state.details;
        if (details != null) {
          return AddAccountSheet.edit(account: details);
        }
        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.editAccount)),
          body: Center(
            child: state.status == AccountDetailsStatus.failure
                ? Text(context.l10n.accountDetailsFailed)
                : const CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
