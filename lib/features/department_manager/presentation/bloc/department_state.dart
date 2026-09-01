import 'package:equatable/equatable.dart';
import 'package:company_control/features/department_manager/domain/entities/category.dart';
import 'package:company_control/features/department_manager/domain/entities/location.dart';
import 'package:company_control/features/department_manager/domain/entities/sub_category.dart';
import 'package:company_control/features/department_manager/domain/entities/employee.dart'; // إضافة الموظف

abstract class DepartmentState extends Equatable {
  const DepartmentState();
  @override
  List<Object> get props => [];
}

class DepartmentInitial extends DepartmentState {}
class DepartmentLoading extends DepartmentState {}

class CategoriesLoaded extends DepartmentState {
  final List<CategoryEntity> categories;
  const CategoriesLoaded(this.categories);
  @override
  List<Object> get props => [categories];
}

class SubCategoriesLoaded extends DepartmentState {
  final List<SubCategoryEntity> subCategories;
  const SubCategoriesLoaded(this.subCategories);
  @override
  List<Object> get props => [subCategories];
}

class LocationsLoaded extends DepartmentState {
  final List<LocationEntity> locations;
  const LocationsLoaded(this.locations);
  @override
  List<Object> get props => [locations];
}

// إضافة حالة الموظفين
class EmployeesLoaded extends DepartmentState {
  final List<EmployeeEntity> employees;
  const EmployeesLoaded(this.employees);
  @override
  List<Object> get props => [employees];
}

class OperationSuccess extends DepartmentState {
  final String message;
  const OperationSuccess(this.message);
  @override
  List<Object> get props => [message];
}

class DepartmentError extends DepartmentState {
  final String message;
  const DepartmentError(this.message);
  @override
  List<Object> get props => [message];
}