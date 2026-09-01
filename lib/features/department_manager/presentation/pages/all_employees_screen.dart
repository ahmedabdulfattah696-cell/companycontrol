import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AllEmployeesScreen extends StatefulWidget {
  const AllEmployeesScreen({super.key});

  static const Color _warmPrimary = Color(0xFFD84315);

  @override
  State<AllEmployeesScreen> createState() => _AllEmployeesScreenState();
}

class _AllEmployeesScreenState extends State<AllEmployeesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String? _companyId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCompanyId();
  }

  Future<void> _loadCompanyId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _companyId = prefs.getString('company_id');
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator(color: AllEmployeesScreen._warmPrimary)),
      );
    }

    if (_companyId == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(child: Text('خطأ: لم يتم العثور على الشركة', style: TextStyle(fontFamily: 'Cairo'))),
      );
    }

    // تم تصحيح المسار ليبحث داخل موظفي الشركة المسجلة فقط
    Query allEmployeesQuery = FirebaseFirestore.instance
        .collection('companies')
        .doc(_companyId)
        .collection('employees')
        .orderBy('name');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AllEmployeesScreen._warmPrimary,
        title: const Text('دليل الموظفين الشامل', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'ابحث عن موظف',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: allEmployeesQuery.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: AllEmployeesScreen._warmPrimary));
                }

                final docs = snapshot.data?.docs ?? [];
                final filtered = _query.isEmpty ? docs : docs.where((d) {
                  final data = d.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? '').toString().toLowerCase();
                  final role = (data['role'] ?? '').toString().toLowerCase();
                  return name.contains(_query) || role.contains(_query);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)]),
                          child: Icon(Icons.group_off_outlined, size: 60, color: Colors.blueGrey.shade300),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'لا يوجد موظفون مسجلون',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final emp = filtered[index];
                    final dataMap = emp.data() as Map<String, dynamic>;

                    final String salary = dataMap.containsKey('salary') ? dataMap['salary'].toString() : '0.0';
                    final String hiringDate = dataMap.containsKey('hiring_date') && dataMap['hiring_date'].toString().isNotEmpty ? dataMap['hiring_date'] : 'غير محدد';
                    final String contractYears = dataMap.containsKey('contract_years') ? dataMap['contract_years'].toString() : '0';

                    return GestureDetector(
                      onTap: () => showDialog(context: context, builder: (_) => AlertDialog(
                        title: Text(emp['name'] ?? '', style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
                        content: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text('وظيفة: ${emp['role'] ?? ''}', style: const TextStyle(fontFamily: 'Cairo')),
                          const SizedBox(height: 8),
                          Text('الراتب: $salary', style: const TextStyle(fontFamily: 'Cairo')),
                          const SizedBox(height: 8),
                          Text('تاريخ التعيين: $hiringDate', style: const TextStyle(fontFamily: 'Cairo')),
                        ]),
                        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق'))],
                      )),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 15,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 4),
                              leading: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.grey.shade100, width: 2),
                                ),
                                child: CircleAvatar(
                                  radius: 28,
                                  backgroundColor: Colors.blueGrey.shade50,
                                  backgroundImage: (dataMap.containsKey('image_url') && emp['image_url'].toString().isNotEmpty)
                                      ? MemoryImage(base64Decode(emp['image_url'])) : null,
                                  child: (!dataMap.containsKey('image_url') || emp['image_url'].toString().isEmpty)
                                      ? const Icon(Icons.person_outline, size: 28, color: Colors.blueGrey) : null,
                                ),
                              ),
                              title: Text(
                                emp['name'],
                                style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 17, color: Colors.black87),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _getRoleColor(emp['role']).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        emp['role'],
                                        style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.bold, color: _getRoleColor(emp['role'])),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildInfoItem(Icons.attach_money, 'الراتب', '$salary د.إ'),
                                  Container(height: 30, width: 1, color: Colors.grey.shade200),
                                  _buildInfoItem(Icons.date_range, 'التعيين', hiringDate),
                                  Container(height: 30, width: 1, color: Colors.grey.shade200),
                                  _buildInfoItem(Icons.timer_outlined, 'مدة العقد', '$contractYears سنوات'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildInfoItem(IconData icon, String title, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.blueGrey.shade400),
            const SizedBox(width: 4),
            Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.blueGrey.shade400)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.bold, color: AllEmployeesScreen._warmPrimary)),
      ],
    );
  }

  Color _getRoleColor(String role) {
    if (role == 'مدير') return Colors.redAccent;
    if (role == 'مهندس') return AllEmployeesScreen._warmPrimary;
    return Colors.teal;
  }
}