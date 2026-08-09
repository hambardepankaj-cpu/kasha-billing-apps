import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:pos_billing_app/core/di/injection_container.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';
import 'package:pos_billing_app/presentation/router/app_router.dart';
import 'package:pos_billing_app/services/printer_service.dart';

/// Shown right after a successful checkout: an on-screen preview of
/// the bill plus the Bluetooth print flow (permission -> pick paired
/// printer -> connect -> send ESC/POS bytes).
class ReceiptScreen extends StatefulWidget {
  final Invoice invoice;
  const ReceiptScreen({super.key, required this.invoice});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final PrinterService _printer = sl<PrinterService>();
  bool _busy = false;
  String? _status;

  Future<void> _printReceipt() async {
    setState(() {
      _busy = true;
      _status = 'Requesting Bluetooth permission...';
    });

    final permResult = await _printer.requestPermissions();
    final permOk = permResult.match((f) {
      setState(() => _status = f.message);
      return false;
    }, (_) => true);
    if (!permOk) {
      setState(() => _busy = false);
      return;
    }

    setState(() => _status = 'Looking for paired printers...');
    final devicesResult = await _printer.scanPairedPrinters();

    await devicesResult.match(
      (failure) async => setState(() => _status = failure.message),
      (devices) async {
        if (devices.isEmpty) {
          setState(() => _status = 'No paired Bluetooth printers found. Pair one in system Bluetooth settings first.');
          return;
        }
        if (!mounted) return;
        final chosen = await showDialog<BluetoothInfo>(
          context: context,
          builder: (dialogContext) => SimpleDialog(
            title: const Text('Choose printer'),
            children: devices
                .map((d) => SimpleDialogOption(
                      onPressed: () => Navigator.of(dialogContext).pop(d),
                      child: Text('${d.name}\n${d.macAdress}'),
                    ))
                .toList(),
          ),
        );
        if (chosen == null) return;

        setState(() => _status = 'Connecting to ${chosen.name}...');
        final connectResult = await _printer.connect(chosen.macAdress);
        await connectResult.match(
          (failure) async => setState(() => _status = failure.message),
          (_) async {
            setState(() => _status = 'Printing receipt...');
            final printResult = await _printer.printInvoice(widget.invoice);
            printResult.match(
              (failure) => setState(() => _status = failure.message),
              (_) => setState(() => _status = 'Receipt sent to printer.'),
            );
          },
        );
      },
    );

    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final invoice = widget.invoice;
    final currency = NumberFormat.currency(symbol: '\u20B9', decimalDigits: 2);
    final dateFmt = DateFormat('dd MMM yyyy, HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(invoice.invoiceNumber),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'New bill',
            icon: const Icon(Icons.home),
            onPressed: () => context.go(AppRoutes.home),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Sale complete', style: Theme.of(context).textTheme.headlineSmall),
                Text(dateFmt.format(invoice.createdAt)),
                const Divider(height: 32),
                ...invoice.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text('${item.product.name} x${item.quantity}')),
                          Text(currency.format(item.lineTotal)),
                        ],
                      ),
                    )),
                const Divider(height: 32),
                _summaryRow('Subtotal', currency.format(invoice.subtotal)),
                if (invoice.totalDiscount > 0)
                  _summaryRow('Discount', '-${currency.format(invoice.totalDiscount)}'),
                if (invoice.totalTax > 0) _summaryRow('Tax', currency.format(invoice.totalTax)),
                _summaryRow('Total', currency.format(invoice.grandTotal), bold: true),
                _summaryRow('Paid (${invoice.paymentMethod})', currency.format(invoice.amountPaid)),
                if (invoice.changeReturned > 0)
                  _summaryRow('Change', currency.format(invoice.changeReturned)),
                if (_status != null) ...[
                  const SizedBox(height: 16),
                  Text(_status!, style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: _busy ? null : _printReceipt,
                icon: _busy
                    ? const SizedBox(
                        height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.print),
                label: const Text('Print receipt'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
