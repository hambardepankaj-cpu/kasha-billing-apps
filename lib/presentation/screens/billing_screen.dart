import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pos_billing_app/core/di/injection_container.dart';
import 'package:pos_billing_app/domain/usecases/find_product_by_barcode.dart';
import 'package:pos_billing_app/presentation/bloc/cart/cart_bloc.dart';
import 'package:pos_billing_app/presentation/router/app_router.dart';
import 'package:pos_billing_app/presentation/widgets/cart_tile.dart';

/// The heart of the app: scan or pick products, watch the running
/// total, then checkout. CartBloc is resolved from the ancestor
/// MultiBlocProvider in main.dart (app-wide singleton) rather than
/// created here, so the bill persists if the cashier navigates away
/// and back.
class BillingScreen extends StatelessWidget {
  const BillingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _BillingView();
  }
}

class _BillingView extends StatefulWidget {
  const _BillingView();

  @override
  State<_BillingView> createState() => _BillingViewState();
}

class _BillingViewState extends State<_BillingView> {
  bool _lookingUp = false;

  Future<void> _scanAndAdd() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const _BillingScanScreen()),
    );
    if (code == null || code.isEmpty || !mounted) return;
    await _addByBarcode(code);
  }

  Future<void> _addByBarcode(String barcode) async {
    setState(() => _lookingUp = true);
    final result = await sl<FindProductByBarcode>()(FindProductByBarcodeParams(barcode));
    if (!mounted) return;
    setState(() => _lookingUp = false);

    result.match(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No product for barcode "$barcode"')),
        );
      },
      (product) {
        context.read<CartBloc>().add(CartItemAdded(product));
      },
    );
  }

  Future<void> _openCheckoutSheet(CartState cartState) async {
    final currency = NumberFormat.currency(symbol: '\u20B9', decimalDigits: 2);
    final amountCtrl = TextEditingController(text: cartState.grandTotal.toStringAsFixed(2));
    String paymentMethod = 'Cash';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: StatefulBuilder(
            builder: (sheetContext, setSheetState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Total due: ${currency.format(cartState.grandTotal)}',
                      style: Theme.of(sheetContext).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'Cash', label: Text('Cash')),
                      ButtonSegment(value: 'Card', label: Text('Card')),
                      ButtonSegment(value: 'UPI', label: Text('UPI')),
                    ],
                    selected: {paymentMethod},
                    onSelectionChanged: (s) => setSheetState(() => paymentMethod = s.first),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Amount received'),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      final paid = double.tryParse(amountCtrl.text.trim()) ?? 0;
                      Navigator.of(sheetContext).pop();
                      context.read<CartBloc>().add(CartCheckoutRequested(
                            paymentMethod: paymentMethod,
                            amountPaid: paid,
                          ));
                    },
                    child: const Text('Confirm & Generate Bill'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\u20B9', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Bill'),
        actions: [
          IconButton(
            tooltip: 'Clear cart',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () => context.read<CartBloc>().add(const CartCleared()),
          ),
        ],
      ),
      body: BlocConsumer<CartBloc, CartState>(
        listener: (context, state) {
          if (state.status == CartStatus.failure && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            context.read<CartBloc>().add(const CartStatusAcknowledged());
          } else if (state.status == CartStatus.checkoutSuccess && state.lastInvoice != null) {
            final invoice = state.lastInvoice!;
            context.read<CartBloc>().add(const CartStatusAcknowledged());
            context.push(AppRoutes.receipt, extra: invoice);
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: _lookingUp ? null : _scanAndAdd,
                  icon: _lookingUp
                      ? const SizedBox(
                          height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan barcode to add item'),
                ),
              ),
              Expanded(
                child: state.items.isEmpty
                    ? const Center(child: Text('Cart is empty. Scan a product to begin.'))
                    : ListView.separated(
                        itemCount: state.items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final item = state.items[i];
                          return CartTile(
                            item: item,
                            onQuantityChanged: (q) => context
                                .read<CartBloc>()
                                .add(CartItemQuantityChanged(item.product.id, q)),
                            onRemove: () => context
                                .read<CartBloc>()
                                .add(CartItemRemoved(item.product.id)),
                          );
                        },
                      ),
              ),
              _TotalsBar(state: state, currency: currency, onCheckout: () => _openCheckoutSheet(state)),
            ],
          );
        },
      ),
    );
  }
}

class _TotalsBar extends StatelessWidget {
  final CartState state;
  final NumberFormat currency;
  final VoidCallback onCheckout;

  const _TotalsBar({required this.state, required this.currency, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row(context, 'Subtotal', currency.format(state.subtotal)),
            if (state.totalTax > 0) _row(context, 'Tax', currency.format(state.totalTax)),
            _row(context, 'Total', currency.format(state.grandTotal), bold: true),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: state.items.isEmpty || state.status == CartStatus.processing
                    ? null
                    : onCheckout,
                child: state.status == CartStatus.processing
                    ? const SizedBox(
                        height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Checkout'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value, {bool bold = false}) {
    final style = bold
        ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}

class _BillingScanScreen extends StatefulWidget {
  const _BillingScanScreen();

  @override
  State<_BillingScanScreen> createState() => _BillingScanScreenState();
}

class _BillingScanScreenState extends State<_BillingScanScreen> {
  bool _handled = false;

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    final code = capture.barcodes.isNotEmpty ? capture.barcodes.first.rawValue : null;
    if (code == null || code.isEmpty) return;
    _handled = true;
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan product')),
      body: MobileScanner(onDetect: _onDetect),
    );
  }
}

