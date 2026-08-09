import 'package:equatable/equatable.dart';

/// Base class for all domain-level failures.
/// We use fpdart's Either<Failure, T> everywhere instead of throwing,
/// so every repository/usecase call site is forced to handle errors.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local storage error']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Item not found']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class InsufficientStockFailure extends Failure {
  const InsufficientStockFailure(super.message);
}

class PrinterFailure extends Failure {
  const PrinterFailure(super.message);
}

class EmptyCartFailure extends Failure {
  const EmptyCartFailure([super.message = 'Cart is empty']);
}
