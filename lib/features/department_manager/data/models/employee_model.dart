import '../../domain/entities/employee.dart';

class EmployeeModel extends EmployeeEntity {
  const EmployeeModel({
    required super.id,
    required super.companyId,
    required super.name,
    required super.subCategoryId,
    super.locationId,
    required super.role,
    super.imageUrl,
    super.isSynced,
    super.salary,
    super.hiringDate,
    super.contractYears,
  });

  factory EmployeeModel.fromMap(Map<String, dynamic> map) {
    return EmployeeModel(
      id: map['id'] as String,
      companyId: map['company_id'] as String? ?? '',
      subCategoryId: map['sub_category_id'] as String? ?? '',
      locationId: map['location_id'] as String?,
      name: map['name'] as String? ?? '',
      role: map['role'] as String? ?? 'موظف عادي',
      imageUrl: map['image_url'] as String? ?? '',
      isSynced: map['is_synced'] ?? 1,
      salary: (map['salary'] as num?)?.toDouble() ?? 0.0,
      hiringDate: map['hiring_date'] as String? ?? '',
      contractYears: (map['contract_years'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'company_id': companyId,
      'sub_category_id': subCategoryId,
      'location_id': locationId,
      'name': name,
      'role': role,
      'image_url': imageUrl,
      'is_synced': isSynced,
      'salary': salary,
      'hiring_date': hiringDate,
      'contract_years': contractYears,
    };
  }
}