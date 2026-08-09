import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_billing_app/core/usecase/usecase.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';
import 'package:pos_billing_app/domain/usecases/get_invoices.dart';

part 'invoice_event.dart';
part 'invoice_state.dart';

class InvoiceBloc extends Bloc<InvoiceEvent, InvoiceState> {
  final GetInvoices getInvoices;

  InvoiceBloc({required this.getInvoices}) : super(InvoiceState.initial()) {
    on<InvoicesLoadRequested>(_onLoadRequested);
  }

  Future<void> _onLoadRequested(
    InvoicesLoadRequested event,
    Emitter<InvoiceState> emit,
  ) async {
    emit(state.copyWith(status: InvoiceStatus.loading));
    final result = await getInvoices(const NoParams());
    result.match(
      (failure) => emit(state.copyWith(status: InvoiceStatus.failure, errorMessage: failure.message)),
      (invoices) => emit(state.copyWith(status: InvoiceStatus.loaded, invoices: invoices)),
    );
  }
}
