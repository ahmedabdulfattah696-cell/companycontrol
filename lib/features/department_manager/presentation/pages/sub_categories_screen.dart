import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:company_control/l10n/app_localizations.dart';

import 'package:company_control/features/department_manager/domain/entities/category.dart';
import 'package:company_control/core/bloc_core/language/language_bloc.dart';
import 'package:company_control/core/bloc_core/language/language_event.dart';
import 'package:company_control/injection_container.dart' as di;

import 'locations_screen.dart';
import '../bloc/department_bloc.dart';
import '../bloc/department_event.dart';
import '../bloc/department_state.dart';
import '../widgets/custom_grid_card.dart';

class SubCategoriesScreen extends StatefulWidget {
  final CategoryEntity category;
  const SubCategoriesScreen({super.key, required this.category});

  @override
  State<SubCategoriesScreen> createState() => _SubCategoriesScreenState();
}

class _SubCategoriesScreenState extends State<SubCategoriesScreen> with AutomaticKeepAliveClientMixin {

  static const Color _warmPrimary = Color(0xFFD84315);
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    context.read<DepartmentBloc>().add(GetSubCategoriesEvent(widget.category.id));

    _searchController.addListener(() { setState(() => _searchQuery = _searchController.text.trim().toLowerCase()); });
  }

  Future<void> _onRefresh() async {
    context.read<DepartmentBloc>().add(GetSubCategoriesEvent(widget.category.id));
    await Future.delayed(const Duration(milliseconds: 600));
  }

  // 🌟 دالة الأنيميشن
  Widget _staggeredAnim(int index, Widget child) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(index),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + (index * 70 > 800 ? 800 : index * 70)),
      curve: Curves.easeOutQuart,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: child,
    );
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.subCategories}', style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 2),
            Text(widget.category.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.blueGrey)),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: _warmPrimary),
            tooltip: l10n.changeLanguage,
            onPressed: () {
              final currentLocale = context.read<LanguageBloc>().state.locale.languageCode;
              context.read<LanguageBloc>().add(ChangeLanguageEvent(currentLocale == 'ar' ? const Locale('en') : const Locale('ar')));
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Material(
              elevation: 1,
              borderRadius: BorderRadius.circular(12),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchCategory,
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<DepartmentBloc, DepartmentState>(
        builder: (context, state) {
          if (state is DepartmentLoading) return const Center(child: CircularProgressIndicator(color: _warmPrimary));
          if (state is DepartmentError) return Center(child: Text(state.message, style: const TextStyle(fontFamily: 'Cairo', color: Colors.red)));

          if (state is SubCategoriesLoaded) {
            final filtered = _searchQuery.isEmpty ? state.subCategories : state.subCategories.where((s) => s.name.toLowerCase().contains(_searchQuery)).toList();

            if (filtered.isEmpty) {
              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.6, child: Center(child: Text(l10n.noData, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, color: Colors.blueGrey)))),
                  ],
                ),
              );
            }

            final double screenWidth = MediaQuery.of(context).size.width;
            int crossAxisCount = 2; double aspectRatio = 0.9;
            if (screenWidth > 1200) { crossAxisCount = 6; aspectRatio = 1.05; }
            else if (screenWidth > 800) { crossAxisCount = 4; aspectRatio = 1.05; }
            else if (screenWidth > 600) { crossAxisCount = 3; aspectRatio = 1.0; }

            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount, crossAxisSpacing: 20, mainAxisSpacing: 20, childAspectRatio: aspectRatio,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final subCategory = filtered[index];
                  return _staggeredAnim(
                    index,
                    CustomGridCard(
                      title: subCategory.name,
                      imageBase64: subCategory.imageUrl,
                      fallbackIcon: Icons.account_tree,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => BlocProvider(
                            create: (_) => di.sl<DepartmentBloc>(),
                            child: LocationsScreen(subCategory: subCategory),
                          ),
                        ));
                      },
                    ),
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}