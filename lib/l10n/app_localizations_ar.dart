// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'نظام إدارة الشركة';

  @override
  String get categories => 'القسم الرئيسي';

  @override
  String get changeLanguage => 'تغيير اللغة';

  @override
  String get subCategories => 'القسم الفرعي';

  @override
  String get locations => 'المواقع';

  @override
  String get addLocation => 'إضافة موقع جديد';

  @override
  String get locationName => 'اسم الموقع';

  @override
  String get latitude => 'خط العرض (Lat)';

  @override
  String get longitude => 'خط الطول (Lng)';

  @override
  String get save => 'حفظ';

  @override
  String get syncData => 'مزامنة البيانات';

  @override
  String get noData => 'لا توجد بيانات متاحة';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get loginTitle => 'تسجيل الدخول للنظام 🔐';

  @override
  String get loginSubtitle => 'أدخل بريدك الإلكتروني وكلمة المرور للمتابعة';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get invalidEmailError => 'الرجاء إدخال بريد إلكتروني صالح';

  @override
  String get emptyPasswordError => 'الرجاء إدخال كلمة المرور';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get noAccountRegisterNow => 'ليس لديك شركة مسجلة؟ انقر هنا لإنشاء حساب جديد 🚀';

  @override
  String get noCompanyFoundError => 'لم يتم العثور على شركة مرتبطة بهذا الحساب';

  @override
  String get loginSuccess => 'تم تسجيل الدخول بنجاح، أهلاً بك!';

  @override
  String get loginFailed => 'فشل تسجيل الدخول';

  @override
  String get userNotFoundError => 'المستخدم غير موجود.';

  @override
  String get wrongPasswordError => 'كلمة المرور غير صحيحة.';

  @override
  String get genericError => 'حدث خطأ: ';

  @override
  String get registerNewCompany => 'تسجيل شركة جديدة 🏢';

  @override
  String get enterCompanyData => 'أدخل بيانات شركتك لإرسال رمز التحقق إلى بريدك';

  @override
  String get companyName => 'اسم الشركة';

  @override
  String get adminEmail => 'البريد الإلكتروني للأدمن';

  @override
  String get phoneNumberOptional => 'رقم الهاتف (اختياري)';

  @override
  String get continueAndSendOtp => 'متابعة وإرسال رمز التحقق';

  @override
  String get enterOtp => 'أدخل رمز التحقق (OTP) 🔑';

  @override
  String get otpSentTo => 'تم إرسال الرمز إلى:\n';

  @override
  String get enter6DigitOtp => 'أدخل الرمز المكون من 6 أرقام';

  @override
  String get confirmOtpAndRegister => 'تأكيد الرمز وإتمام التسجيل';

  @override
  String get editEmailOrResend => 'تعديل البريد الإلكتروني أو إعادة الإرسال';

  @override
  String get pleaseEnterCompanyName => 'الرجاء إدخال اسم الشركة';

  @override
  String get passwordMin6Chars => 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';

  @override
  String get pleaseEnterOtp => 'الرجاء إدخال رمز التحقق';

  @override
  String get incorrectOtp => 'رمز التحقق غير صحيح، حاول مرة أخرى';

  @override
  String get otpSentSuccess => 'تم إرسال رمز التحقق بنجاح إلى بريدك الإلكتروني ✉️';

  @override
  String get emailSendFailed => 'فشل إرسال البريد: ';

  @override
  String get connectionError => 'حدث خطأ في الاتصال: ';

  @override
  String get registrationSuccess => 'تم تأكيد البريد وتسجيل الشركة بنجاح!';

  @override
  String get authError => 'خطأ في المصادقة: ';

  @override
  String get emailAlreadyInUse => 'البريد الإلكتروني مستخدم مسبقاً لحساب آخر.';

  @override
  String get weakPassword => 'كلمة المرور ضعيفة جداً.';

  @override
  String get unexpectedError => 'خطأ غير متوقع: ';

  @override
  String get dashboardProtectionSetup => 'إعداد حماية لوحة التحكم 🔐';

  @override
  String get firstTimeAdminSetup => 'هذه أول مرة تدخل فيها للإدارة، يرجى تعيين اسم مستخدم وكلمة مرور لحماية لوحة التحكم.';

  @override
  String get dashboardUsername => 'اسم المستخدم للوحة التحكم';

  @override
  String get dashboardPassword => 'كلمة المرور للوحة التحكم';

  @override
  String get requiredField => 'مطلوب';

  @override
  String get min4Chars => 'يجب أن تكون 4 أحرف/أرقام على الأقل';

  @override
  String get cancel => 'إلغاء';

  @override
  String get saveAndEnter => 'حفظ ودخول';

  @override
  String get adminLoginTitle => 'تسجيل الدخول للإدارة 🛡️';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get invalidUsernameOrPassword => 'اسم المستخدم أو كلمة المرور غير صحيحة!';

  @override
  String get enter => 'دخول';

  @override
  String get displayDataTitle => 'عرض البيانات';

  @override
  String get generalDataDisplayMsg => 'هنا سيتم عرض البيانات العامة للشركة';

  @override
  String get enterDashboardAdminOnly => 'الدخول إلى لوحة التحكم (للمدير فقط)';

  @override
  String get dashboardAndManagement => 'لوحة التحكم والإدارة';

  @override
  String get employees => 'الموظفين';

  @override
  String get errorCompanyNotFound => 'خطأ: لم يتم التعرف على الشركة';

  @override
  String get addSuccess => 'تمت الإضافة بنجاح';

  @override
  String get editSuccess => 'تم التعديل بنجاح';

  @override
  String get errorOccurred => 'حدث خطأ: ';

  @override
  String get pleaseSelectSubCategoryFirst => 'الرجاء اختيار القسم الفرعي أولاً';

  @override
  String get importEmployeesSuccess => 'تم استيراد الموظفين بنجاح!';

  @override
  String get fileEmptyOrInvalid => 'الملف فارغ أو لا يحتوي على بيانات صالحة.';

  @override
  String get confirmDelete => 'تأكيد الحذف';

  @override
  String get areYouSureDelete => 'هل أنت متأكد من حذف هذا العنصر؟';

  @override
  String get delete => 'حذف';

  @override
  String get deleteSuccess => 'تم الحذف بنجاح';

  @override
  String get addNew => 'إضافة جديد';

  @override
  String get editData => 'تعديل البيانات';

  @override
  String get itemName => 'الاسم';

  @override
  String get imageOptional => 'صورة (اختياري)';

  @override
  String get updateData => 'تحديث البيانات';

  @override
  String get cancelEdit => 'إلغاء التعديل';

  @override
  String get listTitle => 'القائمة';

  @override
  String get noDataAddedYet => 'لا توجد بيانات مضافة بعد';

  @override
  String get selectMainCategory => 'اختر القسم الرئيسي';

  @override
  String get selectSubCategory => 'اختر القسم الفرعي';

  @override
  String get noLocationGeneral => 'لا يوجد موقع (عام)';

  @override
  String get selectLocationOptional => 'اختر الموقع (اختياري)';

  @override
  String get jobTitle => 'المسمى الوظيفي';

  @override
  String get employee => 'موظف';

  @override
  String get supervisor => 'مشرف';

  @override
  String get manager => 'مدير';

  @override
  String get engineer => 'مهندس';

  @override
  String get assistantEngineer => 'مساعد مهندس';

  @override
  String get mapSelection => 'تحديد من الخريطة';

  @override
  String get salary => 'الراتب';

  @override
  String get hiringDate => 'تاريخ التعيين';

  @override
  String get contractYears => 'مدة العقد (سنوات)';

  @override
  String get pleaseSelectMainCategory => 'الرجاء اختيار قسم رئيسي';

  @override
  String get pleaseSelectSubCategory => 'الرجاء اختيار قسم فرعي';

  @override
  String get pleaseEnterName => 'الرجاء إدخال الاسم';

  @override
  String get importFromExcel => 'استيراد من Excel 📊';

  @override
  String get searchCategory => 'ابحث عن قسم...';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get noEmployeesInDept => 'لا يوجد موظفون مسجلون في هذا القسم';

  @override
  String get noLocationsInDept => 'لم يتم تعيين مواقع لهذا القسم';

  @override
  String get viewMap => 'عرض الخريطة';

  @override
  String get employeesOf => 'موظفي: ';

  @override
  String get staffOf => 'طاقم عمل: ';

  @override
  String get noEmployeesInLocation => 'لم يتم تعيين موظفين لهذا الموقع';
}
