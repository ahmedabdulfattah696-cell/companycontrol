class LocationEntity {
  final String id;
  final String companyId;
  final String subCategoryId; // مرجع للقسم الفرعي
  final String name;
  final double latitude;
  final double longitude;
  final String imageUrl; // صورة كـ Base64
  final int isSynced;

  const LocationEntity({
    required this.id,
    required this.companyId,
    required this.subCategoryId,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.imageUrl = '', // قيمة افتراضية
    this.isSynced = 1,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is LocationEntity &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              companyId == other.companyId &&
              subCategoryId == other.subCategoryId &&
              name == other.name &&
              latitude == other.latitude &&
              longitude == other.longitude &&
              imageUrl == other.imageUrl && // تحديث للمقارنة
              isSynced == other.isSynced;

  @override
  int get hashCode =>
      id.hashCode ^
      companyId.hashCode ^
      subCategoryId.hashCode ^
      name.hashCode ^
      latitude.hashCode ^
      longitude.hashCode ^
      imageUrl.hashCode ^ // تحديث للـ hashCode
      isSynced.hashCode;
}