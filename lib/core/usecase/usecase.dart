import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pos_billing_app/core/error/failure.dart';

/// Every usecase implements this contract: takes Params, returns
/// Either<Failure, ReturnType>. NoParams is used when a usecase
/// takes no arguments.
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();
  @override
  List<Object?> get props => [];
}
