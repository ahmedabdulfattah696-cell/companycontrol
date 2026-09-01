import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:company_control/core/errors/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/sub_category.dart';
import '../../domain/entities/location.dart';
import '../../domain/entities/employee.dart';
import '../../domain/repositories/department_repository.dart';
import '../datasources/local_data_source.dart';
import '../datasources/remote_data_source.dart';
import '../models/location_model.dart';

class DepartmentRepositoryImpl implements DepartmentRepository {
  final DepartmentLocalDataSource localDataSource;
  final DepartmentRemoteDataSource remoteDataSource;

  DepartmentRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  // دالة مساعدة لجلب company_id محلياً داخل الـ Repository
  Future<String> _getCompanyId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('company_id') ?? '';
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    try {
      final remoteCategories = await remoteDataSource.getCategories();
      await localDataSource.cacheCategories(remoteCategories);
      return Right(remoteCategories);
    } catch (serverError) {
      try {
        final localCategories = await localDataSource.getCachedCategories();
        return Right(localCategories);
      } catch (cacheError) {
        return const Left(CacheFailure('فشل استرجاع الأقسام المخزنة'));
      }
    }
  }

  @override
  Future<Either<Failure, List<SubCategoryEntity>>> getSubCategories(String categoryId) async {
    try {
      final remoteSubCategories = await remoteDataSource.getSubCategories(categoryId);
      await localDataSource.cacheSubCategories(remoteSubCategories);
      return Right(remoteSubCategories);
    } catch (serverError) {
      try {
        final localSubCategories = await localDataSource.getCachedSubCategories(categoryId);
        return Right(localSubCategories);
      } catch (cacheError) {
        return const Left(CacheFailure('فشل استرجاع الأقسام الفرعية المخزنة'));
      }
    }
  }

  @override
  Future<Either<Failure, List<LocationEntity>>> getLocations(String subCategoryId) async {
    try {
      final remoteLocations = await remoteDataSource.getLocations(subCategoryId);
      await localDataSource.cacheLocations(remoteLocations);
      return Right(remoteLocations);
    } catch (serverError) {
      try {
        final localLocations = await localDataSource.getCachedLocations(subCategoryId);
        return Right(localLocations);
      } catch (cacheError) {
        return const Left(CacheFailure('فشل استرجاع المواقع المخزنة'));
      }
    }
  }

  @override
  Future<Either<Failure, List<EmployeeEntity>>> getEmployees(String subCategoryId) async {
    try {
      final remoteEmployees = await remoteDataSource.getEmployees(subCategoryId);
      await localDataSource.cacheEmployees(remoteEmployees);
      return Right(remoteEmployees);
    } catch (serverError) {
      try {
        final localEmployees = await localDataSource.getCachedEmployees(subCategoryId);
        return Right(localEmployees);
      } catch (cacheError) {
        return const Left(CacheFailure('فشل استرجاع الموظفين المخزنين'));
      }
    }
  }

  @override
  Future<Either<Failure, Unit>> addLocation(LocationEntity location) async {
    try {
      final companyId = await _getCompanyId();

      // تم تمرير companyId هنا لتجنب خطأ القيم الإلزامية المفقودة
      final model = LocationModel(
        id: location.id,
        companyId: companyId,
        subCategoryId: location.subCategoryId,
        name: location.name,
        latitude: location.latitude,
        longitude: location.longitude,
        imageUrl: location.imageUrl,
        isSynced: location.isSynced,
      );

      await remoteDataSource.addLocation(model);
      return const Right(unit);
    } catch (e) {
      return const Left(ServerFailure('فشل إضافة الموقع'));
    }
  }

  @override
  Future<Either<Failure, Unit>> syncUnsavedData() async {
    try {
      // منطق المزامنة المحلية مع السحابية
      return const Right(unit);
    } catch (e) {
      return const Left(ServerFailure('فشل مزامنة البيانات'));
    }
  }
}