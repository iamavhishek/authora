import 'package:authora/ui/features/settings/views/setting_toggle.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class OnlineIconsToggle extends StatelessWidget {
  const OnlineIconsToggle({
    super.key,
    required this.title,
    required this.description,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SettingToggle(
    key: const ValueKey('online-service-icons-toggle'),
    icon: LucideIcons.globe,
    color: Theme.of(context).colorScheme.primary,
    title: title,
    subtitle: description,
    value: enabled,
    onChanged: onChanged,
  );
}

@Preview(name: 'Online service icons', size: Size(360, 240))
Widget onlineIconsTogglePreview() {
  var enabled = false;
  return MaterialApp(
    home: Scaffold(
      body: StatefulBuilder(
        builder: (context, setState) => OnlineIconsToggle(
          title: 'Online service icons',
          description: 'Download logos from thesvg.org. This shares service names and your IP address. Off uses initials.',
          enabled: enabled,
          onChanged: (value) => setState(() => enabled = value),
        ),
      ),
    ),
  );
}
