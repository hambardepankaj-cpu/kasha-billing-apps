import 'package:fpdart/fpdart.dart';
import 'package:pos_billing_app/core/error/failure.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';

abstract class InvoiceRepository {
  Future<Either<Failure, List<Invoice>>> getAllInvoices();
  Future<Either<Failure, Invoice>> getInvoiceById(String id);
  Future<Either<Failure, Unit>> saveInvoice(Invoice invoice);
  Future<Either<Failure, String>> nextInvoiceNumber();
}
