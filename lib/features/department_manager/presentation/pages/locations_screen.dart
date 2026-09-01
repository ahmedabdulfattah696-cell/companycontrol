import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:company_control/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:company_control/features/department_manager/domain/entities/sub_category.dart';
import 'package:company_control/features/department_manager/presentation/bloc/department_bloc.dart';
import 'package:company_control/features/department_manager/presentation/bloc/department_event.dart';
import 'package:company_control/features/department_manager/presentation/bloc/department_state.dart';
import 'package:company_control/core/bloc_core/language/language_bloc.dart';
import 'package:company_control/core/bloc_core/language/language_event.dart';

import 'employees_screen.dart';

class LocationsScreen extends StatefulWidget {
  final SubCategoryEntity subCategory;
  const LocationsScreen({super.key, required this.subCategory});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> with AutomaticKeepAliveClientMixin {
  
  static const Color _warmPrimary = Color(0xFFD84315);
  
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    context.read<DepartmentBloc>().add(GetLocationsEvent(widget.subCategory.id));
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
            Text('${l10n.locations}', style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 2),
            Text(widget.subCategory.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.blueGrey)),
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
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    elevation: 1,
                    borderRadius: BorderRadius.circular(12),
                    child: TextField(
                      decoration: InputDecoration(hintText: l10n.searchCategory, prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_list_rounded),
                  label: const SizedBox.shrink(),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                )
              ],
            ),
          ),
        ),
      ),
      body: BlocBuilder<DepartmentBloc, DepartmentState>(
        buildWhen: (previous, current) => current is! OperationSuccess,
        builder: (context, state) {
          if (state is DepartmentLoading) return const Center(child: CircularProgressIndicator(color: _warmPrimary));
          if (state is DepartmentError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red, fontFamily: 'Cairo')));

          if (state is LocationsLoaded) {
            if (state.locations.isEmpty) return Center(child: Text(l10n.noLocationsInDept, style: const TextStyle(fontSize: 18, fontFamily: 'Cairo', color: Colors.blueGrey)));

            final double screenWidth = MediaQuery.of(context).size.width;
            int crossAxisCount = 2; double aspectRatio = 0.78;
            if (screenWidth > 1200) { crossAxisCount = 6; aspectRatio = 0.95; }
            else if (screenWidth > 800) { crossAxisCount = 4; aspectRatio = 0.95; }
            else if (screenWidth > 600) { crossAxisCount = 3; aspectRatio = 0.9; }

            return RefreshIndicator(
              onRefresh: () async { context.read<DepartmentBloc>().add(GetLocationsEvent(widget.subCategory.id)); await Future.delayed(const Duration(milliseconds: 600)); },
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount, crossAxisSpacing: 20, mainAxisSpacing: 20, childAspectRatio: aspectRatio,
                ),
                itemCount: state.locations.length,
                itemBuilder: (context, index) {
                  final location = state.locations[index];

                  return _staggeredAnim(
                    index,
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => EmployeesScreen(subCategory: widget.subCategory, locationId: location.id, locationName: location.name),
                        ));
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: _warmPrimary.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 8))],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 4,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [Color(0xFFFFFBF6), Color(0xFFFFF3E8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.location_on_rounded, size: 48, color: _warmPrimary),
                                    const SizedBox(height: 8),
                                    Text(location.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: _warmPrimary), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.all(14.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Lat ${location.latitude.toStringAsFixed(3)}', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey.shade600, fontSize: 12)),
                                        const SizedBox(height: 6),
                                        Text('Lng ${location.longitude.toStringAsFixed(3)}', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey.shade600, fontSize: 12)),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () async {
                                            final Uri googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=${location.latitude},${location.longitude}');
                                            if (await canLaunchUrl(googleMapsUrl)) { await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication); }
                                          },
                                          icon: Icon(Icons.map_rounded, color: _warmPrimary),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          onPressed: () {
                                            Navigator.push(context, MaterialPageRoute(builder: (_) => EmployeesScreen(subCategory: widget.subCategory, locationId: location.id, locationName: location.name)));
                                          },
                                          icon: Icon(Icons.group, color: Colors.blueGrey.shade700),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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