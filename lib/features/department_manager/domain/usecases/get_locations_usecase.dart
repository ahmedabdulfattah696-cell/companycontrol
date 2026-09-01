import 'package:dartz/dartz.dart';
import 'package:company_control/core/errors/failures.dart';
import 'package:company_control/features/department_manager/domain/entities/location.dart';
import 'package:company_control/features/department_manager/domain/repositories/department_repository.dart';

class GetLocationsUseCase {
  final DepartmentRepository repository;

  GetLocationsUseCase(this.repository);

  Future<Either<Failure, List<LocationEntity>>> call(String subCategoryId) async {
    return await repository.getLocations(subCategoryId);
  }
}