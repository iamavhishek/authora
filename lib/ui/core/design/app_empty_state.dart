import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/core/design/app_status_view.dart';
import 'package:material_ui/material_ui.dart';

/// Says why a list is empty and, when there is one, offers the way out.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => AppStatusView(
    leading: Icon(
      icon,
      size: Sizes.iconLg,
      color: context.colors.textSecondary,
    ),
    title: title,
    message: message,
    children: [
      if (action case final action?) Center(child: action),
    ],
  );
}
