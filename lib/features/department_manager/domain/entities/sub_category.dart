class SubCategoryEntity {
  final String id;
  final String companyId;
  final String categoryId; // مرجع للفئة الأساسية (Foreign Key)
  final String name;
  final String imageUrl; // صورة كـ Base64
  final int isSynced;

  const SubCategoryEntity({
    required this.id,
    required this.companyId,
    required this.categoryId,
    required this.name,
    this.imageUrl = '', // قيمة افتراضية
    this.isSynced = 1,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is SubCategoryEntity &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              companyId == other.companyId &&
              categoryId == other.categoryId &&
              name == other.name &&
              imageUrl == other.imageUrl && // تحديث للمقارنة
              isSynced == other.isSynced;

  @override
  int get hashCode =>
      id.hashCode ^
      companyId.hashCode ^
      categoryId.hashCode ^
      name.hashCode ^
      imageUrl.hashCode ^ // تحديث للـ hashCode
      isSynced.hashCode;
}