import '../../domain/entities/sub_category.dart';

class SubCategoryModel extends SubCategoryEntity {
  const SubCategoryModel({
    required super.id,
    required super.companyId,
    required super.categoryId,
    required super.name,
    super.imageUrl, // اختياري
    super.isSynced,
  });

  factory SubCategoryModel.fromMap(Map<String, dynamic> map) {
    return SubCategoryModel(
      id: map['id'] as String,
      companyId: map['company_id'] as String? ?? '',
      categoryId: map['category_id'] as String,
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
      'category_id': categoryId,
      'name': name,
      // يجب أن يتوافق مع مفتاح قاعدة البيانات
      'image_url': imageUrl,
      'is_synced': isSynced,
    };
  }
}