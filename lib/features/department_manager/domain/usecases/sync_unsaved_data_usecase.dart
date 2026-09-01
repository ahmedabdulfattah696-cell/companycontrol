import 'package:dartz/dartz.dart';
import 'package:company_control/core/errors/failures.dart';
import 'package:company_control/features/department_manager/domain/repositories/department_repository.dart';

class SyncUnsavedDataUseCase {
  final DepartmentRepository repository;

  SyncUnsavedDataUseCase(this.repository);

  Future<Either<Failure, Unit>> call() async {
    return await repository.syncUnsavedData();
  }
}