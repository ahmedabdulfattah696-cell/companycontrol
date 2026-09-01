import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:company_control/l10n/app_localizations.dart';

import 'sub_categories_screen.dart';
import 'login_screen.dart';

import '../bloc/department_bloc.dart';
import '../bloc/department_event.dart';
import '../bloc/department_state.dart';
import '../widgets/custom_grid_card.dart';
import '../../../../injection_container.dart' as di;

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> with AutomaticKeepAliveClientMixin {

  static const Color _warmPrimary = Color(0xFFD84315);
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showSearch = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (context.read<DepartmentBloc>().state is! CategoriesLoaded) {
      context.read<DepartmentBloc>().add(GetCategoriesEvent());
    }

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  Future<void> _onRefresh() async {
    context.read<DepartmentBloc>().add(GetCategoriesEvent());
    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: _warmPrimary,
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _showSearch
n              ? SizedBox(
                  height: 44,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: l10n.searchCategories,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(icon: const Icon(Icons.close), onPressed: () { _searchController.clear(); setState(() => _showSearch = false); }),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                )
              : Text(l10n.categories, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 20)),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: l10n.search,
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings, color: _warmPrimary),
            tooltip: 'لوحة التحكم',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<DepartmentBloc, DepartmentState>(
        builder: (context, state) {
          if (state is DepartmentLoading) return const Center(child: CircularProgressIndicator(color: _warmPrimary));

          if (state is CategoriesLoaded) {
            final filtered = _searchQuery.isEmpty
                ? state.categories
                : state.categories.where((c) => c.name.toLowerCase().contains(_searchQuery)).toList();

            if (filtered.isEmpty) {
              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Center(child: Text(l10n.noData, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, color: Colors.blueGrey))),
                    )
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.85,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final category = filtered[index];
                  return CustomGridCard(
                    title: category.name,
                    imageBase64: category.imageUrl,
                    fallbackIcon: Icons.domain,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => BlocProvider(create: (_) => di.sl<DepartmentBloc>(), child: SubCategoriesScreen(category: category)),
                      ));
                    },
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: _warmPrimary,
        child: const Icon(Icons.add),
      ),
    );
  }
}