import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/ui/core/account_service_icon.dart';
import 'package:authora/ui/core/the_svg_icon_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.sizeOf(context).height * .75,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.accountIcon,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.pop(),
                    tooltip: l10n.closeAction,
                    icon: const Icon(LucideIcons.x),
                  ),
                ],
              ),
              TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: l10n.searchIcons,
                  prefixIcon: const Icon(LucideIcons.search),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => context.pop(''),
                  child: Text(l10n.automaticIcon),
                ),
              ),
              Flexible(
                child: names.isEmpty
                    ? Center(child: Text(l10n.noIconsFound))
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 100,
                              mainAxisExtent: 88,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                        itemCount: names.length,
                        itemBuilder: (context, index) {
                          final name = names[index];
                          return InkWell(
                            key: ValueKey('icon-choice-$name'),
                            onTap: () => context.pop(name),
                            borderRadius: BorderRadius.circular(12),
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
        ),
      ),
    );
  }
}
