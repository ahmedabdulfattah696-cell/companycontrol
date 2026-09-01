import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:company_control/core/errors/failures.dart';
import 'package:company_control/features/department_manager/domain/usecases/add_location_usecase.dart';
import 'package:company_control/features/department_manager/domain/usecases/get_categories_usecase.dart';
import 'package:company_control/features/department_manager/domain/usecases/get_locations_usecase.dart';
import 'package:company_control/features/department_manager/domain/usecases/get_sub_categories_usecase.dart';
import 'package:company_control/features/department_manager/domain/usecases/sync_unsaved_data_usecase.dart';

import 'department_event.dart';
import 'department_state.dart';

class DepartmentBloc extends Bloc<DepartmentEvent, DepartmentState> {
  final GetCategoriesUseCase getCategoriesUseCase;
  final GetSubCategoriesUseCase getSubCategoriesUseCase;
  final GetLocationsUseCase getLocationsUseCase;
  final AddLocationUseCase addLocationUseCase;
  final SyncUnsavedDataUseCase syncUnsavedDataUseCase;

  DepartmentBloc({
    required this.getCategoriesUseCase,
    required this.getSubCategoriesUseCase,
    required this.getLocationsUseCase,
    required this.addLocationUseCase,
    required this.syncUnsavedDataUseCase,
  }) : super(DepartmentInitial()) {

    // 1. جلب الأقسام الرئيسية
    on<GetCategoriesEvent>((event, emit) async {
      // التحقق: إذا كانت البيانات محملة مسبقاً، لا نظهر Loading لمنع وميض الشاشة
      if (state is! CategoriesLoaded) {
        emit(DepartmentLoading());
      }

      final failureOrCategories = await getCategoriesUseCase();
      failureOrCategories.fold(
            (failure) => emit(DepartmentError(_mapFailureToMessage(failure))),
            (categories) => emit(CategoriesLoaded(categories)),
      );
    });

    // 2. جلب الأقسام الفرعية
    on<GetSubCategoriesEvent>((event, emit) async {
      emit(DepartmentLoading());
      final failureOrSubCategories = await getSubCategoriesUseCase(event.categoryId);
      failureOrSubCategories.fold(
            (failure) => emit(DepartmentError(_mapFailureToMessage(failure))),
            (subCategories) => emit(SubCategoriesLoaded(subCategories)),
      );
    });

    // 3. جلب مواقع العمل
    on<GetLocationsEvent>((event, emit) async {
      emit(DepartmentLoading());
      final failureOrLocations = await getLocationsUseCase(event.subCategoryId);
      failureOrLocations.fold(
            (failure) => emit(DepartmentError(_mapFailureToMessage(failure))),
            (locations) => emit(LocationsLoaded(locations)),
      );
    });

    // 4. إضافة موقع جديد
    on<AddLocationEvent>((event, emit) async {
      emit(DepartmentLoading());
      final failureOrSuccess = await addLocationUseCase(event.location);
      failureOrSuccess.fold(
            (failure) => emit(DepartmentError(_mapFailureToMessage(failure))),
            (_) => emit(const OperationSuccess('تم إضافة الموقع بنجاح')),
      );
    });

    // 5. مزامنة البيانات
    on<SyncDataEvent>((event, emit) async {
      emit(DepartmentLoading());
      final failureOrSuccess = await syncUnsavedDataUseCase();
      failureOrSuccess.fold(
            (failure) => emit(DepartmentError(_mapFailureToMessage(failure))),
            (_) => emit(const OperationSuccess('تمت المزامنة بنجاح')),
      );
    });
  }

  // دالة مساعدة لتحويل الأخطاء إلى نصوص مقروءة
  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure:
        return failure.message;
      case CacheFailure:
        return failure.message;
      case NetworkFailure:
        return failure.message;
      default:
        return 'حدث خطأ غير متوقع';
    }
  }
}