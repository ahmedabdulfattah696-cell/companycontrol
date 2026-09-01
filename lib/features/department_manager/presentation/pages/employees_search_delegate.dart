import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Search delegate used by EmployeesScreen
class EmployeeSearchDelegate extends SearchDelegate {
  final String companyId;
  final String subCategoryId;
  final String? locationId;

  EmployeeSearchDelegate(this.companyId, this.subCategoryId, this.locationId) : super(searchFieldLabel: 'ابحث عن موظف');

  Query _baseQuery() {
    var q = FirebaseFirestore.instance.collection('companies').doc(companyId).collection('employees').where('sub_category_id', isEqualTo: subCategoryId);
    if (locationId != null) q = q.where('location_id', isEqualTo: locationId);
    return q;
  }

  Future<List<Map<String, dynamic>>> _fetchMatches(String pattern) async {
    final snapshot = await _baseQuery().get();
    final docs = snapshot.docs;
    final lower = pattern.toLowerCase();
    final results = docs.map((d) => d.data() as Map<String, dynamic>).where((m) {
      final name = (m['name'] ?? '').toString().toLowerCase();
      return name.contains(lower);
    }).toList();
    return results;
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) return Center(child: Text('اكتب لعرض الاقتراحات', style: const TextStyle(fontFamily: 'Cairo')));
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchMatches(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final list = snapshot.data ?? [];
        if (list.isEmpty) return Center(child: Text('لا توجد نتائج', style: const TextStyle(fontFamily: 'Cairo')));
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final item = list[index];
            final name = item['name'] ?? '';
            final role = item['role'] ?? '';
            return ListTile(
              title: Text(name, style: const TextStyle(fontFamily: 'Cairo')),
              subtitle: Text(role, style: const TextStyle(fontFamily: 'Cairo')),
              onTap: () { close(context, null); showDialog(context: context, builder: (_) => AlertDialog(title: Text(name), content: Text('الدور: $role'))); },
            );
          },
        );
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchMatches(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final list = snapshot.data ?? [];
        if (list.isEmpty) return Center(child: Text('لا توجد نتائج', style: const TextStyle(fontFamily: 'Cairo')));
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final item = list[index];
            final name = item['name'] ?? '';
            final role = item['role'] ?? '';
            final img = item['image_url'] ?? '';
            return ListTile(
              leading: CircleAvatar(backgroundImage: img.isNotEmpty ? MemoryImage(base64Decode(img)) : null, child: img.isEmpty ? const Icon(Icons.person) : null),
              title: Text(name, style: const TextStyle(fontFamily: 'Cairo')),
              subtitle: Text(role, style: const TextStyle(fontFamily: 'Cairo')),
              onTap: () { Navigator.of(context).pop(); showDialog(context: context, builder: (_) => AlertDialog(title: Text(name), content: Text('الدور: $role'))); },
            );
          },
        );
      },
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) => [ if (query.isNotEmpty) IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '') ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));
}
