import 'package:fpdart/fpdart.dart';
import 'package:pos_billing_app/core/error/failure.dart';
import 'package:pos_billing_app/data/datasources/invoice_local_datasource.dart';
import 'package:pos_billing_app/data/models/invoice_model.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';
import 'package:pos_billing_app/domain/repositories/invoice_repository.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  final InvoiceLocalDataSource localDataSource;
  InvoiceRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, List<Invoice>>> getAllInvoices() async {
    try {
      final models = localDataSource.getAll();
      return right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(CacheFailure('Failed to load invoices: $e'));
    }
  }

  @override
  Future<Either<Failure, Invoice>> getInvoiceById(String id) async {
    try {
      final model = localDataSource.getById(id);
      if (model == null) {
        return left(const NotFoundFailure('Invoice not found'));
      }
      return right(model.toEntity());
    } catch (e) {
      return left(CacheFailure('Failed to load invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveInvoice(Invoice invoice) async {
    try {
      await localDataSource.put(InvoiceModel.fromEntity(invoice));
      return right(unit);
    } catch (e) {
      return left(CacheFailure('Failed to save invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> nextInvoiceNumber() async {
    try {
      // Simple offline-safe scheme: date prefix + running count for
      // that day, e.g. INV-20260809-0007. No server round-trip needed,
      // and it stays human-readable on a printed receipt.
      final now = DateTime.now();
      final datePart =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final countToday = localDataSource
          .getAll()
          .where((inv) =>
              inv.createdAt.year == now.year &&
              inv.createdAt.month == now.month &&
              inv.createdAt.day == now.day)
          .length;
      final seq = (countToday + 1).toString().padLeft(4, '0');
      return right('INV-$datePart-$seq');
    } catch (e) {
      return left(CacheFailure('Failed to generate invoice number: $e'));
    }
  }
}
