import '../../domain/entities/category.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.companyId,
    required super.name,
    super.imageUrl, // اختياري
    super.isSynced,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      companyId: map['company_id'] as String? ?? '',
      name: map['name'] as String,
      // تأمين قراءة الـ null
      imageUrl: map['image_url'] as String? ?? '',
      isSynced: map['is_synced'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'company_id': companyId,
      'name': name,
      // يجب أن يتوافق مع مفتاح قاعدة البيانات
      'image_url': imageUrl,
      'is_synced': isSynced,
    };
  }
}