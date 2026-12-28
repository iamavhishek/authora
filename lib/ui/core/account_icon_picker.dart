import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/ui/core/account_service_icon.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/design/app_empty_state.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_search_field.dart';
import 'package:authora/ui/core/design/app_sheet.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/the_svg_icon_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Resolves to an icon name, '' for automatic, or null when closed.
Future<String?> showAccountIconPicker(BuildContext context) =>
    showAdaptivePopup<String>(
      context: context,
      maxWidth: 560,
      builder: (_) => const AccountIconPicker(),
    );

class AccountIconPicker extends StatefulWidget {
  const AccountIconPicker({super.key});

  @override
  State<AccountIconPicker> createState() => _AccountIconPickerState();
}

class _AccountIconPickerState extends State<AccountIconPicker> {
  String _query = '';
  static final _names = TheSvgIconCatalog.names;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = _query.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    final names = _names
        .where((name) => TheSvgIconCatalog.matches(name, query))
        .toList();
    return AppSheet(
      title: l10n.accountIcon,
      scrollable: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s2,
        children: [
          AppSearchField(
            hint: l10n.searchIcons,
            onChanged: (value) => setState(() => _query = value),
          ),
          if (query.isEmpty)
            AppGroup(
              children: [
                AppTile.action(
                  icon: LucideIcons.wandSparkles,
                  title: l10n.automaticIcon,
                  subtitle: l10n.automaticIconHint,
                  onTap: () => Navigator.of(context).pop(''),
                ),
              ],
            ),
          Expanded(
            child: names.isEmpty
                ? AppEmptyState(
                    icon: LucideIcons.searchX,
                    title: l10n.noIconsFound,
                    message: l10n.noIconsFoundHint,
                  )
                : GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 100,
                          mainAxisExtent: 88,
                          crossAxisSpacing: Space.s1,
                          mainAxisSpacing: Space.s1,
                        ),
                    itemCount: names.length,
                    itemBuilder: (context, index) {
                      final name = names[index];
                      return InkWell(
                        key: ValueKey('icon-choice-$name'),
                        onTap: () => Navigator.of(context).pop(name),
                        borderRadius: BorderRadius.circular(Radii.sm),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ConfiguredAccountServiceIcon(
                              issuer: name,
                              iconSlug: name,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              TheSvgIconCatalog.label(name),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
