import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/auth_code.dart';
import '../../add_account/views/add_account_sheet.dart';
import '../view_models/authenticator_view_model.dart';
import '../../security/view_models/security_view_model.dart';
import '../../security/views/security_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.securityViewModel,
  });
  final AuthenticatorViewModel viewModel;
  final SecurityViewModel securityViewModel;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Authly', style: TextStyle(fontWeight: FontWeight.w800)),
            Text(
              'Your codes stay on this device',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Security',
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: false,
              builder: (_) => SecuritySheet(viewModel: securityViewModel),
            ),
            icon: const Icon(Icons.shield_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: viewModel.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                child: Column(
                  children: [
                    TextField(
                      onChanged: viewModel.search,
                      decoration: const InputDecoration(
                        hintText: 'Search accounts',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: viewModel.codes.isEmpty
                          ? _EmptyState(onAdd: () => _showAdd(context))
                          : ListView.separated(
                              itemCount: viewModel.codes.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final item = viewModel.codes[index];
                                return _CodeCard(
                                  item: item,
                                  progress: viewModel.progress,
                                  seconds: viewModel.secondsRemaining,
                                  onDelete: () =>
                                      viewModel.remove(item.account.id),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAdd(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add account'),
      ),
    ),
  );
  void _showAdd(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => AddAccountSheet(viewModel: viewModel),
  );
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({
    required this.item,
    required this.progress,
    required this.seconds,
    required this.onDelete,
  });
  final AuthCode item;
  final double progress;
  final int seconds;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) {
    final code = item.code;
    final split =
        '${code.substring(0, code.length ~/ 2)} ${code.substring(code.length ~/ 2)}';
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: code));
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${item.account.issuer} code copied')),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(value: progress, strokeWidth: 4),
                    Text(
                      '$seconds',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.account.issuer,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      split,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      item.account.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<void>(
                itemBuilder: (_) => [
                  PopupMenuItem(
                    onTap: onDelete,
                    child: const Text('Delete account'),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: const Icon(Icons.password_rounded, size: 40),
          ),
          const SizedBox(height: 24),
          const Text(
            'No accounts yet',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Scan a QR code or enter a setup key\nto create rotating verification codes.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Add your first account'),
          ),
        ],
      ),
    ),
  );
}
