import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class TransferFormatTile extends StatelessWidget {
  const TransferFormatTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppTile.navigation(
    icon: icon,
    title: title,
    subtitle: subtitle,
    enabled: onTap != null,
    onTap: onTap,
  );
}

@Preview(name: 'Export format · light', group: 'Transfer', size: Size(360, 180))
Widget transferFormatLightPreview() => MaterialApp(
  theme: AppTheme.light('emerald'),
  home: Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AppGroup(
          children: [
            TransferFormatTile(
              icon: LucideIcons.qrCode,
              title: 'HTML document',
              subtitle: 'Printable names, account info and rendered QR codes',
              onTap: () {},
            ),
          ],
        ),
      ),
    ),
  ),
);

@Preview(name: 'Export format · dark', group: 'Transfer', size: Size(360, 180))
Widget transferFormatDarkPreview() => MaterialApp(
  theme: AppTheme.dark('violet'),
  home: Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AppGroup(
          children: [
            TransferFormatTile(
              icon: LucideIcons.braces,
              title: 'JSON backup',
              subtitle: 'Restore accounts, tags, notes and token settings',
              onTap: () {},
            ),
          ],
        ),
      ),
    ),
  ),
);
