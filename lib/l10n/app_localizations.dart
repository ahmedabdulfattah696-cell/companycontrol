import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Control System'**
  String get appTitle;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Main Section'**
  String get categories;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @subCategories.
  ///
  /// In en, this message translates to:
  /// **'Sub Section'**
  String get subCategories;

  /// No description provided for @locations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// No description provided for @addLocation.
  ///
  /// In en, this message translates to:
  /// **'Add New Location'**
  String get addLocation;

  /// No description provided for @locationName.
  ///
  /// In en, this message translates to:
  /// **'Location Name'**
  String get locationName;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude (Lat)'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude (Lng)'**
  String get longitude;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @syncData.
  ///
  /// In en, this message translates to:
  /// **'Sync Data'**
  String get syncData;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login to System 🔐'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and password to continue'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @invalidEmailError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get invalidEmailError;

  /// No description provided for @emptyPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get emptyPasswordError;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @noAccountRegisterNow.
  ///
  /// In en, this message translates to:
  /// **'No registered company? Create an account 🚀'**
  String get noAccountRegisterNow;

  /// No description provided for @noCompanyFoundError.
  ///
  /// In en, this message translates to:
  /// **'No company found associated with this account'**
  String get noCompanyFoundError;

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Login successful, Welcome!'**
  String get loginSuccess;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginFailed;

  /// No description provided for @userNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'User not found.'**
  String get userNotFoundError;

  /// No description provided for @wrongPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password.'**
  String get wrongPasswordError;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred: '**
  String get genericError;

  /// No description provided for @registerNewCompany.
  ///
  /// In en, this message translates to:
  /// **'Register New Company 🏢'**
  String get registerNewCompany;

  /// No description provided for @enterCompanyData.
  ///
  /// In en, this message translates to:
  /// **'Enter your company data to receive OTP'**
  String get enterCompanyData;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName;

  /// No description provided for @adminEmail.
  ///
  /// In en, this message translates to:
  /// **'Admin Email'**
  String get adminEmail;

  /// No description provided for @phoneNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (Optional)'**
  String get phoneNumberOptional;

  /// No description provided for @continueAndSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Continue & Send OTP'**
  String get continueAndSendOtp;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP 🔑'**
  String get enterOtp;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'OTP has been sent to:\n'**
  String get otpSentTo;

  /// No description provided for @enter6DigitOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit OTP'**
  String get enter6DigitOtp;

  /// No description provided for @confirmOtpAndRegister.
  ///
  /// In en, this message translates to:
  /// **'Confirm OTP & Register'**
  String get confirmOtpAndRegister;

  /// No description provided for @editEmailOrResend.
  ///
  /// In en, this message translates to:
  /// **'Edit Email or Resend'**
  String get editEmailOrResend;

  /// No description provided for @pleaseEnterCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Please enter company name'**
  String get pleaseEnterCompanyName;

  /// No description provided for @passwordMin6Chars.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMin6Chars;

  /// No description provided for @pleaseEnterOtp.
  ///
  /// In en, this message translates to:
  /// **'Please enter OTP'**
  String get pleaseEnterOtp;

  /// No description provided for @incorrectOtp.
  ///
  /// In en, this message translates to:
  /// **'Incorrect OTP, please try again'**
  String get incorrectOtp;

  /// No description provided for @otpSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'OTP sent successfully ✉️'**
  String get otpSentSuccess;

  /// No description provided for @emailSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send email: '**
  String get emailSendFailed;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error: '**
  String get connectionError;

  /// No description provided for @registrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registered successfully!'**
  String get registrationSuccess;

  /// No description provided for @authError.
  ///
  /// In en, this message translates to:
  /// **'Auth Error: '**
  String get authError;

  /// No description provided for @emailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'Email is already in use.'**
  String get emailAlreadyInUse;

  /// No description provided for @weakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak.'**
  String get weakPassword;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error: '**
  String get unexpectedError;

  /// No description provided for @dashboardProtectionSetup.
  ///
  /// In en, this message translates to:
  /// **'Dashboard Security Setup 🔐'**
  String get dashboardProtectionSetup;

  /// No description provided for @firstTimeAdminSetup.
  ///
  /// In en, this message translates to:
  /// **'First time access. Please set admin username and password.'**
  String get firstTimeAdminSetup;

  /// No description provided for @dashboardUsername.
  ///
  /// In en, this message translates to:
  /// **'Dashboard Username'**
  String get dashboardUsername;

  /// No description provided for @dashboardPassword.
  ///
  /// In en, this message translates to:
  /// **'Dashboard Password'**
  String get dashboardPassword;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @min4Chars.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 4 chars/digits'**
  String get min4Chars;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @saveAndEnter.
  ///
  /// In en, this message translates to:
  /// **'Save & Enter'**
  String get saveAndEnter;

  /// No description provided for @adminLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Login 🛡️'**
  String get adminLoginTitle;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @invalidUsernameOrPassword.
  ///
  /// In en, this message translates to:
  /// **'Invalid username or password!'**
  String get invalidUsernameOrPassword;

  /// No description provided for @enter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get enter;

  /// No description provided for @displayDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Display'**
  String get displayDataTitle;

  /// No description provided for @generalDataDisplayMsg.
  ///
  /// In en, this message translates to:
  /// **'General company data will be displayed here'**
  String get generalDataDisplayMsg;

  /// No description provided for @enterDashboardAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Enter Dashboard (Admin Only)'**
  String get enterDashboardAdminOnly;

  /// No description provided for @dashboardAndManagement.
  ///
  /// In en, this message translates to:
  /// **'Dashboard & Management'**
  String get dashboardAndManagement;

  /// No description provided for @employees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employees;

  /// No description provided for @errorCompanyNotFound.
  ///
  /// In en, this message translates to:
  /// **'Error: Company not found'**
  String get errorCompanyNotFound;

  /// No description provided for @addSuccess.
  ///
  /// In en, this message translates to:
  /// **'Added successfully'**
  String get addSuccess;

  /// No description provided for @editSuccess.
  ///
  /// In en, this message translates to:
  /// **'Updated successfully'**
  String get editSuccess;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'Error occurred: '**
  String get errorOccurred;

  /// No description provided for @pleaseSelectSubCategoryFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select a sub-category first'**
  String get pleaseSelectSubCategoryFirst;

  /// No description provided for @importEmployeesSuccess.
  ///
  /// In en, this message translates to:
  /// **'Employees imported successfully!'**
  String get importEmployeesSuccess;

  /// No description provided for @fileEmptyOrInvalid.
  ///
  /// In en, this message translates to:
  /// **'File is empty or invalid.'**
  String get fileEmptyOrInvalid;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDelete;

  /// No description provided for @areYouSureDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this?'**
  String get areYouSureDelete;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deleted successfully'**
  String get deleteSuccess;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add New'**
  String get addNew;

  /// No description provided for @editData.
  ///
  /// In en, this message translates to:
  /// **'Edit Data'**
  String get editData;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get itemName;

  /// No description provided for @imageOptional.
  ///
  /// In en, this message translates to:
  /// **'Image (Optional)'**
  String get imageOptional;

  /// No description provided for @updateData.
  ///
  /// In en, this message translates to:
  /// **'Update Data'**
  String get updateData;

  /// No description provided for @cancelEdit.
  ///
  /// In en, this message translates to:
  /// **'Cancel Edit'**
  String get cancelEdit;

  /// No description provided for @listTitle.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listTitle;

  /// No description provided for @noDataAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No data added yet'**
  String get noDataAddedYet;

  /// No description provided for @selectMainCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Main Category'**
  String get selectMainCategory;

  /// No description provided for @selectSubCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Sub Category'**
  String get selectSubCategory;

  /// No description provided for @noLocationGeneral.
  ///
  /// In en, this message translates to:
  /// **'No Location (General)'**
  String get noLocationGeneral;

  /// No description provided for @selectLocationOptional.
  ///
  /// In en, this message translates to:
  /// **'Select Location (Optional)'**
  String get selectLocationOptional;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job Title'**
  String get jobTitle;

  /// No description provided for @employee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @supervisor.
  ///
  /// In en, this message translates to:
  /// **'Supervisor'**
  String get supervisor;

  /// No description provided for @manager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get manager;

  /// No description provided for @engineer.
  ///
  /// In en, this message translates to:
  /// **'Engineer'**
  String get engineer;

  /// No description provided for @assistantEngineer.
  ///
  /// In en, this message translates to:
  /// **'Assistant Engineer'**
  String get assistantEngineer;

  /// No description provided for @mapSelection.
  ///
  /// In en, this message translates to:
  /// **'Select from Map'**
  String get mapSelection;

  /// No description provided for @salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// No description provided for @hiringDate.
  ///
  /// In en, this message translates to:
  /// **'Hiring Date'**
  String get hiringDate;

  /// No description provided for @contractYears.
  ///
  /// In en, this message translates to:
  /// **'Contract Years'**
  String get contractYears;

  /// No description provided for @pleaseSelectMainCategory.
  ///
  /// In en, this message translates to:
  /// **'Please select main category'**
  String get pleaseSelectMainCategory;

  /// No description provided for @pleaseSelectSubCategory.
  ///
  /// In en, this message translates to:
  /// **'Please select sub-category'**
  String get pleaseSelectSubCategory;

  /// No description provided for @pleaseEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get pleaseEnterName;

  /// No description provided for @importFromExcel.
  ///
  /// In en, this message translates to:
  /// **'Import from Excel 📊'**
  String get importFromExcel;

  /// No description provided for @searchCategory.
  ///
  /// In en, this message translates to:
  /// **'Search for a category...'**
  String get searchCategory;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// No description provided for @noEmployeesInDept.
  ///
  /// In en, this message translates to:
  /// **'No employees registered in this department'**
  String get noEmployeesInDept;

  /// No description provided for @noLocationsInDept.
  ///
  /// In en, this message translates to:
  /// **'No locations assigned to this department'**
  String get noLocationsInDept;

  /// No description provided for @viewMap.
  ///
  /// In en, this message translates to:
  /// **'View Map'**
  String get viewMap;

  /// No description provided for @employeesOf.
  ///
  /// In en, this message translates to:
  /// **'Employees of: '**
  String get employeesOf;

  /// No description provided for @staffOf.
  ///
  /// In en, this message translates to:
  /// **'Staff of: '**
  String get staffOf;

  /// No description provided for @noEmployeesInLocation.
  ///
  /// In en, this message translates to:
  /// **'No employees assigned to this location'**
  String get noEmployeesInLocation;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
