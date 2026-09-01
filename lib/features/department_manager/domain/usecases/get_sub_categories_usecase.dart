import 'package:dartz/dartz.dart';
import 'package:company_control/core/errors/failures.dart';
import 'package:company_control/features/department_manager/domain/entities/sub_category.dart';
import 'package:company_control/features/department_manager/domain/repositories/department_repository.dart';

class GetSubCategoriesUseCase {
  final DepartmentRepository repository;

  GetSubCategoriesUseCase(this.repository);

  Future<Either<Failure, List<SubCategoryEntity>>> call(String categoryId) async {
    return await repository.getSubCategories(categoryId);
  }
}