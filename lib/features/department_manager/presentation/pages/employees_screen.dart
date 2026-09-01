import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:company_control/l10n/app_localizations.dart';

import 'package:company_control/features/department_manager/domain/entities/sub_category.dart';
import 'package:company_control/core/bloc_core/language/language_bloc.dart';
import 'package:company_control/core/bloc_core/language/language_event.dart';
import 'employees_search_delegate.dart';

class EmployeesScreen extends StatefulWidget {
  final SubCategoryEntity subCategory;
  final String? locationId;
  final String? locationName;

  const EmployeesScreen({
    super.key,
    required this.subCategory,
    this.locationId,
    this.locationName,
  });

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  String? _companyId;

  // Warm theme color constant
  static const Color _warmPrimary = Color(0xFFD84315);

  @override
  void initState() {
    super.initState();
    _loadCompanyId();
  }

  Future<void> _loadCompanyId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _companyId = prefs.getString('company_id');
    });
  }

  // 🌟 دالة الأنيميشن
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_companyId == null) return const Scaffold(body: Center(child: CircularProgressIndicator(color: _warmPrimary)));

    final String appBarTitle = widget.locationName != null
        ? '${l10n.staffOf}${widget.locationName}'
        : '${l10n.employeesOf}${widget.subCategory.name}';

    Query employeeQuery = FirebaseFirestore.instance.collection('companies').doc(_companyId).collection('employees');

    if (widget.locationId != null) {
      employeeQuery = employeeQuery.where('location_id', isEqualTo: widget.locationId);
    } else {
      employeeQuery = employeeQuery.where('sub_category_id', isEqualTo: widget.subCategory.id);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: _warmPrimary,
        title: Text(appBarTitle, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 20)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: _warmPrimary),
            onPressed: () { showSearch(context: context, delegate: EmployeeSearchDelegate(_companyId!, widget.subCategory.id, widget.locationId)); },
          ),
          IconButton(
            icon: const Icon(Icons.language, color: _warmPrimary),
            tooltip: l10n.changeLanguage,
            onPressed: () {
              final currentLocale = context.read<LanguageBloc>().state.locale.languageCode;
              context.read<LanguageBloc>().add(ChangeLanguageEvent(currentLocale == 'ar' ? const Locale('en') : const Locale('ar')));
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: employeeQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: _warmPrimary));

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(padding: const EdgeInsets.all(30), decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: _warmPrimary.withOpacity(0.05), blurRadius: 30)]), child: Icon(Icons.group_off_rounded, size: 70, color: Colors.blueGrey.shade300)),
                  const SizedBox(height: 24),
                  Text(widget.locationId != null ? l10n.noEmployeesInLocation : l10n.noEmployeesInDept, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                ],
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final emp = docs[index];
                  final dataMap = emp.data() as Map<String, dynamic>;

                  final String name = dataMap['name'] ?? 'بدون اسم';
                  final String role = dataMap['role'] ?? 'موظف';
                  final String salary = dataMap.containsKey('salary') ? dataMap['salary'].toString() : '0.0';
                  final String hiringDate = (dataMap.containsKey('hiring_date') && dataMap['hiring_date'].toString().isNotEmpty) ? dataMap['hiring_date'] : 'غير محدد';
                  final String contractYears = dataMap.containsKey('contract_years') ? dataMap['contract_years'].toString() : '0';
                  final String imageUrl = dataMap['image_url'] ?? '';

                  return _staggeredAnim(
                    index,
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 16, offset: const Offset(0, 8))],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        leading: Container(
                          width: 62, height: 62,
                          decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [_warmPrimary, Color(0xFFFFB300)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 28,
                            backgroundImage: imageUrl.isNotEmpty ? MemoryImage(base64Decode(imageUrl)) : null,
                            child: imageUrl.isEmpty ? const Icon(Icons.person, size: 30, color: Colors.blueGrey) : null,
                          ),
                        ),
                        title: Text(name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black87)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            Text(role, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: _getRoleColor(role))),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.payments_rounded, size: 14, color: Colors.grey.shade600),
                                const SizedBox(width: 6),
                                Text(salary, style: TextStyle(fontFamily: 'Cairo', color: Colors.grey.shade700)),
                                const SizedBox(width: 12),
                                Icon(Icons.calendar_month_rounded, size: 14, color: Colors.grey.shade600),
                                const SizedBox(width: 6),
                                Text(hiringDate, style: TextStyle(fontFamily: 'Cairo', color: Colors.grey.shade700)),
                              ],
                            )
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(onPressed: () { /* call */ }, icon: Icon(Icons.call, color: Colors.green.shade700)),
                            IconButton(onPressed: () { /* sms */ }, icon: Icon(Icons.message, color: Colors.blue.shade700)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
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
}