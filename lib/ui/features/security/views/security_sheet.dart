import 'package:flutter/material.dart';

import '../view_models/security_view_model.dart';

class SecuritySheet extends StatelessWidget {
  const SecuritySheet({super.key, required this.viewModel});
  final SecurityViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Icon(Icons.security_rounded),
              SizedBox(width: 12),
              Text(
                'Security',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Require device authentication'),
            subtitle: const Text('Lock when Authly leaves the foreground'),
            secondary: const Icon(Icons.fingerprint_rounded),
            value: viewModel.appLockEnabled,
            onChanged: (enabled) async {
              final changed = await viewModel.setAppLockEnabled(enabled);
              if (!changed || !context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    enabled ? 'App lock enabled' : 'App lock disabled',
                  ),
                ),
              );
            },
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.screenshot_monitor_rounded),
            title: Text('Screen privacy'),
            subtitle: Text('Blocks Android captures and hides app previews'),
            trailing: Icon(Icons.check_circle_rounded, color: Colors.green),
          ),
          if (viewModel.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                viewModel.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    ),
  );
}
