import 'package:dartz/dartz.dart';
import 'package:company_control/core/errors/failures.dart';
import 'package:company_control/features/department_manager/domain/entities/category.dart';
import 'package:company_control/features/department_manager/domain/repositories/department_repository.dart';

class GetCategoriesUseCase {
  final DepartmentRepository repository;

  GetCategoriesUseCase(this.repository);

  // نستخدم دالة call لكي نستطيع استدعاء الكلاس وكأنه دالة مباشرة
  Future<Either<Failure, List<CategoryEntity>>> call() async {
    return await repository.getCategories();
  }
}