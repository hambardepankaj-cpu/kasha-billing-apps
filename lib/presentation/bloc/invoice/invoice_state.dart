part of 'invoice_bloc.dart';

enum InvoiceStatus { initial, loading, loaded, failure }

class InvoiceState extends Equatable {
  final List<Invoice> invoices;
  final InvoiceStatus status;
  final String? errorMessage;

  const InvoiceState({
    this.invoices = const [],
    this.status = InvoiceStatus.initial,
    this.errorMessage,
  });

  factory InvoiceState.initial() => const InvoiceState();

  double get totalRevenue => invoices.fold(0, (sum, i) => sum + i.grandTotal);

  InvoiceState copyWith({
    List<Invoice>? invoices,
    InvoiceStatus? status,
    String? errorMessage,
  }) {
    return InvoiceState(
      invoices: invoices ?? this.invoices,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [invoices, status, errorMessage];
}
