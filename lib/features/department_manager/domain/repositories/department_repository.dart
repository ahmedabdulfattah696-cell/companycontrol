import 'package:dartz/dartz.dart';
import 'package:company_control/core/errors/failures.dart';
import '../entities/category.dart';
import '../entities/location.dart';
import '../entities/sub_category.dart';
import '../entities/employee.dart'; // استيراد كيان الموظف الجديد

abstract class DepartmentRepository {
  Future<Either<Failure, List<CategoryEntity>>> getCategories();
  Future<Either<Failure, List<SubCategoryEntity>>> getSubCategories(String categoryId);
  Future<Either<Failure, List<LocationEntity>>> getLocations(String subCategoryId);

  // إضافة دالة جلب الموظفين للـ Interface
  Future<Either<Failure, List<EmployeeEntity>>> getEmployees(String subCategoryId);

  Future<Either<Failure, Unit>> addLocation(LocationEntity location);
  Future<Either<Failure, Unit>> syncUnsavedData();
}