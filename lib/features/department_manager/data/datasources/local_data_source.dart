import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category_model.dart';
import '../models/subcategory_model.dart';
import '../models/location_model.dart';
import '../models/employee_model.dart';

abstract class DepartmentLocalDataSource {
  Future<List<CategoryModel>> getCachedCategories();
  Future<void> cacheCategories(List<CategoryModel> categories);

  Future<List<SubCategoryModel>> getCachedSubCategories(String categoryId);
  Future<void> cacheSubCategories(List<SubCategoryModel> subCategories);

  Future<List<LocationModel>> getCachedLocations(String subCategoryId);
  Future<void> cacheLocations(List<LocationModel> locations);

  Future<List<EmployeeModel>> getCachedEmployees(String subCategoryId);
  Future<void> cacheEmployees(List<EmployeeModel> employees);
}

class DepartmentLocalDataSourceImpl implements DepartmentLocalDataSource {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('company_control.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 6, // رفعنا الإصدار إلى 6 لتطبيق التعديلات الجديدة
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        company_id TEXT NOT NULL,
        name TEXT NOT NULL,
        image_url TEXT,
        is_synced INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE sub_categories (
        id TEXT PRIMARY KEY,
        company_id TEXT NOT NULL,
        category_id TEXT NOT NULL,
        name TEXT NOT NULL,
        image_url TEXT,
        is_synced INTEGER DEFAULT 1,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE locations (
        id TEXT PRIMARY KEY,
        company_id TEXT NOT NULL,
        sub_category_id TEXT NOT NULL,
        name TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        image_url TEXT,
        is_synced INTEGER DEFAULT 1,
        FOREIGN KEY (sub_category_id) REFERENCES sub_categories (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE employees (
        id TEXT PRIMARY KEY,
        company_id TEXT NOT NULL,
        sub_category_id TEXT NOT NULL,
        location_id TEXT,
        name TEXT NOT NULL,
        role TEXT NOT NULL,
        image_url TEXT,
        is_synced INTEGER DEFAULT 1,
        salary REAL DEFAULT 0.0,
        hiring_date TEXT DEFAULT '',
        contract_years INTEGER DEFAULT 0,
        FOREIGN KEY (sub_category_id) REFERENCES sub_categories (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<bool> _columnExists(Database db, String table, String column) async {
    final result = await db.rawQuery("PRAGMA table_info($table);");
    for (var row in result) {
      final name = row['name'] ?? row['0'];
      if (name == column) return true;
    }
    return false;
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // الإصلاح: التحقق إن كانت الأعمدة أو الجداول موجودة قبل محاولة إنشاءها/إضافتها
    if (oldVersion < 2) {
      if (!await _columnExists(db, 'categories', 'image_url')) {
        await db.execute("ALTER TABLE categories ADD COLUMN image_url TEXT DEFAULT ''");
      }
      if (!await _columnExists(db, 'sub_categories', 'image_url')) {
        await db.execute("ALTER TABLE sub_categories ADD COLUMN image_url TEXT DEFAULT ''");
      }
      if (!await _columnExists(db, 'locations', 'image_url')) {
        await db.execute("ALTER TABLE locations ADD COLUMN image_url TEXT DEFAULT ''");
      }
    }

    if (oldVersion < 3) {
      // أنشئ الجدول فقط إذا لم يكن موجودًا
      await db.execute('''
        CREATE TABLE IF NOT EXISTS employees (
          id TEXT PRIMARY KEY,
          company_id TEXT DEFAULT '',
          sub_category_id TEXT NOT NULL,
          name TEXT NOT NULL,
          role TEXT NOT NULL,
          image_url TEXT,
          is_synced INTEGER DEFAULT 1,
          location_id TEXT,
          salary REAL DEFAULT 0.0,
          hiring_date TEXT DEFAULT '',
          contract_years INTEGER DEFAULT 0
        )
      ''');
    }

    if (oldVersion < 4) {
      if (!await _columnExists(db, 'employees', 'location_id')) {
        await db.execute("ALTER TABLE employees ADD COLUMN location_id TEXT");
      }
    }

    if (oldVersion < 5) {
      if (!await _columnExists(db, 'employees', 'salary')) {
        await db.execute("ALTER TABLE employees ADD COLUMN salary REAL DEFAULT 0.0");
      }
      if (!await _columnExists(db, 'employees', 'hiring_date')) {
        await db.execute("ALTER TABLE employees ADD COLUMN hiring_date TEXT DEFAULT ''");
      }
      if (!await _columnExists(db, 'employees', 'contract_years')) {
        await db.execute("ALTER TABLE employees ADD COLUMN contract_years INTEGER DEFAULT 0");
      }
    }

    if (oldVersion < 6) {
      if (!await _columnExists(db, 'categories', 'company_id')) {
        await db.execute("ALTER TABLE categories ADD COLUMN company_id TEXT DEFAULT ''");
      }
      if (!await _columnExists(db, 'sub_categories', 'company_id')) {
        await db.execute("ALTER TABLE sub_categories ADD COLUMN company_id TEXT DEFAULT ''");
      }
      if (!await _columnExists(db, 'locations', 'company_id')) {
        await db.execute("ALTER TABLE locations ADD COLUMN company_id TEXT DEFAULT ''");
      }
      if (!await _columnExists(db, 'employees', 'company_id')) {
        await db.execute("ALTER TABLE employees ADD COLUMN company_id TEXT DEFAULT ''");
      }
    }
  }

  // Categories
  @override
  Future<List<CategoryModel>> getCachedCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  @override
  Future<void> cacheCategories(List<CategoryModel> categories) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('categories');
      for (var category in categories) {
        await txn.insert('categories', category.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  // Sub Categories
  @override
  Future<List<SubCategoryModel>> getCachedSubCategories(String categoryId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sub_categories',
      where: 'category_id = ?',
      whereArgs: [categoryId],
    );
    return maps.map((map) => SubCategoryModel.fromMap(map)).toList();
  }

  @override
  Future<void> cacheSubCategories(List<SubCategoryModel> subCategories) async {
    final db = await database;
    await db.transaction((txn) async {
      if (subCategories.isNotEmpty) {
        await txn.delete('sub_categories', where: 'category_id = ?', whereArgs: [subCategories.first.categoryId]);
      }
      for (var subCat in subCategories) {
        await txn.insert('sub_categories', subCat.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  // Locations
  @override
  Future<List<LocationModel>> getCachedLocations(String subCategoryId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'locations',
      where: 'sub_category_id = ?',
      whereArgs: [subCategoryId],
    );
    return maps.map((map) => LocationModel.fromMap(map)).toList();
  }

  @override
  Future<void> cacheLocations(List<LocationModel> locations) async {
    final db = await database;
    await db.transaction((txn) async {
      if (locations.isNotEmpty) {
        await txn.delete('locations', where: 'sub_category_id = ?', whereArgs: [locations.first.subCategoryId]);
      }
      for (var location in locations) {
        await txn.insert('locations', location.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  // Employees
  @override
  Future<List<EmployeeModel>> getCachedEmployees(String subCategoryId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'employees',
      where: 'sub_category_id = ?',
      whereArgs: [subCategoryId],
    );
    return maps.map((map) => EmployeeModel.fromMap(map)).toList();
  }

  @override
  Future<void> cacheEmployees(List<EmployeeModel> employees) async {
    final db = await database;
    await db.transaction((txn) async {
      if (employees.isNotEmpty) {
        await txn.delete('employees', where: 'sub_category_id = ?', whereArgs: [employees.first.subCategoryId]);
      }
      for (var employee in employees) {
        await txn.insert('employees', employee.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }
}