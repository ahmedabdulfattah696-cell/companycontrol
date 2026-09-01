import 'package:company_control/core/bloc_core/language/language_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

// ==========================================
// تسجيل التبعيات (Dependency Injection)
// ==========================================

// 1. استيراد البلوك
import 'features/department_manager/presentation/bloc/department_bloc.dart';

// 2. استيراد حالات الاستخدام (Use Cases)
import 'features/department_manager/domain/usecases/add_location_usecase.dart';
import 'features/department_manager/domain/usecases/get_categories_usecase.dart';
import 'features/department_manager/domain/usecases/get_locations_usecase.dart';
import 'features/department_manager/domain/usecases/get_sub_categories_usecase.dart';
import 'features/department_manager/domain/usecases/sync_unsaved_data_usecase.dart';

// 3. استيراد المستودع ومصادر البيانات
import 'features/department_manager/domain/repositories/department_repository.dart';
import 'features/department_manager/data/repositories/department_repository_impl.dart';
import 'features/department_manager/data/datasources/local_data_source.dart';
import 'features/department_manager/data/datasources/remote_data_source.dart';

// 4. استيراد الشبكة
import 'core/network/network_info.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! External - يتعين تسجيل المصادر الخارجية أولاً
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  //! Global / Core
  // تسجيل LanguageBloc (إذا احتاج SharedPreferences مررناها أعلاه)
  sl.registerFactory(() => LanguageBloc());

  //! Features - Department Manager

  // 1. Bloc
  sl.registerFactory(
        () => DepartmentBloc(
      getCategoriesUseCase: sl(),
      getSubCategoriesUseCase: sl(),
      getLocationsUseCase: sl(),
      addLocationUseCase: sl(),
      syncUnsavedDataUseCase: sl(),
    ),
  );

  // 2. Use Cases
  sl.registerLazySingleton(() => GetCategoriesUseCase(sl()));
  sl.registerLazySingleton(() => GetSubCategoriesUseCase(sl()));
  sl.registerLazySingleton(() => GetLocationsUseCase(sl()));
  sl.registerLazySingleton(() => AddLocationUseCase(sl()));
  sl.registerLazySingleton(() => SyncUnsavedDataUseCase(sl()));

  // 3. Repository
  sl.registerLazySingleton<DepartmentRepository>(
        () => DepartmentRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
    ),
  );

  // 4. Data Sources
  sl.registerLazySingleton<DepartmentLocalDataSource>(
        () => DepartmentLocalDataSourceImpl(),
  );

  sl.registerLazySingleton<DepartmentRemoteDataSource>(
        () => DepartmentRemoteDataSourceImpl(firestore: sl()),
  );
}