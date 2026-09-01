import 'package:dartz/dartz.dart';
import 'package:company_control/core/errors/failures.dart';
import 'package:company_control/features/department_manager/domain/entities/location.dart';
import 'package:company_control/features/department_manager/domain/repositories/department_repository.dart';

class AddLocationUseCase {
  final DepartmentRepository repository;

  AddLocationUseCase(this.repository);

  Future<Either<Failure, Unit>> call(LocationEntity location) async {
    return await repository.addLocation(location);
  }
}