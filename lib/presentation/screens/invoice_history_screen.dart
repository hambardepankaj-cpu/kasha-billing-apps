import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pos_billing_app/core/di/injection_container.dart';
import 'package:pos_billing_app/presentation/bloc/invoice/invoice_bloc.dart';

class InvoiceHistoryScreen extends StatelessWidget {
  const InvoiceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<InvoiceBloc>()..add(const InvoicesLoadRequested()),
      child: const _InvoiceHistoryView(),
    );
  }
}

class _InvoiceHistoryView extends StatelessWidget {
  const _InvoiceHistoryView();

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\u20B9', decimalDigits: 2);
    final dateFmt = DateFormat('dd MMM, HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('Invoice History')),
      body: BlocBuilder<InvoiceBloc, InvoiceState>(
        builder: (context, state) {
          if (state.status == InvoiceStatus.loading || state.status == InvoiceStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == InvoiceStatus.failure) {
            return Center(child: Text(state.errorMessage ?? 'Something went wrong'));
          }
          if (state.invoices.isEmpty) {
            return const Center(child: Text('No sales yet.'));
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${state.invoices.length} bills', style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      'Total: ${currency.format(state.totalRevenue)}',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  itemCount: state.invoices.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final inv = state.invoices[i];
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.receipt)),
                      title: Text(inv.invoiceNumber),
                      subtitle: Text('${dateFmt.format(inv.createdAt)} \u00b7 ${inv.paymentMethod} \u00b7 ${inv.items.length} items'),
                      trailing: Text(
                        currency.format(inv.grandTotal),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
