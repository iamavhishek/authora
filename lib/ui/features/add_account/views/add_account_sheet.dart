import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../home/view_models/authenticator_view_model.dart';

class AddAccountSheet extends StatefulWidget {
  const AddAccountSheet({super.key, required this.viewModel});
  final AuthenticatorViewModel viewModel;
  @override
  State<AddAccountSheet> createState() => _AddAccountSheetState();
}

class _AddAccountSheetState extends State<AddAccountSheet> {
  final _issuer = TextEditingController(),
      _label = TextEditingController(),
      _secret = TextEditingController();
  bool _manual = false, _captured = false;
  String? _error;
  @override
  void dispose() {
    _issuer.dispose();
    _label.dispose();
    _secret.dispose();
    super.dispose();
  }

  Future<void> _scan(BarcodeCapture capture) async {
    if (_captured) return;
    final value = capture.barcodes.firstOrNull?.rawValue;
    if (value == null) return;
    _captured = true;
    try {
      await widget.viewModel.addFromUri(value);
      if (mounted) Navigator.pop(context);
    } on FormatException catch (error) {
      setState(() {
        _error = error.message;
        _captured = false;
      });
    }
  }

  Future<void> _saveManual() async {
    try {
      await widget.viewModel.addManual(
        issuer: _issuer.text.trim(),
        label: _label.text.trim(),
        secret: _secret.text.replaceAll(' ', ''),
      );
      if (mounted) Navigator.pop(context);
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    } catch (_) {
      setState(() => _error = 'Check the setup key and try again.');
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      16,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 20,
    ),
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
        Row(
          children: [
            Expanded(
              child: Text(
                _manual ? 'Enter setup key' : 'Scan QR code',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_manual) ...[
          TextField(
            controller: _issuer,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Service (e.g. GitHub)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _label,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Account name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _secret,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Setup key'),
          ),
        ] else
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(height: 320, child: MobileScanner(onDetect: _scan)),
          ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 20),
        if (_manual)
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saveManual,
              child: const Text('Save account'),
            ),
          ),
        TextButton(
          onPressed: () => setState(() {
            _manual = !_manual;
            _error = null;
          }),
          child: Text(
            _manual ? 'Scan a QR code instead' : 'Enter a setup key instead',
          ),
        ),
      ],
    ),
  );
}
