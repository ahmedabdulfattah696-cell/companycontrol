import 'package:equatable/equatable.dart';
import 'package:company_control/features/department_manager/domain/entities/location.dart';

abstract class DepartmentEvent extends Equatable {
  const DepartmentEvent();
  @override
  List<Object> get props => [];
}

class GetCategoriesEvent extends DepartmentEvent {}

class GetSubCategoriesEvent extends DepartmentEvent {
  final String categoryId;
  const GetSubCategoriesEvent(this.categoryId);
  @override
  List<Object> get props => [categoryId];
}

class GetLocationsEvent extends DepartmentEvent {
  final String subCategoryId;
  const GetLocationsEvent(this.subCategoryId);
  @override
  List<Object> get props => [subCategoryId];
}

// إضافة حدث الموظفين
class GetEmployeesEvent extends DepartmentEvent {
  final String subCategoryId;
  const GetEmployeesEvent(this.subCategoryId);
  @override
  List<Object> get props => [subCategoryId];
}

class AddLocationEvent extends DepartmentEvent {
  final LocationEntity location;
  const AddLocationEvent(this.location);
  @override
  List<Object> get props => [location];
}

class SyncDataEvent extends DepartmentEvent {}