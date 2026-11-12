import 'package:material_ui/material_ui.dart';

class SettingToggle extends StatelessWidget {
  const SettingToggle({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.onOpen,
  });
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) => Theme(
    data:
        ThemeData.from(
          colorScheme: Theme.of(context).colorScheme,
          textTheme: Theme.of(context).textTheme,
          useMaterial3: true,
        ).copyWith(
          switchTheme: Theme.of(context).switchTheme,
          listTileTheme: Theme.of(context).listTileTheme,
        ),
    child: onOpen != null
        ? ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            leading: SettingIcon(icon: icon, color: color),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ),
            onTap: onOpen,
            trailing: SizedBox(
              height: 44,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VerticalDivider(
                    width: 24,
                    thickness: 1,
                    indent: 8,
                    endIndent: 8,
                  ),
                  Semantics(
                    label: title,
                    child: Switch(value: value, onChanged: onChanged),
                  ),
                ],
              ),
            ),
          )
        : SwitchListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            secondary: SettingIcon(icon: icon, color: color),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ),
            value: value,
            onChanged: onChanged,
          ),
  );
}

class SettingIcon extends StatelessWidget {
  const SettingIcon({super.key, required this.icon, required this.color});
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: color, size: 20),
  );
}
