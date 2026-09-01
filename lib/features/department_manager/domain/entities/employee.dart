import 'package:equatable/equatable.dart';

class EmployeeEntity extends Equatable {
  final String id;
  final String companyId;
  final String name;
  final String subCategoryId;
  final String? locationId;
  final String role;
  final String imageUrl;
  final int isSynced;
  // بيانات إضافية
  final double salary;
  final String hiringDate;
  final int contractYears;

  const EmployeeEntity({
    required this.id,
    required this.companyId,
    required this.name,
    required this.subCategoryId,
    this.locationId,
    required this.role,
    this.imageUrl = '',
    this.isSynced = 1,
    this.salary = 0.0,
    this.hiringDate = '',
    this.contractYears = 0,
  });

  @override
  List<Object?> get props => [
    id, companyId, name, subCategoryId, locationId, role,
    imageUrl, isSynced, salary, hiringDate, contractYears
  ];
}