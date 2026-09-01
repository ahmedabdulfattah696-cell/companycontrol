class CategoryEntity {
  final String id;
  final String companyId;
  final String name;
  final String imageUrl; // صورة كـ Base64
  final int isSynced;

  const CategoryEntity({
    required this.id,
    required this.companyId,
    required this.name,
    this.imageUrl = '', // قيمة افتراضية
    this.isSynced = 1,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is CategoryEntity &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              companyId == other.companyId &&
              name == other.name &&
              imageUrl == other.imageUrl && // تحديث للمقارنة
              isSynced == other.isSynced;

  @override
  int get hashCode =>
      id.hashCode ^
      companyId.hashCode ^
      name.hashCode ^
      imageUrl.hashCode ^ // تحديث للـ hashCode
      isSynced.hashCode;
}