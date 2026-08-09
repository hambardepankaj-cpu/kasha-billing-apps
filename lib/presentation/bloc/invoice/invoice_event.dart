part of 'invoice_bloc.dart';

abstract class InvoiceEvent extends Equatable {
  const InvoiceEvent();
  @override
  List<Object?> get props => [];
}

class InvoicesLoadRequested extends InvoiceEvent {
  const InvoicesLoadRequested();
}
