import '../../domain/entities/location.dart';

class LocationModel extends LocationEntity {
  const LocationModel({
    required super.id,
    required super.companyId,
    required super.subCategoryId,
    required super.name,
    required super.latitude,
    required super.longitude,
    super.imageUrl, // اختياري
    super.isSynced,
  });

  factory LocationModel.fromMap(Map<String, dynamic> map) {
    return LocationModel(
      id: map['id'] as String,
      companyId: map['company_id'] as String? ?? '',
      subCategoryId: map['sub_category_id'] as String,
      name: map['name'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      // تأمين قراءة الـ null
      imageUrl: map['image_url'] as String? ?? '',
      isSynced: map['is_synced'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'company_id': companyId,
      'sub_category_id': subCategoryId,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      // يجب أن يتوافق مع مفتاح قاعدة البيانات
      'image_url': imageUrl,
      'is_synced': isSynced,
    };
  }
}