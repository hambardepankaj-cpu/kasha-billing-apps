import 'package:flutter/material.dart';
import 'package:pos_billing_app/core/di/injection_container.dart';
import 'package:pos_billing_app/data/datasources/settings_local_datasource.dart';

/// Lets the cashier edit the shop details that appear on printed
/// receipts (name, address, phone, footer note). Reads/writes
/// straight through SettingsLocalDataSource — no BLoC needed for a
/// single small form with no derived state.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _settings = sl<SettingsLocalDataSource>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _footerCtrl;

  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: _settings.shopName);
    _addressCtrl = TextEditingController(text: _settings.shopAddress ?? '');
    _phoneCtrl = TextEditingController(text: _settings.shopPhone ?? '');
    _footerCtrl = TextEditingController(text: _settings.footerNote);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await _settings.save(
      shopName: _nameCtrl.text.trim(),
      shopAddress: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      shopPhone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      footerNote: _footerCtrl.text.trim().isEmpty
          ? 'Thank you for shopping with us!'
          : _footerCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Shop details saved — used on the next receipt')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shop Settings')),
      body: Form(
        key: _formKey,
        onChanged: () => setState(() => _saved = false),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'These details print at the top of every receipt.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Shop name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressCtrl,
              decoration: const InputDecoration(labelText: 'Address (optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(labelText: 'Phone (optional)'),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _footerCtrl,
              decoration: const InputDecoration(labelText: 'Receipt footer note'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saved ? null : _save,
              child: Text(_saved ? 'Saved' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
