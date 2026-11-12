import 'package:authora/ui/core/app_theme.dart';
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
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    leading: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Theme.of(context).colorScheme.primary),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        subtitle,
        style: TextStyle(
          height: 1.4,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
    trailing: const Icon(LucideIcons.chevronRight, size: 18),
    onTap: onTap,
    enabled: onTap != null,
  );
}

@Preview(name: 'Export format · light', group: 'Transfer', size: Size(360, 180))
Widget transferFormatLightPreview() => MaterialApp(
  theme: AppTheme.light('emerald'),
  home: Scaffold(
    body: Center(
      child: Card(
        child: TransferFormatTile(
          icon: LucideIcons.qrCode,
          title: 'HTML document',
          subtitle: 'Printable names, account info and rendered QR codes',
          onTap: () {},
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
      child: Card(
        child: TransferFormatTile(
          icon: LucideIcons.braces,
          title: 'JSON backup',
          subtitle: 'Restore accounts, tags, notes and token settings',
          onTap: () {},
        ),
      ),
    ),
  ),
);
