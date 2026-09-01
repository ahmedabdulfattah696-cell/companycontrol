import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:company_control/l10n/app_localizations.dart';

import 'package:company_control/injection_container.dart' as di;
import 'package:company_control/features/department_manager/domain/entities/category.dart';
import 'package:company_control/features/department_manager/domain/entities/sub_category.dart';
import 'package:company_control/features/department_manager/presentation/bloc/department_bloc.dart';
import 'package:company_control/core/bloc_core/language/language_bloc.dart';
import 'package:company_control/core/bloc_core/language/language_event.dart';

import 'dashboard_screen.dart';
import 'login_screen.dart';
import 'sub_categories_screen.dart';
import 'employees_screen.dart';
import '../widgets/custom_grid_card.dart';
import 'all_employees_screen.dart';

class DataDisplayScreen extends StatefulWidget {
  const DataDisplayScreen({super.key});

  @override
  State<DataDisplayScreen> createState() => _DataDisplayScreenState();
}

class _DataDisplayScreenState extends State<DataDisplayScreen> {
  String? _companyId;
  bool _isLoading = true;

  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  // Warm theme color constant
  static const Color _warmPrimary = Color(0xFFD84315);

  @override
  void initState() {
    super.initState();
    _loadCompanyId();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCompanyId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _companyId = prefs.getString('company_id');
      _isLoading = false;
    });
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
  }

  Future<void> _checkDashboardAccess(AppLocalizations l10n) async {
    if (_companyId == null) return;
    final prefs = await SharedPreferences.getInstance();
    bool isUnlocked = prefs.getBool('is_admin_unlocked') ?? false;

    if (isUnlocked) {
      if (!mounted) return;
      _searchCtrl.clear();
      setState(() => _searchQuery = '');
      Navigator.push(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
      return;
    }

    DocumentSnapshot companyDoc = await FirebaseFirestore.instance.collection('companies').doc(_companyId).get();
    if (!companyDoc.exists) return;

    Map<String, dynamic> data = companyDoc.data() as Map<String, dynamic>;
    String? dbUser = data['dashboard_username'];
    String? dbPass = data['dashboard_password'];

    if (dbUser == null || dbPass == null || dbUser.isEmpty || dbPass.isEmpty) {
      if (!mounted) return;
      _showSetupDialog(l10n);
    } else {
      if (!mounted) return;
      _showLoginDialog(dbUser, dbPass, l10n);
    }
  }

  void _showSetupDialog(AppLocalizations l10n) {
    final userCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool obscurePassword = true;

    showDialog(
      context: context, barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(l10n.dashboardProtectionSetup, style: const TextStyle(fontFamily: 'Cairo', color: _warmPrimary, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.firstTimeAdminSetup, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.blueGrey), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                TextFormField(controller: userCtrl, decoration: InputDecoration(labelText: l10n.dashboardUsername, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), validator: (v) => v!.isEmpty ? l10n.requiredField : null),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passCtrl, obscureText: obscurePassword,
                  decoration: InputDecoration(
                    labelText: l10n.dashboardPassword, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    suffixIcon: IconButton(icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setStateDialog(() => obscurePassword = !obscurePassword)),
                  ),
                  validator: (v) => v!.length < 4 ? l10n.min4Chars : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel, style: const TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _warmPrimary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  await FirebaseFirestore.instance.collection('companies').doc(_companyId).update({'dashboard_username': userCtrl.text.trim(), 'dashboard_password': passCtrl.text.trim()});
                  final prefs = await SharedPreferences.getInstance(); await prefs.setBool('is_admin_unlocked', true);
                  if (!mounted) return; Navigator.pop(context); _searchCtrl.clear(); setState(() => _searchQuery = ''); Navigator.push(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
                }
              },
              child: Text(l10n.saveAndEnter, style: const TextStyle(fontFamily: 'Cairo', color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showLoginDialog(String savedUser, String savedPass, AppLocalizations l10n) {
    final userCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isError = false; bool obscurePassword = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(l10n.adminLoginTitle, style: const TextStyle(fontFamily: 'Cairo', color: _warmPrimary, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: userCtrl, decoration: InputDecoration(labelText: l10n.username, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passCtrl, obscureText: obscurePassword,
                  decoration: InputDecoration(
                    labelText: l10n.password, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    suffixIcon: IconButton(icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setStateDialog(() => obscurePassword = !obscurePassword)),
                  ),
                ),
                if (isError) ...[const SizedBox(height: 12), Text(l10n.invalidUsernameOrPassword, style: const TextStyle(fontFamily: 'Cairo', color: Colors.red, fontSize: 13))]
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel, style: const TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _warmPrimary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () async {
                if (userCtrl.text.trim() == savedUser && passCtrl.text.trim() == savedPass) {
                  final prefs = await SharedPreferences.getInstance(); await prefs.setBool('is_admin_unlocked', true);
                  if (!mounted) return; Navigator.pop(context); _searchCtrl.clear(); setState(() => _searchQuery = ''); Navigator.push(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
                } else { setStateDialog(() => isError = true); }
              },
              child: Text(l10n.enter, style: const TextStyle(fontFamily: 'Cairo', color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _staggeredAnim(int index, Widget child) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(index),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 100 > 1000 ? 1000 : index * 100)),
      curve: Curves.easeOutQuart,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: child,
    );
  }

  void _handleSearchNavigation(String collection, String docId, Map<String, dynamic> data) {
    if (collection == 'categories') {
      final categoryEntity = CategoryEntity(id: docId, companyId: _companyId!, name: data['name'] ?? '', imageUrl: data['image_url'] ?? '', isSynced: data['is_synced'] ?? 1);
      Navigator.push(context, MaterialPageRoute(builder: (_) => BlocProvider(create: (_) => di.sl<DepartmentBloc>(), child: SubCategoriesScreen(category: categoryEntity))));
    } else if (collection == 'sub_categories') {
      final subCatEntity = SubCategoryEntity(id: docId, companyId: _companyId!, categoryId: data['category_id'] ?? '', name: data['name'] ?? '', imageUrl: data['image_url'] ?? '');
      Navigator.push(context, MaterialPageRoute(builder: (_) => EmployeesScreen(subCategory: subCatEntity)));
    } else if (collection == 'locations') {
      final subCatEntity = SubCategoryEntity(id: data['sub_category_id'] ?? '', companyId: _companyId!, categoryId: '', name: '');
      Navigator.push(context, MaterialPageRoute(builder: (_) => EmployeesScreen(subCategory: subCatEntity, locationId: docId, locationName: data['name'])));
    }
  }

  Widget _buildSearchSection(String collectionName, String sectionTitle, IconData icon, AppLocalizations l10n) {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('companies').doc(_companyId).collection(collectionName).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();

          final docs = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final name = data['name']?.toString().toLowerCase() ?? '';
            final role = data.containsKey('role') ? data['role'].toString().toLowerCase() : '';

            return name.contains(_searchQuery.toLowerCase()) || role.contains(_searchQuery.toLowerCase());
          }).toList();

          if (docs.isEmpty) return const SizedBox.shrink();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 12),
                child: Text(sectionTitle, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w900, color: _warmPrimary)),
              ),
              ...docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;

                if (collectionName == 'employees') {
                  return _staggeredAnim(docs.indexOf(doc), _buildEmployeeCard(data, l10n));
                }

                return _staggeredAnim(
                  docs.indexOf(doc),
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.grey.shade200, width: 1.5)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: _warmPrimary.withOpacity(0.08), shape: BoxShape.circle),
                        child: Icon(icon, color: _warmPrimary),
                      ),
                      title: Text(data['name'] ?? 'بدون اسم', style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 16, color: _warmPrimary)),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.blueGrey),
                      onTap: () => _handleSearchNavigation(collectionName, doc.id, data),
                    ),
                  ),
                );
              }),
            ],
          );
        }
    );
  }

  Widget _buildEmployeeCard(Map<String, dynamic> dataMap, AppLocalizations l10n) {
    final String name = dataMap['name'] ?? 'بدون اسم';
    final String role = dataMap['role'] ?? 'موظف';
    final String salary = dataMap.containsKey('salary') ? dataMap['salary'].toString() : '0.0';
    final String hiringDate = (dataMap.containsKey('hiring_date') && dataMap['hiring_date'].toString().isNotEmpty) ? dataMap['hiring_date'] : 'غير محدد';
    final String contractYears = dataMap.containsKey('contract_years') ? dataMap['contract_years'].toString() : '0';
    final String imageUrl = dataMap['image_url'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: Colors.grey.shade200, width: 1.5)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 70, height: 70,
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [_warmPrimary, Color(0xFFFFB300)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle, color: Colors.white,
                      image: imageUrl.isNotEmpty ? DecorationImage(image: MemoryImage(base64Decode(imageUrl)), fit: BoxFit.cover) : null,
                    ),
                    child: imageUrl.isEmpty ? const Icon(Icons.person, size: 35, color: Colors.blueGrey) : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w800, color: _warmPrimary)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: _getRoleColor(role).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                        child: Text(role, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.bold, color: _getRoleColor(role))),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider(thickness: 1.5, color: Color(0xFFF1F5F9), height: 1)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem(Icons.payments_rounded, l10n.salary, salary),
                _buildInfoItem(Icons.calendar_month_rounded, l10n.hiringDate, hiringDate),
                _buildInfoItem(Icons.workspace_premium_rounded, l10n.contractYears, '$contractYears سنوات'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String value) {
    return Column(
      children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.blueGrey.shade50, shape: BoxShape.circle), child: Icon(icon, size: 20, color: _warmPrimary)),
        const SizedBox(height: 8),
        Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: Colors.black87)),
      ],
    );
  }

  Color _getRoleColor(String role) {
    if (role == 'مدير') return Colors.redAccent;
    if (role == 'مهندس') return _warmPrimary;
    return Colors.teal;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: _warmPrimary)));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(l10n.categories, style: const TextStyle(fontFamily: 'Cairo', color: _warmPrimary, fontWeight: FontWeight.w800, fontSize: 22)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: _warmPrimary),
            tooltip: l10n.changeLanguage,
            onPressed: () {
              final currentLocale = context.read<LanguageBloc>().state.locale.languageCode;
              context.read<LanguageBloc>().add(ChangeLanguageEvent(currentLocale == 'ar' ? const Locale('en') : const Locale('ar')));
            },
          ),
          IconButton(icon: const Icon(Icons.logout, color: Colors.redAccent), tooltip: 'تسجيل الخروج', onPressed: _logout),
        ],
      ),
      // إضافة الزر العائم لفتح شاشة جميع الموظفين
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AllEmployeesScreen()),
          );
        },
        backgroundColor: _warmPrimary,
        icon: const Icon(Icons.people_alt_rounded, color: Colors.white),
        label: const Text('الموظفين', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: Colors.white)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            child: Container(
              decoration: BoxDecoration(boxShadow: [BoxShadow(color: _warmPrimary.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 5))]),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (value) => setState(() => _searchQuery = value),
                style: const TextStyle(fontFamily: 'Cairo'),
                decoration: InputDecoration(
                  hintText: l10n.searchCategory,
                  prefixIcon: const Icon(Icons.search, color: _warmPrimary),
                  suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, color: Colors.grey), onPressed: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); }) : null,
                  filled: true, fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 18),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                ),
              ),
            ),
          ),

          Expanded(
            child: Builder(
              builder: (context) {
                if (_searchQuery == 'ADMIN') {
                  return Center(
                    child: _staggeredAnim(0, ElevatedButton.icon(
                      onPressed: () => _checkDashboardAccess(l10n),
                      icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
                      label: Text(l10n.enterDashboardAdminOnly, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: Colors.white)),
                      style: ElevatedButton.styleFrom(backgroundColor: _warmPrimary, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 10, shadowColor: _warmPrimary.withOpacity(0.4)),
                    )),
                  );
                }

                if (_searchQuery.isNotEmpty) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        children: [
                          _buildSearchSection('categories', l10n.categories, Icons.domain, l10n),
                          _buildSearchSection('sub_categories', l10n.subCategories, Icons.account_tree, l10n),
                          _buildSearchSection('locations', l10n.locations, Icons.location_on_rounded, l10n),
                          _buildSearchSection('employees', l10n.employees, Icons.person, l10n),
                        ],
                      ),
                    ),
                  );
                }

                // تم إرجاع عرض الشبكة لحالته الأصلية الخاصة بالأقسام فقط
                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('companies').doc(_companyId).collection('categories').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: _warmPrimary));
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Center(child: Text(l10n.noData, style: const TextStyle(fontFamily: 'Cairo', color: Colors.blueGrey, fontSize: 18)));

                    final docs = snapshot.data!.docs;

                    final double screenWidth = MediaQuery.of(context).size.width;
                    int crossAxisCount = 2; double aspectRatio = 0.85;
                    if (screenWidth > 1200) { crossAxisCount = 6; aspectRatio = 1.0; }
                    else if (screenWidth > 800) { crossAxisCount = 4; aspectRatio = 1.0; }
                    else if (screenWidth > 600) { crossAxisCount = 3; aspectRatio = 0.9; }

                    return GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount, crossAxisSpacing: 20, mainAxisSpacing: 20, childAspectRatio: aspectRatio,
                      ),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final data = doc.data() as Map<String, dynamic>;
                        final categoryEntity = CategoryEntity(id: doc.id, companyId: _companyId!, name: data['name'] ?? 'بدون اسم', imageUrl: data['image_url'] ?? '', isSynced: data['is_synced'] ?? 1);

                        return _staggeredAnim(
                          index,
                          CustomGridCard(
                            title: data['name'] ?? 'بدون اسم',
                            imageBase64: data['image_url'] ?? '',
                            fallbackIcon: Icons.domain,
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(
                                builder: (_) => BlocProvider(
                                  create: (_) => di.sl<DepartmentBloc>(),
                                  child: SubCategoriesScreen(category: categoryEntity),
                                ),
                              ));
                            },
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}