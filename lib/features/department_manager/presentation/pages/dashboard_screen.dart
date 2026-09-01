import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:company_control/l10n/app_localizations.dart';

import 'map_picker_screen.dart';
import 'login_screen.dart';
import '../../../../core/bloc_core/language/language_bloc.dart';
import '../../../../core/bloc_core/language/language_event.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ImagePicker _picker = ImagePicker();

  final _catNameCtrl = TextEditingController();
  final _subNameCtrl = TextEditingController();
  final _locNameCtrl = TextEditingController();
  final _locLatCtrl = TextEditingController();
  final _locLngCtrl = TextEditingController();
  final _empNameCtrl = TextEditingController();
  final _empSalaryCtrl = TextEditingController();
  final _empHiringDateCtrl = TextEditingController();
  final _empContractYearsCtrl = TextEditingController();

  String? _selectedCategoryId;
  String? _selectedSubCategoryId;
  String? _selectedLocationSubId;
  String? _selectedEmpSubId;
  String? _selectedEmpLocationId;
  String? _selectedEmpRole;
  String? _editingCategoryId, _editingSubCategoryId, _editingLocationId, _editingEmployeeId;
  File? _pickedImageFile;
  String? _existingBase64Image;
  bool _isLoading = false;
  String? _companyId;

  // 🌟 متغيرات محرر Excel الداخلي
  final List<List<TextEditingController>> _excelGrid = [];

  // Warm theme color constant
  static const Color _warmPrimary = Color(0xFFD84315);

  @override
  void initState() {
    super.initState();
    _loadCompanyId();
    _addGridRow();
  }

  Future<void> _loadCompanyId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _companyId = prefs.getString('company_id');
    });
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('company_id');
    await prefs.remove('is_admin_unlocked');

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
    );
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 25);
    if (pickedFile != null) {
      setState(() {
        _pickedImageFile = File(pickedFile.path);
      });
    }
  }

  Future<String> _getBase64() async {
    if (_pickedImageFile == null) return _existingBase64Image ?? '';
    List<int> bytes = await _pickedImageFile!.readAsBytes();
    return base64Encode(bytes);
  }

  void _clearForm() {
    setState(() {
      _catNameCtrl.clear(); _subNameCtrl.clear(); _locNameCtrl.clear();
      _locLatCtrl.clear(); _locLngCtrl.clear();
      _empNameCtrl.clear(); _empSalaryCtrl.clear();
      _empHiringDateCtrl.clear(); _empContractYearsCtrl.clear();
      _pickedImageFile = null; _existingBase64Image = null;
      _editingCategoryId = null; _editingSubCategoryId = null;
      _editingLocationId = null; _editingEmployeeId = null;
    });
  }

  void _showMsg(String text, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text, style: const TextStyle(fontFamily: 'Cairo')),
      backgroundColor: success ? Colors.teal : Colors.redAccent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  Future<void> _saveData(String collection, Map<String, dynamic> data, String? editId, AppLocalizations l10n) async {
    if (_companyId == null) {
      _showMsg(l10n.errorCompanyNotFound, false);
      return;
    }

    setState(() => _isLoading = true);
    try {
      String img = await _getBase64();
      data['image_url'] = img;
      data['is_synced'] = 1;
      data['company_id'] = _companyId;

      final collectionRef = FirebaseFirestore.instance.collection('companies').doc(_companyId).collection(collection);

      if (editId == null) {
        data['created_at'] = FieldValue.serverTimestamp();
        await collectionRef.add(data);
        _showMsg(l10n.addSuccess, true);
      } else {
        await collectionRef.doc(editId).update(data);
        _showMsg(l10n.editSuccess, true);
      }
      _clearForm();
    } catch (e) {
      _showMsg('${l10n.errorOccurred}$e', false);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 🌟 دوال محرر Excel الداخلي
  void _addGridRow() {
    setState(() {
      _excelGrid.add([
        TextEditingController(), // الاسم
        TextEditingController(), // الوظيفة
        TextEditingController(), // الراتب
        TextEditingController(), // تاريخ التعيين
        TextEditingController(), // مدة العقد
      ]);
    });
  }

  Future<void> _loadExcelToGrid() async {
    try {
      // تم التعديل لتتوافق مع الإصدار الحالي
      dynamic result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null) {
        var bytes = File(result.files.single.path!).readAsBytesSync();
        var excel = Excel.decodeBytes(bytes);

        setState(() {
          _excelGrid.clear();
          for (var table in excel.tables.keys) {
            var rows = excel.tables[table]?.rows ?? [];
            for (int i = 1; i < rows.length; i++) {
              var row = rows[i];
              if (row.isEmpty) continue;

              _excelGrid.add([
                TextEditingController(text: row.length > 0 ? row[0]?.value?.toString() ?? '' : ''),
                TextEditingController(text: row.length > 1 ? row[1]?.value?.toString() ?? '' : ''),
                TextEditingController(text: row.length > 2 ? row[2]?.value?.toString() ?? '' : ''),
                TextEditingController(text: row.length > 3 ? row[3]?.value?.toString() ?? '' : ''),
                TextEditingController(text: row.length > 4 ? row[4]?.value?.toString() ?? '' : ''),
              ]);
            }
          }
          if (_excelGrid.isEmpty) _addGridRow();
        });
        _showMsg('تم استيراد البيانات للشبكة بنجاح', true);
      }
    } catch (e) {
      _showMsg('حدث خطأ أثناء قراءة الملف: $e', false);
    }
  }

  Future<void> _saveGridToExcel() async {
    try {
      var excel = Excel.createExcel();
      Sheet sheetObject = excel['Sheet1'];

      // إزالة كلمة const لتجنب خطأ المترجم
      sheetObject.appendRow([
        TextCellValue('الاسم'),
        TextCellValue('الوظيفة'),
        TextCellValue('الراتب'),
        TextCellValue('تاريخ التعيين'),
        TextCellValue('مدة العقد')
      ]);

      // إضافة البيانات
      for (var row in _excelGrid) {
        sheetObject.appendRow([
          TextCellValue(row[0].text),
          TextCellValue(row[1].text),
          TextCellValue(row[2].text),
          TextCellValue(row[3].text),
          TextCellValue(row[4].text),
        ]);
      }

      String outputFile;

      // التخلي عن FilePicker.platform.saveFile واستخدام مسار مباشر لتفادي المشكلة
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        outputFile = 'company_data_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      } else {
        outputFile = '/storage/emulated/0/Download/company_data_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      }

      var fileBytes = excel.save();
      File(outputFile)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes!);
      _showMsg('تم حفظ الملف بنجاح في: $outputFile', true);

    } catch (e) {
      _showMsg('حدث خطأ أثناء الحفظ: $e', false);
    }
  }

  Future<void> _pushGridToDatabase(AppLocalizations l10n) async {
    if (_companyId == null) {
      _showMsg(l10n.errorCompanyNotFound, false);
      return;
    }
    if (_selectedEmpSubId == null) {
      _showMsg(l10n.pleaseSelectSubCategory, false);
      return;
    }

    setState(() => _isLoading = true);
    try {
      var batch = FirebaseFirestore.instance.batch();
      final collectionRef = FirebaseFirestore.instance.collection('companies').doc(_companyId).collection('employees');
      int count = 0;

      for (var row in _excelGrid) {
        final name = row[0].text.trim();
        final role = row[1].text.trim();
        if (name.isEmpty && role.isEmpty) continue;

        Map<String, dynamic> employeeData = {
          'company_id': _companyId,
          'sub_category_id': _selectedEmpSubId,
          'location_id': _selectedEmpLocationId ?? '',
          'name': name.isEmpty ? 'بدون اسم' : name,
          'role': role.isEmpty ? l10n.employee : role,
          'salary': double.tryParse(row[2].text.trim()) ?? 0.0,
          'hiring_date': row[3].text.trim(),
          'contract_years': int.tryParse(row[4].text.trim()) ?? 0,
          'image_url': '',
          'is_synced': 1,
          'created_at': FieldValue.serverTimestamp(),
        };

        batch.set(collectionRef.doc(), employeeData);
        count++;
      }

      if (count > 0) {
        await batch.commit();
        _showMsg('تم إضافة $count موظف بنجاح!', true);
        setState(() {
          _excelGrid.clear();
          _addGridRow();
        });
      } else {
        _showMsg('الشبكة فارغة، لا يوجد بيانات للإضافة', false);
      }
    } catch (e) {
      _showMsg('${l10n.errorOccurred}$e', false);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _importEmployeesFromExcel(AppLocalizations l10n) async {
    if (_companyId == null) {
      _showMsg(l10n.errorCompanyNotFound, false);
      return;
    }

    try {
      // تم التعديل لتتوافق مع الإصدار الحالي
      dynamic result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null) {
        setState(() => _isLoading = true);
        var bytes = File(result.files.single.path!).readAsBytesSync();
        var excel = Excel.decodeBytes(bytes);
        var batch = FirebaseFirestore.instance.batch();
        int count = 0;
        final collectionRef = FirebaseFirestore.instance.collection('companies').doc(_companyId).collection('employees');

        for (var table in excel.tables.keys) {
          var rows = excel.tables[table]?.rows ?? [];
          if (rows.length <= 1) continue;

          var headerRow = rows[0];

          Map<String, int> columnMap = {};

          for (int c = 0; c < headerRow.length; c++) {
            String headerText = headerRow[c]?.value?.toString().trim().toLowerCase() ?? '';

            if (headerText.contains('اسم') || headerText.contains('name')) {
              columnMap['name'] = c;
            } else if (headerText.contains('مسمى') || headerText.contains('وظي') || headerText.contains('role') || headerText.contains('title')) {
              columnMap['role'] = c;
            } else if (headerText.contains('راتب') || headerText.contains('salary')) {
              columnMap['salary'] = c;
            } else if (headerText.contains('تعيين') || headerText.contains('تاريخ') || headerText.contains('hiring') || headerText.contains('date')) {
              columnMap['hiring_date'] = c;
            } else if (headerText.contains('عقد') || headerText.contains('مدة') || headerText.contains('contract')) {
              columnMap['contract_years'] = c;
            }
          }

          String getCellValue(List<Data?> row, String key) {
            if (!columnMap.containsKey(key)) return '';
            int colIndex = columnMap[key]!;
            if (colIndex >= row.length || row[colIndex] == null) return '';
            return row[colIndex]!.value.toString().trim();
          }

          for (int i = 1; i < rows.length; i++) {
            var row = rows[i];
            if (row.isEmpty) continue;

            final rawName = getCellValue(row, 'name');
            final name = rawName.isEmpty ? 'بدون اسم' : rawName;

            if (rawName.isEmpty && getCellValue(row, 'role').isEmpty && getCellValue(row, 'salary').isEmpty) continue;

            final rawRole = getCellValue(row, 'role');
            final role = rawRole.isNotEmpty ? rawRole : l10n.employee;

            final salaryStr = getCellValue(row, 'salary');
            final hiringDate = getCellValue(row, 'hiring_date');
            final contractYearsStr = getCellValue(row, 'contract_years');

            Map<String, dynamic> employeeData = {
              'company_id': _companyId,
              'sub_category_id': _selectedEmpSubId ?? 'عام',
              'location_id': _selectedEmpLocationId ?? '',
              'name': name,
              'role': role,
              'salary': double.tryParse(salaryStr) ?? 0.0,
              'hiring_date': hiringDate,
              'contract_years': int.tryParse(contractYearsStr) ?? 0,
              'image_url': '',
              'is_synced': 1,
              'created_at': FieldValue.serverTimestamp(),
            };

            for (int c = 0; c < headerRow.length; c++) {
              if (!columnMap.containsValue(c)) {
                String extraHeader = headerRow[c]?.value?.toString().trim() ?? 'extra_col_$c';
                if (extraHeader.isNotEmpty && c < row.length && row[c] != null) {
                  employeeData[extraHeader] = row[c]?.value?.toString().trim() ?? '';
                }
              }
            }

            batch.set(collectionRef.doc(), employeeData);
            count++;
          }
        }

        if (count > 0) {
          await batch.commit();
          _showMsg(l10n.importEmployeesSuccess, true);
        } else {
          _showMsg(l10n.fileEmptyOrInvalid, false);
        }
      }
    } catch (e) {
      _showMsg('${l10n.errorOccurred}$e', false);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteItem(String collection, String docId, AppLocalizations l10n) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.confirmDelete, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
        content: Text(l10n.areYouSureDelete, style: const TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel, style: const TextStyle(fontFamily: 'Cairo'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.white, fontFamily: 'Cairo')),
          )
        ],
      ),
    ) ?? false;

    if (confirm && _companyId != null) {
      await FirebaseFirestore.instance.collection('companies').doc(_companyId).collection(collection).doc(docId).delete();
      _showMsg(l10n.deleteSuccess, true);
    }
  }

  InputDecoration _customInputDecoration(String label, {Widget? prefixIcon}) {
    return InputDecoration(
      labelText: label, prefixIcon: prefixIcon, labelStyle: const TextStyle(fontFamily: 'Cairo', color: Colors.blueGrey),
      filled: true, fillColor: Colors.grey[100],
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _warmPrimary, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  Future<void> _pickHiringDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100),
    );
    if (pickedDate != null) setState(() => _empHiringDateCtrl.text = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}");
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final List<String> _roles = [
      l10n.employee,
      l10n.supervisor,
      l10n.manager,
      l10n.engineer,
      l10n.assistantEngineer,
    ];

    if (_selectedEmpRole == null || !_roles.contains(_selectedEmpRole)) _selectedEmpRole = l10n.employee;

    if (_companyId == null) return const Scaffold(body: Center(child: CircularProgressIndicator(color: _warmPrimary)));

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: _warmPrimary, foregroundColor: Colors.white,
          title: Text(l10n.dashboardAndManagement, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
          leading: IconButton(icon: const Icon(Icons.arrow_back), tooltip: l10n.cancel, onPressed: () => Navigator.pop(context)),
          actions: [
            IconButton(
              icon: const Icon(Icons.language), tooltip: l10n.changeLanguage,
              onPressed: () {
                final currentLocale = context.read<LanguageBloc>().state.locale.languageCode;
                context.read<LanguageBloc>().add(ChangeLanguageEvent(currentLocale == 'ar' ? const Locale('en') : const Locale('ar')));
              },
            ),
            IconButton(icon: const Icon(Icons.power_settings_new), tooltip: 'Logout', onPressed: _logout),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: TabBar(
                isScrollable: true,
                labelStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
                unselectedLabelStyle: const TextStyle(fontFamily: 'Cairo'),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: Colors.white24,
                ),
                tabs: [
                  Tab(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: Text(l10n.categories))),
                  Tab(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: Text(l10n.subCategories))),
                  Tab(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: Text(l10n.locations))),
                  Tab(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: Text(l10n.employees))),
                  Tab(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: const Text('محرر Excel 📊'))),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          physics: const BouncingScrollPhysics(),
          children: [
            _buildTab(
              title: l10n.categories, controller: _catNameCtrl, collection: 'categories', editId: _editingCategoryId, l10n: l10n,
              onSubmit: () {
                if (_catNameCtrl.text.isEmpty) return _showMsg(l10n.pleaseEnterName, false);
                _saveData('categories', {'name': _catNameCtrl.text.trim()}, _editingCategoryId, l10n);
              },
              onEditLoad: (doc) { _editingCategoryId = doc.id; _catNameCtrl.text = doc['name']; _existingBase64Image = doc['image_url']; },
            ),
            _buildTab(
              title: l10n.subCategories, controller: _subNameCtrl, collection: 'sub_categories', editId: _editingSubCategoryId, l10n: l10n, dropdown: _buildCategoryDropdown(l10n),
              onSubmit: () {
                if(_selectedCategoryId == null) return _showMsg(l10n.pleaseSelectMainCategory, false);
                if (_subNameCtrl.text.isEmpty) return _showMsg(l10n.pleaseEnterName, false);
                _saveData('sub_categories', {'name': _subNameCtrl.text.trim(), 'category_id': _selectedCategoryId}, _editingSubCategoryId, l10n);
              },
              onEditLoad: (doc) { _editingSubCategoryId = doc.id; _subNameCtrl.text = doc['name']; _selectedCategoryId = doc['category_id']; _existingBase64Image = doc['image_url']; },
            ),
            _buildTab(
              title: l10n.locations, controller: _locNameCtrl, collection: 'locations', editId: _editingLocationId, l10n: l10n,
              showImagePicker: false,
              dropdown: _buildSubCategoryDropdown('location', l10n), extraFields: _buildLocationFields(l10n),
              onSubmit: () {
                if(_selectedLocationSubId == null) return _showMsg(l10n.pleaseSelectSubCategory, false);
                if (_locNameCtrl.text.isEmpty) return _showMsg(l10n.pleaseEnterName, false);
                if (_locLatCtrl.text.isEmpty || _locLngCtrl.text.isEmpty) return _showMsg(l10n.mapSelection, false);

                _saveData('locations', {
                  'name': _locNameCtrl.text.trim(),
                  'sub_category_id': _selectedLocationSubId,
                  'latitude': double.tryParse(_locLatCtrl.text) ?? 0.0,
                  'longitude': double.tryParse(_locLngCtrl.text) ?? 0.0,
                }, _editingLocationId, l10n);
              },
              onEditLoad: (doc) { _editingLocationId = doc.id; _locNameCtrl.text = doc['name']; _locLatCtrl.text = doc['latitude'].toString(); _locLngCtrl.text = doc['longitude'].toString(); _selectedLocationSubId = doc['sub_category_id']; _existingBase64Image = doc['image_url']; },
            ),
            _buildTab(
              title: l10n.employees, controller: _empNameCtrl, collection: 'employees', editId: _editingEmployeeId, l10n: l10n, dropdown: _buildEmployeeDropdowns(l10n, _roles), extraFields: _buildEmployeeFields(l10n),
              extraButtons: _editingEmployeeId == null ? SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _importEmployeesFromExcel(l10n),
                  icon: const Icon(Icons.upload_file), label: Text(l10n.importFromExcel, style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                ),
              ) : null,
              onSubmit: () {
                if(_selectedEmpSubId == null) return _showMsg(l10n.pleaseSelectSubCategory, false);
                if (_empNameCtrl.text.isEmpty) return _showMsg(l10n.pleaseEnterName, false);
                _saveData('employees', {'name': _empNameCtrl.text.trim(), 'sub_category_id': _selectedEmpSubId, 'location_id': _selectedEmpLocationId, 'role': _selectedEmpRole, 'salary': double.tryParse(_empSalaryCtrl.text) ?? 0.0, 'hiring_date': _empHiringDateCtrl.text.trim(), 'contract_years': int.tryParse(_empContractYearsCtrl.text) ?? 0}, _editingEmployeeId, l10n);
              },
              onEditLoad: (doc) {
                final data = doc.data() as Map<String, dynamic>; _editingEmployeeId = doc.id; _empNameCtrl.text = data['name'] ?? ''; _selectedEmpSubId = data['sub_category_id']; _selectedEmpLocationId = data.containsKey('location_id') ? data['location_id'] : null;
                String savedRole = data['role'] ?? l10n.employee; if(!_roles.contains(savedRole)) savedRole = l10n.employee; _selectedEmpRole = savedRole;
                _empSalaryCtrl.text = data.containsKey('salary') ? data['salary'].toString() : ''; _empHiringDateCtrl.text = data.containsKey('hiring_date') ? data['hiring_date'] : ''; _empContractYearsCtrl.text = data.containsKey('contract_years') ? data['contract_years'].toString() : ''; _existingBase64Image = data['image_url'] ?? '';
              },
            ),
            _buildSpreadsheetTab(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildSpreadsheetTab(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20)]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('تحديد القسم المراد حفظ البيانات فيه:', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                _buildEmployeeDropdowns(l10n, []),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12, runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _loadExcelToGrid, icon: const Icon(Icons.folder_open), label: const Text('فتح ملف إكسل', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
              ),
              ElevatedButton.icon(
                onPressed: _saveGridToExcel, icon: const Icon(Icons.save), label: const Text('حفظ في إكسل', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              ),
              ElevatedButton.icon(
                onPressed: () => _pushGridToDatabase(l10n), icon: const Icon(Icons.cloud_upload), label: const Text('رفع البيانات للتطبيق', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: _warmPrimary, foregroundColor: Colors.white),
              ),
              ElevatedButton.icon(
                onPressed: _addGridRow, icon: const Icon(Icons.add), label: const Text('إضافة صف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: DataTable(
                    headingRowColor: MaterialStateProperty.all(Colors.grey.shade100),
                    columns: const [
                      DataColumn(label: Text('الاسم', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('الوظيفة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('الراتب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('تاريخ التعيين', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('مدة العقد', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('حذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold))),
                    ],
                    rows: _excelGrid.map((row) {
                      return DataRow(cells: [
                        DataCell(SizedBox(width: 150, child: TextField(controller: row[0], style: const TextStyle(fontFamily: 'Cairo', fontSize: 14), decoration: const InputDecoration(border: InputBorder.none)))),
                        DataCell(SizedBox(width: 120, child: TextField(controller: row[1], style: const TextStyle(fontFamily: 'Cairo', fontSize: 14), decoration: const InputDecoration(border: InputBorder.none)))),
                        DataCell(SizedBox(width: 80, child: TextField(controller: row[2], keyboardType: TextInputType.number, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14), decoration: const InputDecoration(border: InputBorder.none)))),
                        DataCell(SizedBox(width: 120, child: TextField(controller: row[3], style: const TextStyle(fontFamily: 'Cairo', fontSize: 14), decoration: const InputDecoration(border: InputBorder.none)))),
                        DataCell(SizedBox(width: 80, child: TextField(controller: row[4], keyboardType: TextInputType.number, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14), decoration: const InputDecoration(border: InputBorder.none)))),
                        DataCell(IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => setState(() => _excelGrid.remove(row)))),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTab({
    required String title, required TextEditingController controller, required String collection, required String? editId,
    required VoidCallback onSubmit, required Function(DocumentSnapshot) onEditLoad, required AppLocalizations l10n,
    bool showImagePicker = true,
    Widget? dropdown, Widget? extraFields, Widget? extraButtons,
  }) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4))]),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(editId == null ? l10n.addNew : l10n.editData, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.bold, color: _warmPrimary)),
                const SizedBox(height: 20),
                if (dropdown != null) dropdown,
                if (dropdown != null) const SizedBox(height: 16),
                TextField(controller: controller, style: const TextStyle(fontFamily: 'Cairo'), decoration: _customInputDecoration(l10n.itemName)),
                if (extraFields != null) extraFields,

                if (showImagePicker) const SizedBox(height: 20),
                if (showImagePicker)
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 140, width: double.infinity,
                      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade300, width: 1.5)),
                      clipBehavior: Clip.antiAlias,
                      child: _pickedImageFile != null ? Image.file(_pickedImageFile!, fit: BoxFit.cover) : (_existingBase64Image != null && _existingBase64Image!.isNotEmpty) ? Image.memory(base64Decode(_existingBase64Image!), fit: BoxFit.cover) : Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_photo_alternate_outlined, size: 40, color: Colors.blueGrey[300]), const SizedBox(height: 8), Text(l10n.imageOptional, style: TextStyle(fontFamily: 'Cairo', color: Colors.blueGrey[400]))]),
                    ),
                  ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : onSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: editId == null ? _warmPrimary : Colors.orange,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 6,
                      shadowColor: (editId == null ? _warmPrimary : Colors.orange).withOpacity(0.35),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    child: _isLoading ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)) : Text(editId == null ? l10n.save : l10n.updateData, style: const TextStyle(color: Colors.white)),
                  ),
                ),
                if (extraButtons != null) ...[const SizedBox(height: 12), extraButtons],
                if (editId != null) Padding(padding: const EdgeInsets.only(top: 12), child: SizedBox(width: double.infinity, child: TextButton(onPressed: _clearForm, style: TextButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: Text(l10n.cancelEdit, style: const TextStyle(color: Colors.redAccent, fontFamily: 'Cairo', fontWeight: FontWeight.bold))))),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text(l10n.listTitle, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('companies').doc(_companyId).collection(collection).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) return Center(child: Text('${l10n.genericError}${snapshot.error}', style: const TextStyle(fontFamily: 'Cairo')));
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final docs = snapshot.data!.docs;
              if(docs.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(20.0), child: Text(l10n.noDataAddedYet, style: TextStyle(fontFamily: 'Cairo', color: Colors.grey[500]))));

              return ListView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: docs.length,
                itemBuilder: (context, idx) {
                  final doc = docs[idx];
                  final mapData = doc.data() as Map<String, dynamic>;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 2))]),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                          radius: 25, backgroundColor: Colors.blueGrey.shade50,
                          backgroundImage: (showImagePicker && mapData.containsKey('image_url') && doc['image_url'].toString().isNotEmpty) ? MemoryImage(base64Decode(doc['image_url'])) : null,
                          child: (!showImagePicker || !mapData.containsKey('image_url') || doc['image_url'].toString().isEmpty) ? Icon(showImagePicker ? Icons.image_outlined : Icons.location_on, color: Colors.blueGrey) : null
                      ),
                      title: Text(doc['name'], style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 15)),
                      subtitle: collection == 'employees' && mapData.containsKey('role') ? Text(doc['role'], style: const TextStyle(fontFamily: 'Cairo', color: Colors.blueGrey, fontSize: 13)) : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent), onPressed: () => setState(() => onEditLoad(doc))),
                          IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => _deleteItem(collection, doc.id, l10n)),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          )
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown(AppLocalizations l10n) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('companies').doc(_companyId).collection('categories').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const LinearProgressIndicator();
        return DropdownButtonFormField<String>(
          value: _selectedCategoryId, style: const TextStyle(fontFamily: 'Cairo', color: Colors.black87), decoration: _customInputDecoration(l10n.selectMainCategory), icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _warmPrimary), items: snap.data!.docs.map((d) => DropdownMenuItem(value: d.id, child: Text(d['name']))).toList(), onChanged: (v) => setState(() => _selectedCategoryId = v),
        );
      },
    );
  }

  Widget _buildSubCategoryDropdown(String type, AppLocalizations l10n) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('companies').doc(_companyId).collection('sub_categories').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const LinearProgressIndicator();
        return DropdownButtonFormField<String>(
          value: type == 'location' ? _selectedLocationSubId : _selectedEmpSubId, style: const TextStyle(fontFamily: 'Cairo', color: Colors.black87), decoration: _customInputDecoration(l10n.selectSubCategory), icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _warmPrimary), items: snap.data!.docs.map((d) => DropdownMenuItem(value: d.id, child: Text(d['name']))).toList(), onChanged: (v) => setState(() { if (type == 'location') _selectedLocationSubId = v; else _selectedEmpSubId = v; }),
        );
      },
    );
  }

  Widget _buildEmployeeDropdowns(AppLocalizations l10n, List<String> roles) {
    return Column(
      children: [
        _buildSubCategoryDropdown('employee', l10n),
        const SizedBox(height: 16),
        if (_selectedEmpSubId != null)
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('companies').doc(_companyId).collection('locations').where('sub_category_id', isEqualTo: _selectedEmpSubId).snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return const LinearProgressIndicator();
              List<DropdownMenuItem<String?>> items = [DropdownMenuItem(value: null, child: Text(l10n.noLocationGeneral, style: const TextStyle(color: Colors.blueGrey)))];
              items.addAll(snap.data!.docs.map((d) => DropdownMenuItem<String?>(value: d.id, child: Text(d['name']))));
              return DropdownButtonFormField<String?>(
                value: _selectedEmpLocationId, style: const TextStyle(fontFamily: 'Cairo', color: Colors.black87), decoration: _customInputDecoration(l10n.selectLocationOptional), icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _warmPrimary), items: items, onChanged: (v) => setState(() => _selectedEmpLocationId = v),
              );
            },
          ),
        if (_selectedEmpSubId != null && roles.isNotEmpty) const SizedBox(height: 16),
        if (roles.isNotEmpty)
          DropdownButtonFormField<String>(
            value: _selectedEmpRole, style: const TextStyle(fontFamily: 'Cairo', color: Colors.black87), decoration: _customInputDecoration(l10n.jobTitle), icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _warmPrimary), items: roles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(), onChanged: (v) => setState(() => _selectedEmpRole = v),
          ),
      ],
    );
  }

  Widget _buildLocationFields(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: TextField(controller: _locLatCtrl, keyboardType: TextInputType.number, style: const TextStyle(fontFamily: 'Cairo'), decoration: _customInputDecoration(l10n.latitude))),
              const SizedBox(width: 16),
              Expanded(child: TextField(controller: _locLngCtrl, keyboardType: TextInputType.number, style: const TextStyle(fontFamily: 'Cairo'), decoration: _customInputDecoration(l10n.longitude))),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton.icon(
              onPressed: () async {
                if (Platform.isWindows || Platform.isLinux) {
                  final Uri googleMapsUrl = Uri.parse('https://www.google.com/maps');
                  if (await canLaunchUrl(googleMapsUrl)) {
                    await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
                  }
                  return;
                }

                final pickedLocation = await Navigator.push<LatLng>(
                    context,
                    MaterialPageRoute(builder: (context) => const MapPickerScreen())
                );

                if (pickedLocation != null) {
                  setState(() {
                    _locLatCtrl.text = pickedLocation.latitude.toString();
                    _locLngCtrl.text = pickedLocation.longitude.toString();
                  });
                  _showMsg('تم تحديد الموقع بنجاح 📍', true);
                }
              },
              icon: const Icon(Icons.map_outlined),
              label: Text(
                  Platform.isWindows ? 'فتح خرائط جوجل لجلب الإحداثيات' : l10n.mapSelection,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.bold)
              ),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeFields(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          TextField(controller: _empSalaryCtrl, keyboardType: TextInputType.number, style: const TextStyle(fontFamily: 'Cairo'), decoration: _customInputDecoration(l10n.salary, prefixIcon: const Icon(Icons.attach_money, color: Colors.blueGrey))),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: GestureDetector(onTap: _pickHiringDate, child: AbsorbPointer(child: TextField(controller: _empHiringDateCtrl, style: const TextStyle(fontFamily: 'Cairo'), decoration: _customInputDecoration(l10n.hiringDate, prefixIcon: const Icon(Icons.date_range, color: Colors.blueGrey)))))),
              const SizedBox(width: 16),
              Expanded(child: TextField(controller: _empContractYearsCtrl, keyboardType: TextInputType.number, style: const TextStyle(fontFamily: 'Cairo'), decoration: _customInputDecoration(l10n.contractYears, prefixIcon: const Icon(Icons.timer_outlined, color: Colors.blueGrey)))),
            ],
          ),
        ],
      ),
    );
  }
}