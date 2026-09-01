import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category_model.dart';
import '../models/subcategory_model.dart';
import '../models/location_model.dart';
import '../models/employee_model.dart';

abstract class DepartmentRemoteDataSource {
  Future<List<CategoryModel>> getCategories();
  Future<List<SubCategoryModel>> getSubCategories(String categoryId);
  Future<List<LocationModel>> getLocations(String subCategoryId);
  Future<List<EmployeeModel>> getEmployees(String subCategoryId);

  Future<void> addCategory(CategoryModel category);
  Future<void> updateCategory(CategoryModel category);
  Future<void> deleteCategory(String categoryId);

  Future<void> addSubCategory(SubCategoryModel subCategory);
  Future<void> updateSubCategory(SubCategoryModel subCategory);
  Future<void> deleteSubCategory(String subCategoryId);

  Future<void> addLocation(LocationModel location);
  Future<void> updateLocation(LocationModel location);
  Future<void> deleteLocation(String locationId);

  Future<void> addEmployee(EmployeeModel employee);
  Future<void> updateEmployee(EmployeeModel employee);
  Future<void> deleteEmployee(String employeeId);
}

class DepartmentRemoteDataSourceImpl implements DepartmentRemoteDataSource {
  final FirebaseFirestore firestore;

  DepartmentRemoteDataSourceImpl({required this.firestore});

  // دالة مساعدة لجلب company_id للمستخدم الحالي
  Future<String> _getCompanyId() async {
    final prefs = await SharedPreferences.getInstance();
    final companyId = prefs.getString('company_id');
    if (companyId == null || companyId.isEmpty) {
      throw Exception('لم يتم العثور على معرف الشركة. الرجاء تسجيل الدخول مجدداً.');
    }
    return companyId;
  }

  // ==========================================
  // 1. الأقسام الرئيسية (Categories)
  // ==========================================
  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      final companyId = await _getCompanyId();
      final snapshot = await firestore
          .collection('companies')
          .doc(companyId)
          .collection('categories')
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return CategoryModel.fromMap(data);
      }).toList();
    } catch (e, s) {
      // سجّل الخطأ داخليًا ثم ارجع رسالة عامة لواجهة المستخدم
      // لا تكشف تفاصيل الاستثناء للمستخدم النهائي
      // طباعة للتشخيص أثناء التطوير
      // ignore: avoid_print
      print('getCategories error: $e\n$s');
      throw Exception('فشل جلب الأقسام الرئيسية. الرجاء المحاولة لاحقًا.');
    }
  }

  @override
  Future<void> addCategory(CategoryModel category) async {
    final companyId = await _getCompanyId();
    final data = category.toMap();
    data['created_at'] = FieldValue.serverTimestamp();
    await firestore.collection('companies').doc(companyId).collection('categories').add(data);
  }

  @override
  Future<void> updateCategory(CategoryModel category) async {
    final companyId = await _getCompanyId();
    await firestore.collection('companies').doc(companyId).collection('categories').doc(category.id).update(category.toMap());
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    final companyId = await _getCompanyId();
    await firestore.collection('companies').doc(companyId).collection('categories').doc(categoryId).delete();
  }

  // ==========================================
  // 2. الأقسام الفرعية (Sub Categories)
  // ==========================================
  @override
  Future<List<SubCategoryModel>> getSubCategories(String categoryId) async {
    try {
      final companyId = await _getCompanyId();
      final snapshot = await firestore
          .collection('companies')
          .doc(companyId)
          .collection('sub_categories')
          .where('category_id', isEqualTo: categoryId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return SubCategoryModel.fromMap(data);
      }).toList();
    } catch (e, s) {
      // سجل داخليًا ثم أعد رسالة عامة
      // ignore: avoid_print
      print('getSubCategories error: $e\n$s');
      throw Exception('فشل جلب الأقسام الفرعية. الرجاء المحاولة لاحقًا.');
    }
  }

  @override
  Future<void> addSubCategory(SubCategoryModel subCategory) async {
    final companyId = await _getCompanyId();
    final data = subCategory.toMap();
    data['created_at'] = FieldValue.serverTimestamp();
    await firestore.collection('companies').doc(companyId).collection('sub_categories').add(data);
  }

  @override
  Future<void> updateSubCategory(SubCategoryModel subCategory) async {
    final companyId = await _getCompanyId();
    await firestore.collection('companies').doc(companyId).collection('sub_categories').doc(subCategory.id).update(subCategory.toMap());
  }

  @override
  Future<void> deleteSubCategory(String subCategoryId) async {
    final companyId = await _getCompanyId();
    await firestore.collection('companies').doc(companyId).collection('sub_categories').doc(subCategoryId).delete();
  }

  // ==========================================
  // 3. المواقع (Locations)
  // ==========================================
  @override
  Future<List<LocationModel>> getLocations(String subCategoryId) async {
    try {
      final companyId = await _getCompanyId();
      final snapshot = await firestore
          .collection('companies')
          .doc(companyId)
          .collection('locations')
          .where('sub_category_id', isEqualTo: subCategoryId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return LocationModel.fromMap(data);
      }).toList();
    } catch (e, s) {
      // ignore: avoid_print
      print('getLocations error: $e\n$s');
      throw Exception('فشل جلب المواقع. الرجاء المحاولة لاحقًا.');
    }
  }

  @override
  Future<void> addLocation(LocationModel location) async {
    final companyId = await _getCompanyId();
    final data = location.toMap();
    data['created_at'] = FieldValue.serverTimestamp();
    await firestore.collection('companies').doc(companyId).collection('locations').add(data);
  }

  @override
  Future<void> updateLocation(LocationModel location) async {
    final companyId = await _getCompanyId();
    await firestore.collection('companies').doc(companyId).collection('locations').doc(location.id).update(location.toMap());
  }

  @override
  Future<void> deleteLocation(String locationId) async {
    final companyId = await _getCompanyId();
    await firestore.collection('companies').doc(companyId).collection('locations').doc(locationId).delete();
  }

  // ==========================================
  // 4. الموظفين (Employees)
  // ==========================================
  @override
  Future<List<EmployeeModel>> getEmployees(String subCategoryId) async {
    try {
      final companyId = await _getCompanyId();
      final snapshot = await firestore
          .collection('companies')
          .doc(companyId)
          .collection('employees')
          .where('sub_category_id', isEqualTo: subCategoryId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EmployeeModel.fromMap(data);
      }).toList();
    } catch (e, s) {
      // ignore: avoid_print
      print('getEmployees error: $e\n$s');
      throw Exception('فشل جلب الموظفين. الرجاء المحاولة لاحقًا.');
    }
  }

  @override
  Future<void> addEmployee(EmployeeModel employee) async {
    final companyId = await _getCompanyId();
    final data = employee.toMap();
    data['created_at'] = FieldValue.serverTimestamp();
    await firestore.collection('companies').doc(companyId).collection('employees').add(data);
  }

  @override
  Future<void> updateEmployee(EmployeeModel employee) async {
    final companyId = await _getCompanyId();
    await firestore.collection('companies').doc(companyId).collection('employees').doc(employee.id).update(employee.toMap());
  }

  @override
  Future<void> deleteEmployee(String employeeId) async {
    final companyId = await _getCompanyId();
    await firestore.collection('companies').doc(companyId).collection('employees').doc(employeeId).delete();
  }
}