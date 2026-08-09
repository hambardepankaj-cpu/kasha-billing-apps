import 'package:fpdart/fpdart.dart';
import 'package:pos_billing_app/core/error/failure.dart';
import 'package:pos_billing_app/core/usecase/usecase.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';
import 'package:pos_billing_app/domain/repositories/invoice_repository.dart';

class GetInvoices implements UseCase<List<Invoice>, NoParams> {
  final InvoiceRepository repository;
  GetInvoices(this.repository);

  @override
  Future<Either<Failure, List<Invoice>>> call(NoParams params) {
    return repository.getAllInvoices();
  }
}
