import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sw.dart';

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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('sw')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'KIMARA ISLAMIC CENTRE'**
  String get appTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSwahili.
  ///
  /// In en, this message translates to:
  /// **'Kiswahili'**
  String get languageSwahili;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Staff: school email and password. Parents: guardian email or your child\'s admission number.'**
  String get signInSubtitle;

  /// No description provided for @signInHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'School information system'**
  String get signInHeroTitle;

  /// No description provided for @signInHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Kimara Islamic Centre is the platform. Sign in with credentials issued by your school.'**
  String get signInHeroSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @loginIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Email or admission number'**
  String get loginIdentifier;

  /// No description provided for @loginIdentifierRequired.
  ///
  /// In en, this message translates to:
  /// **'Email or admission number is required'**
  String get loginIdentifierRequired;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @authenticatorCode.
  ///
  /// In en, this message translates to:
  /// **'Authenticator code'**
  String get authenticatorCode;

  /// No description provided for @authenticatorCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Authenticator code is required'**
  String get authenticatorCodeRequired;

  /// No description provided for @mfaPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your authenticator code to continue.'**
  String get mfaPrompt;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @verifyAndSignIn.
  ///
  /// In en, this message translates to:
  /// **'Verify & sign in'**
  String get verifyAndSignIn;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchErp.
  ///
  /// In en, this message translates to:
  /// **'Search ERP'**
  String get searchErp;

  /// No description provided for @searchStudentsPages.
  ///
  /// In en, this message translates to:
  /// **'Search students, pages, modules…'**
  String get searchStudentsPages;

  /// No description provided for @quickSearch.
  ///
  /// In en, this message translates to:
  /// **'Quick search…'**
  String get quickSearch;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @allModules.
  ///
  /// In en, this message translates to:
  /// **'All modules'**
  String get allModules;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navAllModules.
  ///
  /// In en, this message translates to:
  /// **'All modules'**
  String get navAllModules;

  /// No description provided for @navWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get navWorkspace;

  /// No description provided for @navFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get navFavorites;

  /// No description provided for @navLeadership.
  ///
  /// In en, this message translates to:
  /// **'Leadership'**
  String get navLeadership;

  /// No description provided for @navExtraAccess.
  ///
  /// In en, this message translates to:
  /// **'Extra access'**
  String get navExtraAccess;

  /// No description provided for @navPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get navPlatform;

  /// No description provided for @navSchools.
  ///
  /// In en, this message translates to:
  /// **'Schools'**
  String get navSchools;

  /// No description provided for @navHeadmaster.
  ///
  /// In en, this message translates to:
  /// **'Headmaster'**
  String get navHeadmaster;

  /// No description provided for @navHr.
  ///
  /// In en, this message translates to:
  /// **'HR'**
  String get navHr;

  /// No description provided for @navFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get navFinance;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get navStudents;

  /// No description provided for @navParents.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get navParents;

  /// No description provided for @navAcademics.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get navAcademics;

  /// No description provided for @navBoarding.
  ///
  /// In en, this message translates to:
  /// **'Boarding'**
  String get navBoarding;

  /// No description provided for @navTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get navTransport;

  /// No description provided for @navHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get navHealth;

  /// No description provided for @navSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get navSecurity;

  /// No description provided for @navDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get navDiscipline;

  /// No description provided for @navKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get navKitchen;

  /// No description provided for @navWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get navWorkflow;

  /// No description provided for @navComms.
  ///
  /// In en, this message translates to:
  /// **'Comms'**
  String get navComms;

  /// No description provided for @navCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get navCommunication;

  /// No description provided for @navAutomation.
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get navAutomation;

  /// No description provided for @navAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Admissions'**
  String get navAdmissions;

  /// No description provided for @navStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get navStaff;

  /// No description provided for @navHumanResources.
  ///
  /// In en, this message translates to:
  /// **'Human resources'**
  String get navHumanResources;

  /// No description provided for @navTimetableStatus.
  ///
  /// In en, this message translates to:
  /// **'Timetable status'**
  String get navTimetableStatus;

  /// No description provided for @navEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get navEmployees;

  /// No description provided for @navPayroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get navPayroll;

  /// No description provided for @navAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get navAttendance;

  /// No description provided for @navLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get navLeave;

  /// No description provided for @navSelfService.
  ///
  /// In en, this message translates to:
  /// **'Self service'**
  String get navSelfService;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @approvals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get approvals;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Theme: {mode} (tap to change)'**
  String themeTooltip(String mode);

  /// No description provided for @appearanceSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSettingsTitle;

  /// No description provided for @appearanceSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Light, dark, or follow your device setting'**
  String get appearanceSettingsSubtitle;

  /// No description provided for @appearanceColorSchemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Color scheme'**
  String get appearanceColorSchemeTitle;

  /// No description provided for @appearanceColorSchemeHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to every page, role workspace, and dialog in School ERP.'**
  String get appearanceColorSchemeHint;

  /// No description provided for @appearanceBrandColorsHint.
  ///
  /// In en, this message translates to:
  /// **'Set your school primary and accent colors for buttons, highlights, and the portal header.'**
  String get appearanceBrandColorsHint;

  /// No description provided for @schoolBrandColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'School brand colors'**
  String get schoolBrandColorsTitle;

  /// No description provided for @schoolBrandColorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize portal accent colors for your school'**
  String get schoolBrandColorsSubtitle;

  /// No description provided for @schoolBrandColorsPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand palette'**
  String get schoolBrandColorsPickTitle;

  /// No description provided for @schoolBrandColorsPickHint.
  ///
  /// In en, this message translates to:
  /// **'Choose colors that match your school identity. Changes apply immediately after saving.'**
  String get schoolBrandColorsPickHint;

  /// No description provided for @schoolBrandColorsPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary color'**
  String get schoolBrandColorsPrimary;

  /// No description provided for @schoolBrandColorsPrimaryHint.
  ///
  /// In en, this message translates to:
  /// **'Buttons, links, and highlights'**
  String get schoolBrandColorsPrimaryHint;

  /// No description provided for @schoolBrandColorsSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary color'**
  String get schoolBrandColorsSecondary;

  /// No description provided for @schoolBrandColorsSecondaryHint.
  ///
  /// In en, this message translates to:
  /// **'Accents and secondary actions'**
  String get schoolBrandColorsSecondaryHint;

  /// No description provided for @schoolBrandColorsPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get schoolBrandColorsPreviewTitle;

  /// No description provided for @schoolBrandColorsPreviewHeader.
  ///
  /// In en, this message translates to:
  /// **'School portal header'**
  String get schoolBrandColorsPreviewHeader;

  /// No description provided for @schoolBrandColorsPreviewButton.
  ///
  /// In en, this message translates to:
  /// **'Primary action'**
  String get schoolBrandColorsPreviewButton;

  /// No description provided for @schoolBrandColorsPreviewOutline.
  ///
  /// In en, this message translates to:
  /// **'Secondary'**
  String get schoolBrandColorsPreviewOutline;

  /// No description provided for @schoolBrandColorsPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Logo and school name branding are configured under Institution profile.'**
  String get schoolBrandColorsPreviewNote;

  /// No description provided for @schoolBrandColorsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get schoolBrandColorsReset;

  /// No description provided for @schoolBrandColorsSaved.
  ///
  /// In en, this message translates to:
  /// **'School brand colors saved'**
  String get schoolBrandColorsSaved;

  /// No description provided for @schoolBrandColorsInvalidHex.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid hex color (e.g. #2563EB)'**
  String get schoolBrandColorsInvalidHex;

  /// No description provided for @brandCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand & appearance'**
  String get brandCenterTitle;

  /// No description provided for @brandCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Portal identity, colors, accessibility, and theme — aligned with enterprise white-label standards'**
  String get brandCenterSubtitle;

  /// No description provided for @brandIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'Portal identity'**
  String get brandIdentityTitle;

  /// No description provided for @brandIdentityHint.
  ///
  /// In en, this message translates to:
  /// **'Display name shown in the portal header, login screen, and browser tab.'**
  String get brandIdentityHint;

  /// No description provided for @brandPortalNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Portal display name'**
  String get brandPortalNameLabel;

  /// No description provided for @brandPortalNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Green Valley Academy'**
  String get brandPortalNameHint;

  /// No description provided for @brandManageLogo.
  ///
  /// In en, this message translates to:
  /// **'Manage logo & institution profile'**
  String get brandManageLogo;

  /// No description provided for @brandPalettePresetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Curated palettes'**
  String get brandPalettePresetsTitle;

  /// No description provided for @brandPalettePresetsHint.
  ///
  /// In en, this message translates to:
  /// **'Start from a proven school-friendly palette, then fine-tune below.'**
  String get brandPalettePresetsHint;

  /// No description provided for @brandContrastOnPrimary.
  ///
  /// In en, this message translates to:
  /// **'White on primary'**
  String get brandContrastOnPrimary;

  /// No description provided for @brandContrastDarkOnPrimary.
  ///
  /// In en, this message translates to:
  /// **'Dark text on primary'**
  String get brandContrastDarkOnPrimary;

  /// No description provided for @brandContrastWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Low contrast primary'**
  String get brandContrastWarningTitle;

  /// No description provided for @brandContrastWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'This primary color may be hard to read on buttons and headers. WCAG AA recommends at least 4.5:1 contrast for normal text.'**
  String get brandContrastWarningMessage;

  /// No description provided for @brandSaveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get brandSaveAnyway;

  /// No description provided for @brandUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get brandUnsavedTitle;

  /// No description provided for @brandUnsavedMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved brand changes. Discard them and leave?'**
  String get brandUnsavedMessage;

  /// No description provided for @brandDiscardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get brandDiscardChanges;

  /// No description provided for @brandLivePreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Live preview — actual portal chrome after save.'**
  String get brandLivePreviewHint;

  /// No description provided for @brandPreviewFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Your School Portal'**
  String get brandPreviewFallbackName;

  /// No description provided for @brandOpenCenter.
  ///
  /// In en, this message translates to:
  /// **'Open brand center'**
  String get brandOpenCenter;

  /// No description provided for @brandCenterRedirectHint.
  ///
  /// In en, this message translates to:
  /// **'Colors, logo, portal name, and light/dark theme are managed in one place.'**
  String get brandCenterRedirectHint;

  /// No description provided for @brandPresetClassicBlue.
  ///
  /// In en, this message translates to:
  /// **'Classic blue'**
  String get brandPresetClassicBlue;

  /// No description provided for @brandPresetAcademicGreen.
  ///
  /// In en, this message translates to:
  /// **'Academic green'**
  String get brandPresetAcademicGreen;

  /// No description provided for @brandPresetRoyalPurple.
  ///
  /// In en, this message translates to:
  /// **'Royal purple'**
  String get brandPresetRoyalPurple;

  /// No description provided for @brandPresetSunriseOrange.
  ///
  /// In en, this message translates to:
  /// **'Sunrise orange'**
  String get brandPresetSunriseOrange;

  /// No description provided for @brandPresetOceanTeal.
  ///
  /// In en, this message translates to:
  /// **'Ocean teal'**
  String get brandPresetOceanTeal;

  /// No description provided for @brandPresetHeritageMaroon.
  ///
  /// In en, this message translates to:
  /// **'Heritage maroon'**
  String get brandPresetHeritageMaroon;

  /// No description provided for @brandPresetMidnightNavy.
  ///
  /// In en, this message translates to:
  /// **'Midnight navy'**
  String get brandPresetMidnightNavy;

  /// No description provided for @brandPresetGoldAccent.
  ///
  /// In en, this message translates to:
  /// **'Gold accent'**
  String get brandPresetGoldAccent;

  /// No description provided for @brandDocumentsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Forms & documents'**
  String get brandDocumentsPageTitle;

  /// No description provided for @brandDocumentsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Letterhead branding for admission forms, staff forms, and gate passes'**
  String get brandDocumentsPageSubtitle;

  /// No description provided for @brandDocumentsCenterHint.
  ///
  /// In en, this message translates to:
  /// **'Configure titles, footers, and letterhead details on printed and exported PDFs.'**
  String get brandDocumentsCenterHint;

  /// No description provided for @brandDocumentsOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Configure document branding'**
  String get brandDocumentsOpenSettings;

  /// No description provided for @brandDocumentsSaved.
  ///
  /// In en, this message translates to:
  /// **'Document branding saved'**
  String get brandDocumentsSaved;

  /// No description provided for @brandDocumentsLetterheadTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared letterhead'**
  String get brandDocumentsLetterheadTitle;

  /// No description provided for @brandDocumentsLetterheadHint.
  ///
  /// In en, this message translates to:
  /// **'Shown at the top of all official PDFs. Portal colors and logo come from Brand & appearance.'**
  String get brandDocumentsLetterheadHint;

  /// No description provided for @brandDocumentsAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Letterhead address'**
  String get brandDocumentsAddressLabel;

  /// No description provided for @brandDocumentsAddressHint.
  ///
  /// In en, this message translates to:
  /// **'School postal address'**
  String get brandDocumentsAddressHint;

  /// No description provided for @brandDocumentsRegNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get brandDocumentsRegNoLabel;

  /// No description provided for @brandDocumentsRegNoHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. EMIS / school registration ID'**
  String get brandDocumentsRegNoHint;

  /// No description provided for @brandDocumentsFooterLabel.
  ///
  /// In en, this message translates to:
  /// **'Default document footer'**
  String get brandDocumentsFooterLabel;

  /// No description provided for @brandDocumentsShowLogo.
  ///
  /// In en, this message translates to:
  /// **'Show school logo on documents'**
  String get brandDocumentsShowLogo;

  /// No description provided for @brandDocumentsShowLogoHint.
  ///
  /// In en, this message translates to:
  /// **'Uses your uploaded school logo on PDF letterheads'**
  String get brandDocumentsShowLogoHint;

  /// No description provided for @brandDocumentsAdmissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Student admission forms'**
  String get brandDocumentsAdmissionTitle;

  /// No description provided for @brandDocumentsAdmissionHint.
  ///
  /// In en, this message translates to:
  /// **'Printed admission confirmation when a student is enrolled.'**
  String get brandDocumentsAdmissionHint;

  /// No description provided for @brandDocumentsStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff forms'**
  String get brandDocumentsStaffTitle;

  /// No description provided for @brandDocumentsStaffHint.
  ///
  /// In en, this message translates to:
  /// **'Employee profile and enrollment PDF exports from HR.'**
  String get brandDocumentsStaffHint;

  /// No description provided for @brandDocumentsGatePassTitle.
  ///
  /// In en, this message translates to:
  /// **'Gate passes'**
  String get brandDocumentsGatePassTitle;

  /// No description provided for @brandDocumentsGatePassHint.
  ///
  /// In en, this message translates to:
  /// **'Security gate pass PDFs for approved student leave.'**
  String get brandDocumentsGatePassHint;

  /// No description provided for @brandDocumentsFormTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Document title'**
  String get brandDocumentsFormTitleLabel;

  /// No description provided for @brandDocumentsFormFooterLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom footer (optional)'**
  String get brandDocumentsFormFooterLabel;

  /// No description provided for @brandDocumentsFormFooterHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to use the default footer above'**
  String get brandDocumentsFormFooterHint;

  /// No description provided for @brandDocumentsGatePassNoticeLabel.
  ///
  /// In en, this message translates to:
  /// **'Security notice'**
  String get brandDocumentsGatePassNoticeLabel;

  /// No description provided for @brandDocumentsPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Document preview'**
  String get brandDocumentsPreviewTitle;

  /// No description provided for @brandDocumentsPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Preview updates as you edit. Save to apply to live exports.'**
  String get brandDocumentsPreviewHint;

  /// No description provided for @brandDocumentsTabAdmission.
  ///
  /// In en, this message translates to:
  /// **'Admission'**
  String get brandDocumentsTabAdmission;

  /// No description provided for @brandDocumentsTabStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get brandDocumentsTabStaff;

  /// No description provided for @brandDocumentsTabGatePass.
  ///
  /// In en, this message translates to:
  /// **'Gate pass'**
  String get brandDocumentsTabGatePass;

  /// No description provided for @setLinkDocumentBrandingTitle.
  ///
  /// In en, this message translates to:
  /// **'Forms & documents'**
  String get setLinkDocumentBrandingTitle;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @noRecords.
  ///
  /// In en, this message translates to:
  /// **'No records'**
  String get noRecords;

  /// No description provided for @apiServerOffline.
  ///
  /// In en, this message translates to:
  /// **'API server offline'**
  String get apiServerOffline;

  /// No description provided for @renderError.
  ///
  /// In en, this message translates to:
  /// **'School ERP failed to render:\n{details}'**
  String renderError(String details);

  /// No description provided for @headmasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Headmaster'**
  String get headmasterTitle;

  /// No description provided for @headmasterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Leadership modules plus on-demand access to every school role workspace'**
  String get headmasterSubtitle;

  /// No description provided for @fullSchoolAccess.
  ///
  /// In en, this message translates to:
  /// **'Full school access'**
  String get fullSchoolAccess;

  /// No description provided for @fullSchoolAccessBody.
  ///
  /// In en, this message translates to:
  /// **'You lead from the headmaster dashboard. When you need to act in another role\'s workspace — transport, clinic, accounts, class teacher — open it from support modules below.'**
  String get fullSchoolAccessBody;

  /// No description provided for @leadershipModules.
  ///
  /// In en, this message translates to:
  /// **'Leadership modules'**
  String get leadershipModules;

  /// No description provided for @supportModules.
  ///
  /// In en, this message translates to:
  /// **'Support modules'**
  String get supportModules;

  /// No description provided for @supportModulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every operational role workspace — use when you need to step into that function'**
  String get supportModulesSubtitle;

  /// No description provided for @searchRoleWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'Search role workspaces…'**
  String get searchRoleWorkspaces;

  /// No description provided for @showAllSupportModules.
  ///
  /// In en, this message translates to:
  /// **'Show all support modules'**
  String get showAllSupportModules;

  /// No description provided for @showAllSupportModulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Grouped by department — tap any role workspace to open it'**
  String get showAllSupportModulesSubtitle;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get quickAccess;

  /// No description provided for @showAllSupportCount.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} support modules'**
  String showAllSupportCount(int count);

  /// No description provided for @settingsCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings center'**
  String get settingsCenterTitle;

  /// No description provided for @settingsCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure school operations — all changes use existing admin APIs'**
  String get settingsCenterSubtitle;

  /// No description provided for @selectUnit.
  ///
  /// In en, this message translates to:
  /// **'Select unit'**
  String get selectUnit;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addRecord.
  ///
  /// In en, this message translates to:
  /// **'Add record'**
  String get addRecord;

  /// No description provided for @recordCreated.
  ///
  /// In en, this message translates to:
  /// **'Record created'**
  String get recordCreated;

  /// No description provided for @createFailed.
  ///
  /// In en, this message translates to:
  /// **'Create failed: {error}'**
  String createFailed(String error);

  /// No description provided for @couldNotLoadData.
  ///
  /// In en, this message translates to:
  /// **'Could not load data'**
  String get couldNotLoadData;

  /// No description provided for @noRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get noRecordsYet;

  /// No description provided for @nothingToShow.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to show for this section.'**
  String get nothingToShow;

  /// No description provided for @showingRecords.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total} records'**
  String showingRecords(int shown, int total);

  /// No description provided for @filterItems.
  ///
  /// In en, this message translates to:
  /// **'Filter {item}…'**
  String filterItems(String item);

  /// No description provided for @dataTableRegion.
  ///
  /// In en, this message translates to:
  /// **'{title} data table'**
  String dataTableRegion(String title);

  /// No description provided for @moduleLabel.
  ///
  /// In en, this message translates to:
  /// **'{title} module'**
  String moduleLabel(String title);

  /// No description provided for @academicUnit.
  ///
  /// In en, this message translates to:
  /// **'Academic unit'**
  String get academicUnit;

  /// No description provided for @switchAcademicUnit.
  ///
  /// In en, this message translates to:
  /// **'Switch academic unit'**
  String get switchAcademicUnit;

  /// No description provided for @switchSchool.
  ///
  /// In en, this message translates to:
  /// **'Switch school'**
  String get switchSchool;

  /// No description provided for @couldNotSwitchSchool.
  ///
  /// In en, this message translates to:
  /// **'Could not switch school: {error}'**
  String couldNotSwitchSchool(String error);

  /// No description provided for @couldNotSwitchUnit.
  ///
  /// In en, this message translates to:
  /// **'Could not switch unit: {error}'**
  String couldNotSwitchUnit(String error);

  /// No description provided for @lowerSchool.
  ///
  /// In en, this message translates to:
  /// **'Lower School (Pre + Primary)'**
  String get lowerSchool;

  /// No description provided for @secondarySchool.
  ///
  /// In en, this message translates to:
  /// **'Secondary School'**
  String get secondarySchool;

  /// No description provided for @countryCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get countryCode;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'7XX XXX XXX'**
  String get phoneHint;

  /// No description provided for @specifyNationality.
  ///
  /// In en, this message translates to:
  /// **'Specify nationality'**
  String get specifyNationality;

  /// No description provided for @connectionIssueRetrying.
  ///
  /// In en, this message translates to:
  /// **'Connection issue — retrying. Some data may be stale.'**
  String get connectionIssueRetrying;

  /// No description provided for @connectionIssueA11y.
  ///
  /// In en, this message translates to:
  /// **'Connection issue. Retrying automatically.'**
  String get connectionIssueA11y;

  /// No description provided for @schoolStructure.
  ///
  /// In en, this message translates to:
  /// **'School structure'**
  String get schoolStructure;

  /// No description provided for @configuredInstitution.
  ///
  /// In en, this message translates to:
  /// **'Configured institution'**
  String get configuredInstitution;

  /// No description provided for @academicLevelsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} academic levels'**
  String academicLevelsCount(int count);

  /// No description provided for @moreCount.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String moreCount(int count);

  /// No description provided for @enabledModules.
  ///
  /// In en, this message translates to:
  /// **'Enabled modules'**
  String get enabledModules;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @searchShortcut.
  ///
  /// In en, this message translates to:
  /// **'Search (Ctrl+K)'**
  String get searchShortcut;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @loadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading your overview…'**
  String get loadingOverview;

  /// No description provided for @couldNotLoadDashboard.
  ///
  /// In en, this message translates to:
  /// **'Could not load dashboard'**
  String get couldNotLoadDashboard;

  /// No description provided for @institutionOverviewTasks.
  ///
  /// In en, this message translates to:
  /// **'Institution overview and daily tasks'**
  String get institutionOverviewTasks;

  /// No description provided for @goodDayName.
  ///
  /// In en, this message translates to:
  /// **'Good day, {name}'**
  String goodDayName(String name);

  /// No description provided for @dashboardAttentionMessage.
  ///
  /// In en, this message translates to:
  /// **'Here’s what needs your attention today across academics, finance, and operations.'**
  String get dashboardAttentionMessage;

  /// No description provided for @keyMetrics.
  ///
  /// In en, this message translates to:
  /// **'Key metrics'**
  String get keyMetrics;

  /// No description provided for @quickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActionsTitle;

  /// No description provided for @collectFees.
  ///
  /// In en, this message translates to:
  /// **'Collect fees'**
  String get collectFees;

  /// No description provided for @systems.
  ///
  /// In en, this message translates to:
  /// **'Systems'**
  String get systems;

  /// No description provided for @pendingApprovals.
  ///
  /// In en, this message translates to:
  /// **'Pending approvals'**
  String get pendingApprovals;

  /// No description provided for @unableToLoad.
  ///
  /// In en, this message translates to:
  /// **'Unable to load: {error}'**
  String unableToLoad(String error);

  /// No description provided for @needsActionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} need action'**
  String needsActionCount(int count);

  /// No description provided for @noPendingUpToDate.
  ///
  /// In en, this message translates to:
  /// **'No pending items — you’re up to date.'**
  String get noPendingUpToDate;

  /// No description provided for @requestIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Request {id}'**
  String requestIdLabel(String id);

  /// No description provided for @workflowFallback.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get workflowFallback;

  /// No description provided for @browseModules.
  ///
  /// In en, this message translates to:
  /// **'Browse modules'**
  String get browseModules;

  /// No description provided for @workspacesForRoleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} workspaces for your role'**
  String workspacesForRoleCount(int count);

  /// No description provided for @helloName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloName(String name);

  /// No description provided for @studentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get studentsLabel;

  /// No description provided for @passRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Pass rate'**
  String get passRateLabel;

  /// No description provided for @attendanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceLabel;

  /// No description provided for @staffTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Staff today'**
  String get staffTodayLabel;

  /// No description provided for @pendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingLabel;

  /// No description provided for @pendingItemsDecision.
  ///
  /// In en, this message translates to:
  /// **'Items that need your decision'**
  String get pendingItemsDecision;

  /// No description provided for @youAreUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You are up to date.'**
  String get youAreUpToDate;

  /// No description provided for @quickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick links'**
  String get quickLinks;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @supportModulesLabel.
  ///
  /// In en, this message translates to:
  /// **'Support modules'**
  String get supportModulesLabel;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'{file} copied to clipboard'**
  String copiedToClipboard(String file);

  /// No description provided for @exportedFileFormat.
  ///
  /// In en, this message translates to:
  /// **'Exported {file} ({format})'**
  String exportedFileFormat(String file, String format);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @hmAdmissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Admissions'**
  String get hmAdmissionsTitle;

  /// No description provided for @hmAdmissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register & review admissions'**
  String get hmAdmissionsSubtitle;

  /// No description provided for @hmFullAdmissionFormHint.
  ///
  /// In en, this message translates to:
  /// **'Use the full admission form for student names, parents, documents, and previous school details.'**
  String get hmFullAdmissionFormHint;

  /// No description provided for @hmCouldNotLoadAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Could not load admissions'**
  String get hmCouldNotLoadAdmissions;

  /// No description provided for @hmPendingApplications.
  ///
  /// In en, this message translates to:
  /// **'Pending applications'**
  String get hmPendingApplications;

  /// No description provided for @hmReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get hmReject;

  /// No description provided for @hmApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get hmApprove;

  /// No description provided for @hmNoPendingApplications.
  ///
  /// In en, this message translates to:
  /// **'No pending applications'**
  String get hmNoPendingApplications;

  /// No description provided for @hmPersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get hmPersonalDetails;

  /// No description provided for @hmFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get hmFirstName;

  /// No description provided for @hmLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get hmLastName;

  /// No description provided for @hmGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get hmGender;

  /// No description provided for @hmMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get hmMale;

  /// No description provided for @hmFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get hmFemale;

  /// No description provided for @hmDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get hmDateOfBirth;

  /// No description provided for @hmParentGuardian.
  ///
  /// In en, this message translates to:
  /// **'Parent / guardian'**
  String get hmParentGuardian;

  /// No description provided for @hmParentGuardianName.
  ///
  /// In en, this message translates to:
  /// **'Parent / guardian name'**
  String get hmParentGuardianName;

  /// No description provided for @hmParentPhone.
  ///
  /// In en, this message translates to:
  /// **'Parent phone'**
  String get hmParentPhone;

  /// No description provided for @hmParentEmail.
  ///
  /// In en, this message translates to:
  /// **'Parent email'**
  String get hmParentEmail;

  /// No description provided for @hmAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get hmAddress;

  /// No description provided for @hmStreetAddress.
  ///
  /// In en, this message translates to:
  /// **'Street address'**
  String get hmStreetAddress;

  /// No description provided for @hmCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get hmCity;

  /// No description provided for @hmRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get hmRegion;

  /// No description provided for @hmMedicalInformation.
  ///
  /// In en, this message translates to:
  /// **'Medical information'**
  String get hmMedicalInformation;

  /// No description provided for @hmBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get hmBloodGroup;

  /// No description provided for @hmAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get hmAllergies;

  /// No description provided for @hmMedicalConditions.
  ///
  /// In en, this message translates to:
  /// **'Medical conditions'**
  String get hmMedicalConditions;

  /// No description provided for @hmAcademicDetails.
  ///
  /// In en, this message translates to:
  /// **'Academic details'**
  String get hmAcademicDetails;

  /// No description provided for @hmPreviousSchool.
  ///
  /// In en, this message translates to:
  /// **'Previous school'**
  String get hmPreviousSchool;

  /// No description provided for @hmClassApplyingFor.
  ///
  /// In en, this message translates to:
  /// **'Class applying for'**
  String get hmClassApplyingFor;

  /// No description provided for @hmStream.
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get hmStream;

  /// No description provided for @hmRegisterStudent.
  ///
  /// In en, this message translates to:
  /// **'Register student'**
  String get hmRegisterStudent;

  /// No description provided for @hmApplicationDecision.
  ///
  /// In en, this message translates to:
  /// **'Application {decision}'**
  String hmApplicationDecision(String decision);

  /// No description provided for @hmStudentRegisteredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Student registered successfully'**
  String get hmStudentRegisteredSuccessfully;

  /// No description provided for @hmStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get hmStudentsTitle;

  /// No description provided for @hmStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Student management'**
  String get hmStudentsSubtitle;

  /// No description provided for @hmFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get hmFilters;

  /// No description provided for @hmClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get hmClass;

  /// No description provided for @hmAllClasses.
  ///
  /// In en, this message translates to:
  /// **'All classes'**
  String get hmAllClasses;

  /// No description provided for @hmAllStreams.
  ///
  /// In en, this message translates to:
  /// **'All streams'**
  String get hmAllStreams;

  /// No description provided for @hmStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get hmStatus;

  /// No description provided for @hmAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get hmAllStatuses;

  /// No description provided for @hmActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get hmActive;

  /// No description provided for @hmSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get hmSuspended;

  /// No description provided for @hmPendingActivation.
  ///
  /// In en, this message translates to:
  /// **'Pending activation'**
  String get hmPendingActivation;

  /// No description provided for @hmWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get hmWithdrawn;

  /// No description provided for @hmApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get hmApplyFilters;

  /// No description provided for @hmCouldNotLoadStudents.
  ///
  /// In en, this message translates to:
  /// **'Could not load students'**
  String get hmCouldNotLoadStudents;

  /// No description provided for @hmActionApplied.
  ///
  /// In en, this message translates to:
  /// **'Action {action} applied'**
  String hmActionApplied(String action);

  /// No description provided for @hmFullProfileFromRegistry.
  ///
  /// In en, this message translates to:
  /// **'Full profile is available from the main student registry'**
  String get hmFullProfileFromRegistry;

  /// No description provided for @hmStudentDirectory.
  ///
  /// In en, this message translates to:
  /// **'Student directory'**
  String get hmStudentDirectory;

  /// No description provided for @hmTapStudentProfile.
  ///
  /// In en, this message translates to:
  /// **'Tap a student to open full profile with boarding placement'**
  String get hmTapStudentProfile;

  /// No description provided for @hmViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get hmViewProfile;

  /// No description provided for @hmActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get hmActivate;

  /// No description provided for @hmSuspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get hmSuspend;

  /// No description provided for @hmPromote.
  ///
  /// In en, this message translates to:
  /// **'Promote'**
  String get hmPromote;

  /// No description provided for @hmWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get hmWithdraw;

  /// No description provided for @hmReadmit.
  ///
  /// In en, this message translates to:
  /// **'Re-admit'**
  String get hmReadmit;

  /// No description provided for @hmNoStudentsMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No students match filters'**
  String get hmNoStudentsMatchFilters;

  /// No description provided for @hmAcademicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get hmAcademicsTitle;

  /// No description provided for @hmAcademicsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Academic oversight'**
  String get hmAcademicsSubtitle;

  /// No description provided for @hmCouldNotLoadAcademics.
  ///
  /// In en, this message translates to:
  /// **'Could not load academics'**
  String get hmCouldNotLoadAcademics;

  /// No description provided for @hmSchoolPerformance.
  ///
  /// In en, this message translates to:
  /// **'School performance'**
  String get hmSchoolPerformance;

  /// No description provided for @hmClassResults.
  ///
  /// In en, this message translates to:
  /// **'Class results'**
  String get hmClassResults;

  /// No description provided for @hmClassResultSummary.
  ///
  /// In en, this message translates to:
  /// **'Average: {average}% · Pass rate: {passRate}%'**
  String hmClassResultSummary(String average, String passRate);

  /// No description provided for @hmNoClassResults.
  ///
  /// In en, this message translates to:
  /// **'No class results'**
  String get hmNoClassResults;

  /// No description provided for @hmSubjectResults.
  ///
  /// In en, this message translates to:
  /// **'Subject results'**
  String get hmSubjectResults;

  /// No description provided for @hmNoSubjectResults.
  ///
  /// In en, this message translates to:
  /// **'No subject results'**
  String get hmNoSubjectResults;

  /// No description provided for @hmPendingAcademicApprovals.
  ///
  /// In en, this message translates to:
  /// **'Pending academic approvals'**
  String get hmPendingAcademicApprovals;

  /// No description provided for @hmNoPendingApprovals.
  ///
  /// In en, this message translates to:
  /// **'No pending approvals'**
  String get hmNoPendingApprovals;

  /// No description provided for @hmStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get hmStaffTitle;

  /// No description provided for @hmStaffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Staff management'**
  String get hmStaffSubtitle;

  /// No description provided for @hmCouldNotLoadStaff.
  ///
  /// In en, this message translates to:
  /// **'Could not load staff'**
  String get hmCouldNotLoadStaff;

  /// No description provided for @hmAttendanceToday.
  ///
  /// In en, this message translates to:
  /// **'Attendance today'**
  String get hmAttendanceToday;

  /// No description provided for @hmTeachingStaff.
  ///
  /// In en, this message translates to:
  /// **'Teaching staff'**
  String get hmTeachingStaff;

  /// No description provided for @hmNoTeachersListed.
  ///
  /// In en, this message translates to:
  /// **'No teachers listed'**
  String get hmNoTeachersListed;

  /// No description provided for @hmNonTeachingStaff.
  ///
  /// In en, this message translates to:
  /// **'Non-teaching staff'**
  String get hmNonTeachingStaff;

  /// No description provided for @hmNoNonTeachingStaffListed.
  ///
  /// In en, this message translates to:
  /// **'No non-teaching staff listed'**
  String get hmNoNonTeachingStaffListed;

  /// No description provided for @hmLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'Leave requests'**
  String get hmLeaveRequests;

  /// No description provided for @hmDaysReasonStatus.
  ///
  /// In en, this message translates to:
  /// **'{days} days · {reason} · {status}'**
  String hmDaysReasonStatus(String days, String reason, String status);

  /// No description provided for @hmLeaveApprovedFor.
  ///
  /// In en, this message translates to:
  /// **'Leave approved for {name}'**
  String hmLeaveApprovedFor(String name);

  /// No description provided for @hmNoLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'No leave requests'**
  String get hmNoLeaveRequests;

  /// No description provided for @hmDisciplineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline management'**
  String get hmDisciplineSubtitle;

  /// No description provided for @hmCouldNotLoadDisciplineData.
  ///
  /// In en, this message translates to:
  /// **'Could not load discipline data'**
  String get hmCouldNotLoadDisciplineData;

  /// No description provided for @hmSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get hmSummary;

  /// No description provided for @hmWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get hmWarnings;

  /// No description provided for @hmSuspensionsPending.
  ///
  /// In en, this message translates to:
  /// **'Suspensions pending'**
  String get hmSuspensionsPending;

  /// No description provided for @hmExpulsionsPending.
  ///
  /// In en, this message translates to:
  /// **'Expulsions pending'**
  String get hmExpulsionsPending;

  /// No description provided for @hmInvestigationReports.
  ///
  /// In en, this message translates to:
  /// **'Investigation reports'**
  String get hmInvestigationReports;

  /// No description provided for @hmDisciplineCases.
  ///
  /// In en, this message translates to:
  /// **'Discipline cases'**
  String get hmDisciplineCases;

  /// No description provided for @hmNoActiveCases.
  ///
  /// In en, this message translates to:
  /// **'No active cases'**
  String get hmNoActiveCases;

  /// No description provided for @hmMessageSentToParents.
  ///
  /// In en, this message translates to:
  /// **'Message sent to parents'**
  String get hmMessageSentToParents;

  /// No description provided for @hmParentCommunication.
  ///
  /// In en, this message translates to:
  /// **'Parent communication'**
  String get hmParentCommunication;

  /// No description provided for @hmSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get hmSendMessage;

  /// No description provided for @hmChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get hmChannel;

  /// No description provided for @hmEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get hmEmail;

  /// No description provided for @hmInternalNotice.
  ///
  /// In en, this message translates to:
  /// **'Internal notice'**
  String get hmInternalNotice;

  /// No description provided for @hmRecipientHint.
  ///
  /// In en, this message translates to:
  /// **'Recipient (e.g. ALL_PARENTS, Form 4 parents)'**
  String get hmRecipientHint;

  /// No description provided for @hmSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get hmSubject;

  /// No description provided for @hmMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get hmMessage;

  /// No description provided for @hmHostelTitle.
  ///
  /// In en, this message translates to:
  /// **'Hostel'**
  String get hmHostelTitle;

  /// No description provided for @hmHostelOversight.
  ///
  /// In en, this message translates to:
  /// **'Hostel oversight'**
  String get hmHostelOversight;

  /// No description provided for @hmCouldNotLoadHostelData.
  ///
  /// In en, this message translates to:
  /// **'Could not load hostel data'**
  String get hmCouldNotLoadHostelData;

  /// No description provided for @hmHostelOverview.
  ///
  /// In en, this message translates to:
  /// **'Hostel overview'**
  String get hmHostelOverview;

  /// No description provided for @hmReportFrom.
  ///
  /// In en, this message translates to:
  /// **'Report from'**
  String get hmReportFrom;

  /// No description provided for @hmOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Occupancy'**
  String get hmOccupancy;

  /// No description provided for @hmTotalBeds.
  ///
  /// In en, this message translates to:
  /// **'Total beds'**
  String get hmTotalBeds;

  /// No description provided for @hmOccupiedBeds.
  ///
  /// In en, this message translates to:
  /// **'Occupied beds'**
  String get hmOccupiedBeds;

  /// No description provided for @hmAllocatedRooms.
  ///
  /// In en, this message translates to:
  /// **'Allocated rooms'**
  String get hmAllocatedRooms;

  /// No description provided for @hmAvailableRooms.
  ///
  /// In en, this message translates to:
  /// **'Available rooms'**
  String get hmAvailableRooms;

  /// No description provided for @hmWelfareReports.
  ///
  /// In en, this message translates to:
  /// **'Welfare reports'**
  String get hmWelfareReports;

  /// No description provided for @hmDisciplineReports.
  ///
  /// In en, this message translates to:
  /// **'Discipline reports'**
  String get hmDisciplineReports;

  /// No description provided for @hmSecurityOversight.
  ///
  /// In en, this message translates to:
  /// **'Security oversight'**
  String get hmSecurityOversight;

  /// No description provided for @hmCouldNotLoadSecurityData.
  ///
  /// In en, this message translates to:
  /// **'Could not load security data'**
  String get hmCouldNotLoadSecurityData;

  /// No description provided for @hmSecurityOverview.
  ///
  /// In en, this message translates to:
  /// **'Security overview'**
  String get hmSecurityOverview;

  /// No description provided for @hmVisitorLogsToday.
  ///
  /// In en, this message translates to:
  /// **'Visitor logs today'**
  String get hmVisitorLogsToday;

  /// No description provided for @hmSecurityIncidents.
  ///
  /// In en, this message translates to:
  /// **'Security incidents'**
  String get hmSecurityIncidents;

  /// No description provided for @hmEmergencyReports.
  ///
  /// In en, this message translates to:
  /// **'Emergency reports'**
  String get hmEmergencyReports;

  /// No description provided for @hmSchoolHealthOversight.
  ///
  /// In en, this message translates to:
  /// **'School health oversight'**
  String get hmSchoolHealthOversight;

  /// No description provided for @hmCouldNotLoadHealthData.
  ///
  /// In en, this message translates to:
  /// **'Could not load health data'**
  String get hmCouldNotLoadHealthData;

  /// No description provided for @hmHealthOverview.
  ///
  /// In en, this message translates to:
  /// **'Health overview'**
  String get hmHealthOverview;

  /// No description provided for @hmClinicVisitsToday.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits today'**
  String get hmClinicVisitsToday;

  /// No description provided for @hmMedicalEmergencies.
  ///
  /// In en, this message translates to:
  /// **'Medical emergencies'**
  String get hmMedicalEmergencies;

  /// No description provided for @hmHospitalReferrals.
  ///
  /// In en, this message translates to:
  /// **'Hospital referrals'**
  String get hmHospitalReferrals;

  /// No description provided for @hmHealthAlerts.
  ///
  /// In en, this message translates to:
  /// **'Health alerts'**
  String get hmHealthAlerts;

  /// No description provided for @hmTransportOversight.
  ///
  /// In en, this message translates to:
  /// **'Transport oversight'**
  String get hmTransportOversight;

  /// No description provided for @hmCouldNotLoadTransportData.
  ///
  /// In en, this message translates to:
  /// **'Could not load transport data'**
  String get hmCouldNotLoadTransportData;

  /// No description provided for @hmTransportOverview.
  ///
  /// In en, this message translates to:
  /// **'Transport overview'**
  String get hmTransportOverview;

  /// No description provided for @hmActiveVehicles.
  ///
  /// In en, this message translates to:
  /// **'Active vehicles'**
  String get hmActiveVehicles;

  /// No description provided for @hmRoutesOnSchedule.
  ///
  /// In en, this message translates to:
  /// **'Routes on schedule'**
  String get hmRoutesOnSchedule;

  /// No description provided for @hmDriverReports.
  ///
  /// In en, this message translates to:
  /// **'Driver reports'**
  String get hmDriverReports;

  /// No description provided for @hmBoardersOnTransport.
  ///
  /// In en, this message translates to:
  /// **'Boarders on transport'**
  String get hmBoardersOnTransport;

  /// No description provided for @hmDayScholarsOnBus.
  ///
  /// In en, this message translates to:
  /// **'Day scholars on bus'**
  String get hmDayScholarsOnBus;

  /// No description provided for @hmKitchenOversight.
  ///
  /// In en, this message translates to:
  /// **'Kitchen oversight'**
  String get hmKitchenOversight;

  /// No description provided for @hmCouldNotLoadKitchenData.
  ///
  /// In en, this message translates to:
  /// **'Could not load kitchen data'**
  String get hmCouldNotLoadKitchenData;

  /// No description provided for @hmKitchenOverview.
  ///
  /// In en, this message translates to:
  /// **'Kitchen overview'**
  String get hmKitchenOverview;

  /// No description provided for @hmMealPlansToday.
  ///
  /// In en, this message translates to:
  /// **'Meal plans today'**
  String get hmMealPlansToday;

  /// No description provided for @hmFoodConsumptionKg.
  ///
  /// In en, this message translates to:
  /// **'Food consumption (kg)'**
  String get hmFoodConsumptionKg;

  /// No description provided for @hmInventoryStatus.
  ///
  /// In en, this message translates to:
  /// **'Inventory status'**
  String get hmInventoryStatus;

  /// No description provided for @hmReportCardsReleasedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} report card(s) released to parents'**
  String hmReportCardsReleasedCount(int count);

  /// No description provided for @hmStudentReportCardReleased.
  ///
  /// In en, this message translates to:
  /// **'{name} report card released to parents'**
  String hmStudentReportCardReleased(String name);

  /// No description provided for @hmReportCardApprovalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Report card approvals'**
  String get hmReportCardApprovalsTitle;

  /// No description provided for @hmReportCardApprovalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approve report cards before they are released to parents'**
  String get hmReportCardApprovalsSubtitle;

  /// No description provided for @hmCouldNotLoadReportCards.
  ///
  /// In en, this message translates to:
  /// **'Could not load report cards'**
  String get hmCouldNotLoadReportCards;

  /// No description provided for @hmReleaseAllToParents.
  ///
  /// In en, this message translates to:
  /// **'Release all {count} to parents'**
  String hmReleaseAllToParents(int count);

  /// No description provided for @hmAwaitingYourApproval.
  ///
  /// In en, this message translates to:
  /// **'Awaiting your approval'**
  String get hmAwaitingYourApproval;

  /// No description provided for @hmRelease.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get hmRelease;

  /// No description provided for @hmNoReportCardsPending.
  ///
  /// In en, this message translates to:
  /// **'No report cards pending'**
  String get hmNoReportCardsPending;

  /// No description provided for @hmReportCardsPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'When the academic office submits report cards, they will appear here for approval.'**
  String get hmReportCardsPendingMessage;

  /// No description provided for @hmRequestDecision.
  ///
  /// In en, this message translates to:
  /// **'Request {decision}'**
  String hmRequestDecision(String decision);

  /// No description provided for @hmApprovalCenter.
  ///
  /// In en, this message translates to:
  /// **'Approval center'**
  String get hmApprovalCenter;

  /// No description provided for @hmUnifiedApprovalCenter.
  ///
  /// In en, this message translates to:
  /// **'Unified approval center'**
  String get hmUnifiedApprovalCenter;

  /// No description provided for @hmCouldNotLoadApprovals.
  ///
  /// In en, this message translates to:
  /// **'Could not load approvals'**
  String get hmCouldNotLoadApprovals;

  /// No description provided for @hmDecisionComment.
  ///
  /// In en, this message translates to:
  /// **'Decision comment'**
  String get hmDecisionComment;

  /// No description provided for @hmCommentOptional.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get hmCommentOptional;

  /// No description provided for @hmPendingRecentApprovals.
  ///
  /// In en, this message translates to:
  /// **'Pending & recent approvals'**
  String get hmPendingRecentApprovals;

  /// No description provided for @hmDecide.
  ///
  /// In en, this message translates to:
  /// **'Decide'**
  String get hmDecide;

  /// No description provided for @hmNoApprovalRequests.
  ///
  /// In en, this message translates to:
  /// **'No approval requests'**
  String get hmNoApprovalRequests;

  /// No description provided for @hmReportsModule.
  ///
  /// In en, this message translates to:
  /// **'Reports module'**
  String get hmReportsModule;

  /// No description provided for @hmCouldNotLoadReports.
  ///
  /// In en, this message translates to:
  /// **'Could not load reports'**
  String get hmCouldNotLoadReports;

  /// No description provided for @hmStudentReports.
  ///
  /// In en, this message translates to:
  /// **'Student reports'**
  String get hmStudentReports;

  /// No description provided for @hmAcademicReports.
  ///
  /// In en, this message translates to:
  /// **'Academic reports'**
  String get hmAcademicReports;

  /// No description provided for @hmStaffReports.
  ///
  /// In en, this message translates to:
  /// **'Staff reports'**
  String get hmStaffReports;

  /// No description provided for @hmOperationalReports.
  ///
  /// In en, this message translates to:
  /// **'Operational reports'**
  String get hmOperationalReports;

  /// No description provided for @hmNoReportsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No reports in this category'**
  String get hmNoReportsInCategory;

  /// No description provided for @hmAuditLogs.
  ///
  /// In en, this message translates to:
  /// **'Audit logs'**
  String get hmAuditLogs;

  /// No description provided for @hmCouldNotLoadAuditLogs.
  ///
  /// In en, this message translates to:
  /// **'Could not load audit logs'**
  String get hmCouldNotLoadAuditLogs;

  /// No description provided for @hmRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get hmRecentActivity;

  /// No description provided for @hmNoAuditEntries.
  ///
  /// In en, this message translates to:
  /// **'No audit entries'**
  String get hmNoAuditEntries;

  /// No description provided for @studentsDirectoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Student directory'**
  String get studentsDirectoryTitle;

  /// No description provided for @studentsDirectorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search and open student records'**
  String get studentsDirectorySubtitle;

  /// No description provided for @addStudent.
  ///
  /// In en, this message translates to:
  /// **'Add student'**
  String get addStudent;

  /// No description provided for @studentsColumnAdmissionNo.
  ///
  /// In en, this message translates to:
  /// **'Admission No'**
  String get studentsColumnAdmissionNo;

  /// No description provided for @studentsColumnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get studentsColumnName;

  /// No description provided for @studentsColumnType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get studentsColumnType;

  /// No description provided for @studentsColumnClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get studentsColumnClass;

  /// No description provided for @studentsColumnStream.
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get studentsColumnStream;

  /// No description provided for @studentsColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get studentsColumnStatus;

  /// No description provided for @noStudentsRegisteredYet.
  ///
  /// In en, this message translates to:
  /// **'No students registered yet.'**
  String get noStudentsRegisteredYet;

  /// No description provided for @searchStudents.
  ///
  /// In en, this message translates to:
  /// **'Search students…'**
  String get searchStudents;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @admitStudentParentPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one parent or guardian phone number.'**
  String get admitStudentParentPhoneRequired;

  /// No description provided for @admitStudentCompleteRequiredUploads.
  ///
  /// In en, this message translates to:
  /// **'Complete required document uploads on each tab.'**
  String get admitStudentCompleteRequiredUploads;

  /// No description provided for @admitStudentSelectClass.
  ///
  /// In en, this message translates to:
  /// **'Select a class for the student'**
  String get admitStudentSelectClass;

  /// No description provided for @admitStudentSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get admitStudentSessionExpired;

  /// No description provided for @admitStudentSuccessPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Student admitted — pending academic approval'**
  String get admitStudentSuccessPendingApproval;

  /// No description provided for @admitStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Admit student'**
  String get admitStudentTitle;

  /// No description provided for @admitStudentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tanzania student registration — complete all tabs, then admit.'**
  String get admitStudentSubtitle;

  /// No description provided for @admitStudentAction.
  ///
  /// In en, this message translates to:
  /// **'Admit student'**
  String get admitStudentAction;

  /// No description provided for @admitTabAdmission.
  ///
  /// In en, this message translates to:
  /// **'Admission'**
  String get admitTabAdmission;

  /// No description provided for @admitTabStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get admitTabStudent;

  /// No description provided for @admitTabParents.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get admitTabParents;

  /// No description provided for @admitTabAcademic.
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get admitTabAcademic;

  /// No description provided for @admitTabHealthTransport.
  ///
  /// In en, this message translates to:
  /// **'Health & transport'**
  String get admitTabHealthTransport;

  /// No description provided for @student360Title.
  ///
  /// In en, this message translates to:
  /// **'Student 360'**
  String get student360Title;

  /// No description provided for @student360LoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load student'**
  String get student360LoadFailed;

  /// No description provided for @student360BackToRegistry.
  ///
  /// In en, this message translates to:
  /// **'Back to registry'**
  String get student360BackToRegistry;

  /// No description provided for @student360Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Student 360 · {className} · {streamName} · {admissionNo}'**
  String student360Subtitle(
      String className, String streamName, String admissionNo);

  /// No description provided for @student360PreviousStudent.
  ///
  /// In en, this message translates to:
  /// **'Previous student'**
  String get student360PreviousStudent;

  /// No description provided for @student360NextStudent.
  ///
  /// In en, this message translates to:
  /// **'Next student'**
  String get student360NextStudent;

  /// No description provided for @student360RemoveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove favorite'**
  String get student360RemoveFavorite;

  /// No description provided for @student360AddFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get student360AddFavorite;

  /// No description provided for @student360AdmissionConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Admission confirmation'**
  String get student360AdmissionConfirmation;

  /// No description provided for @student360LoadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Loading profile…'**
  String get student360LoadingProfile;

  /// No description provided for @attendanceRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance register'**
  String get attendanceRegisterTitle;

  /// No description provided for @attendanceRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mark present (P), absent (A), or late (L) for each student'**
  String get attendanceRegisterSubtitle;

  /// No description provided for @attendanceSaveRegister.
  ///
  /// In en, this message translates to:
  /// **'Save register'**
  String get attendanceSaveRegister;

  /// No description provided for @rollCallSubmitRegister.
  ///
  /// In en, this message translates to:
  /// **'Submit roll call'**
  String get rollCallSubmitRegister;

  /// No description provided for @rollCallSearchNames.
  ///
  /// In en, this message translates to:
  /// **'Search for names…'**
  String get rollCallSearchNames;

  /// No description provided for @rollCallSexLabel.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get rollCallSexLabel;

  /// No description provided for @rollCallSexMale.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get rollCallSexMale;

  /// No description provided for @rollCallSexFemale.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get rollCallSexFemale;

  /// No description provided for @rollCallMarkAllPresent.
  ///
  /// In en, this message translates to:
  /// **'Mark all present'**
  String get rollCallMarkAllPresent;

  /// No description provided for @rollCallSavedCount.
  ///
  /// In en, this message translates to:
  /// **'Roll call saved for {count} students'**
  String rollCallSavedCount(int count);

  /// No description provided for @rollCallNoStudentsAssigned.
  ///
  /// In en, this message translates to:
  /// **'No students assigned to your hostel yet.'**
  String get rollCallNoStudentsAssigned;

  /// No description provided for @marksEntryGradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get marksEntryGradeLabel;

  /// No description provided for @marksEntryAvgLabel.
  ///
  /// In en, this message translates to:
  /// **'AVG'**
  String get marksEntryAvgLabel;

  /// No description provided for @marksEntryPass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get marksEntryPass;

  /// No description provided for @marksEntryFail.
  ///
  /// In en, this message translates to:
  /// **'Fail'**
  String get marksEntryFail;

  /// No description provided for @marksEntryMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get marksEntryMissing;

  /// No description provided for @marksEntrySubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get marksEntrySubmitted;

  /// No description provided for @attendanceNoClasses.
  ///
  /// In en, this message translates to:
  /// **'No classes'**
  String get attendanceNoClasses;

  /// No description provided for @attendanceNoClassesMessage.
  ///
  /// In en, this message translates to:
  /// **'Add students before marking attendance.'**
  String get attendanceNoClassesMessage;

  /// No description provided for @attendancePresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get attendancePresent;

  /// No description provided for @attendanceAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get attendanceAbsent;

  /// No description provided for @attendanceLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get attendanceLate;

  /// No description provided for @attendanceStudentName.
  ///
  /// In en, this message translates to:
  /// **'Student name'**
  String get attendanceStudentName;

  /// No description provided for @attendanceMark.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get attendanceMark;

  /// No description provided for @attendanceSaved.
  ///
  /// In en, this message translates to:
  /// **'Attendance saved for {className} · P:{present} A:{absent} L:{late}'**
  String attendanceSaved(String className, int present, int absent, int late);

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String saveFailed(String error);

  /// No description provided for @marksApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Marks & approval'**
  String get marksApprovalTitle;

  /// No description provided for @marksApprovalHodTitle.
  ///
  /// In en, this message translates to:
  /// **'HOD marks approval'**
  String get marksApprovalHodTitle;

  /// No description provided for @marksApprovalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Final approval, reject, or return mark sheets'**
  String get marksApprovalSubtitle;

  /// No description provided for @marksApprovalHodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review subject-teacher submissions before Academic Master'**
  String get marksApprovalHodSubtitle;

  /// No description provided for @marksApprovalLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load mark sheets'**
  String get marksApprovalLoadFailed;

  /// No description provided for @marksApprovalYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get marksApprovalYear;

  /// No description provided for @marksApprovalTerm.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get marksApprovalTerm;

  /// No description provided for @marksApprovalTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get marksApprovalTeacher;

  /// No description provided for @marksApprovalValidationErrors.
  ///
  /// In en, this message translates to:
  /// **'Validation errors — fix before approval'**
  String get marksApprovalValidationErrors;

  /// No description provided for @marksApprovalScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get marksApprovalScore;

  /// No description provided for @marksApprovalMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get marksApprovalMax;

  /// No description provided for @marksApprovalReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get marksApprovalReturn;

  /// No description provided for @marksApprovalHodApprove.
  ///
  /// In en, this message translates to:
  /// **'HOD approve'**
  String get marksApprovalHodApprove;

  /// No description provided for @marksApproved.
  ///
  /// In en, this message translates to:
  /// **'{subject} marks approved'**
  String marksApproved(String subject);

  /// No description provided for @marksApprovalReturnForCorrection.
  ///
  /// In en, this message translates to:
  /// **'Return for correction'**
  String get marksApprovalReturnForCorrection;

  /// No description provided for @marksApprovalNotesForTeacher.
  ///
  /// In en, this message translates to:
  /// **'Notes for teacher'**
  String get marksApprovalNotesForTeacher;

  /// No description provided for @marksApprovalReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned to teacher for correction'**
  String get marksApprovalReturned;

  /// No description provided for @marksApprovalRejectMarks.
  ///
  /// In en, this message translates to:
  /// **'Reject marks'**
  String get marksApprovalRejectMarks;

  /// No description provided for @marksApprovalReasonForRejection.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection'**
  String get marksApprovalReasonForRejection;

  /// No description provided for @marksApprovalRejected.
  ///
  /// In en, this message translates to:
  /// **'Mark sheet rejected'**
  String get marksApprovalRejected;

  /// No description provided for @admitDocStudentPassportRequired.
  ///
  /// In en, this message translates to:
  /// **'Student passport photo is required'**
  String get admitDocStudentPassportRequired;

  /// No description provided for @admitDocBirthCertificateRequired.
  ///
  /// In en, this message translates to:
  /// **'Student birth certificate is required'**
  String get admitDocBirthCertificateRequired;

  /// No description provided for @admitDocTransferLetterRequired.
  ///
  /// In en, this message translates to:
  /// **'Transfer letter is required for transfer students'**
  String get admitDocTransferLetterRequired;

  /// No description provided for @admitDocFatherPassportRequired.
  ///
  /// In en, this message translates to:
  /// **'Father passport / NIDA is required when father details are provided'**
  String get admitDocFatherPassportRequired;

  /// No description provided for @admitDocMotherPassportRequired.
  ///
  /// In en, this message translates to:
  /// **'Mother passport / NIDA is required when mother details are provided'**
  String get admitDocMotherPassportRequired;

  /// No description provided for @admitDocGuardianPassportRequired.
  ///
  /// In en, this message translates to:
  /// **'Guardian passport / NIDA is required when guardian details are provided'**
  String get admitDocGuardianPassportRequired;

  /// No description provided for @admitAdmissionDetails.
  ///
  /// In en, this message translates to:
  /// **'Admission details'**
  String get admitAdmissionDetails;

  /// No description provided for @admitAdmissionDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Class placement and enrollment (Fedena course/batch + PowerSchool grade/enrollment)'**
  String get admitAdmissionDetailsSubtitle;

  /// No description provided for @admitAdmissionNumber.
  ///
  /// In en, this message translates to:
  /// **'Admission number *'**
  String get admitAdmissionNumber;

  /// No description provided for @admitAcademicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year *'**
  String get admitAcademicYear;

  /// No description provided for @admitClass.
  ///
  /// In en, this message translates to:
  /// **'Class *'**
  String get admitClass;

  /// No description provided for @admitStudentType.
  ///
  /// In en, this message translates to:
  /// **'Student type *'**
  String get admitStudentType;

  /// No description provided for @admitAdmissionType.
  ///
  /// In en, this message translates to:
  /// **'Admission type *'**
  String get admitAdmissionType;

  /// No description provided for @admitAdmissionTypeHelp.
  ///
  /// In en, this message translates to:
  /// **'Select transfer if the learner is coming from another school'**
  String get admitAdmissionTypeHelp;

  /// No description provided for @admitFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name *'**
  String get admitFirstName;

  /// No description provided for @admitMiddleName.
  ///
  /// In en, this message translates to:
  /// **'Middle name'**
  String get admitMiddleName;

  /// No description provided for @admitLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name *'**
  String get admitLastName;

  /// No description provided for @admitGender.
  ///
  /// In en, this message translates to:
  /// **'Gender *'**
  String get admitGender;

  /// No description provided for @admitDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth *'**
  String get admitDateOfBirth;

  /// No description provided for @admitReligion.
  ///
  /// In en, this message translates to:
  /// **'Religion'**
  String get admitReligion;

  /// No description provided for @admitNidaOptional.
  ///
  /// In en, this message translates to:
  /// **'NIDA number (if available)'**
  String get admitNidaOptional;

  /// No description provided for @admitNidaHint.
  ///
  /// In en, this message translates to:
  /// **'National ID for students 18+ or when issued'**
  String get admitNidaHint;

  /// No description provided for @nidaFormatHint.
  ///
  /// In en, this message translates to:
  /// **'Format: YYYYMMDD-XXXXX-XXXXX-XX (20 digits)'**
  String get nidaFormatHint;

  /// No description provided for @nidaInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Tanzanian NIDA number (20 digits, format YYYYMMDD-XXXXX-XXXXX-XX)'**
  String get nidaInvalidFormat;

  /// No description provided for @admitBirthEntryOptional.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate entry number (optional)'**
  String get admitBirthEntryOptional;

  /// No description provided for @admitContactResidence.
  ///
  /// In en, this message translates to:
  /// **'Contact & residence'**
  String get admitContactResidence;

  /// No description provided for @admitContactResidenceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tanzania address — region, district, ward'**
  String get admitContactResidenceSubtitle;

  /// No description provided for @admitStudentMobileOptional.
  ///
  /// In en, this message translates to:
  /// **'Student mobile (optional)'**
  String get admitStudentMobileOptional;

  /// No description provided for @admitStudentEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Student email (optional)'**
  String get admitStudentEmailOptional;

  /// No description provided for @admitPhysicalAddress.
  ///
  /// In en, this message translates to:
  /// **'Physical address / street'**
  String get admitPhysicalAddress;

  /// No description provided for @admitDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get admitDistrict;

  /// No description provided for @admitWard.
  ///
  /// In en, this message translates to:
  /// **'Ward'**
  String get admitWard;

  /// No description provided for @admitPrimaryContact.
  ///
  /// In en, this message translates to:
  /// **'Primary contact'**
  String get admitPrimaryContact;

  /// No description provided for @admitPrimaryContactSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who receives SMS and is the main point of contact (Fedena immediate contact)'**
  String get admitPrimaryContactSubtitle;

  /// No description provided for @admitPrimaryContactRequired.
  ///
  /// In en, this message translates to:
  /// **'Primary contact'**
  String get admitPrimaryContactRequired;

  /// No description provided for @admitFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get admitFather;

  /// No description provided for @admitParentSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — fill father details when available'**
  String get admitParentSectionSubtitle;

  /// No description provided for @admitMotherSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — fill mother details when available'**
  String get admitMotherSectionSubtitle;

  /// No description provided for @admitGuardianSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — only if guardian is different from parents'**
  String get admitGuardianSectionSubtitle;

  /// No description provided for @admitNidaNumber.
  ///
  /// In en, this message translates to:
  /// **'NIDA number'**
  String get admitNidaNumber;

  /// No description provided for @admitMobilePhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile phone'**
  String get admitMobilePhone;

  /// No description provided for @admitEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (if available)'**
  String get admitEmailOptional;

  /// No description provided for @admitOccupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get admitOccupation;

  /// No description provided for @admitLivingStatus.
  ///
  /// In en, this message translates to:
  /// **'Living status'**
  String get admitLivingStatus;

  /// No description provided for @admitMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get admitMother;

  /// No description provided for @admitGuardianIfDifferent.
  ///
  /// In en, this message translates to:
  /// **'Guardian (if different)'**
  String get admitGuardianIfDifferent;

  /// No description provided for @admitRelationshipToStudent.
  ///
  /// In en, this message translates to:
  /// **'Relationship to student'**
  String get admitRelationshipToStudent;

  /// No description provided for @admitEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact'**
  String get admitEmergencyContact;

  /// No description provided for @admitEmergencyContactSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional second contact for emergencies'**
  String get admitEmergencyContactSubtitle;

  /// No description provided for @admitPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get admitPhone;

  /// No description provided for @admitRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get admitRelationship;

  /// No description provided for @admitPreviousSchooling.
  ///
  /// In en, this message translates to:
  /// **'Previous schooling'**
  String get admitPreviousSchooling;

  /// No description provided for @admitPreviousSchool.
  ///
  /// In en, this message translates to:
  /// **'Previous school *'**
  String get admitPreviousSchool;

  /// No description provided for @admitPreviousSchoolOptional.
  ///
  /// In en, this message translates to:
  /// **'Previous school (optional)'**
  String get admitPreviousSchoolOptional;

  /// No description provided for @admitPreviousSchoolHint.
  ///
  /// In en, this message translates to:
  /// **'Name of the last school attended'**
  String get admitPreviousSchoolHint;

  /// No description provided for @admitPreviousSchoolHeadmasterPhone.
  ///
  /// In en, this message translates to:
  /// **'Previous school headmaster phone'**
  String get admitPreviousSchoolHeadmasterPhone;

  /// No description provided for @admitPreviousSchoolHeadmasterPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Contact number of the previous school headmaster'**
  String get admitPreviousSchoolHeadmasterPhoneHint;

  /// No description provided for @admitSpecifyNationality.
  ///
  /// In en, this message translates to:
  /// **'Please specify nationality'**
  String get admitSpecifyNationality;

  /// No description provided for @admitHealthNotes.
  ///
  /// In en, this message translates to:
  /// **'Health notes'**
  String get admitHealthNotes;

  /// No description provided for @admitHealthNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Allergies, chronic conditions, medication'**
  String get admitHealthNotesHint;

  /// No description provided for @admitSchoolTransport.
  ///
  /// In en, this message translates to:
  /// **'School transport'**
  String get admitSchoolTransport;

  /// No description provided for @admitRequiresSchoolTransport.
  ///
  /// In en, this message translates to:
  /// **'Requires school transport'**
  String get admitRequiresSchoolTransport;

  /// No description provided for @admitPreferredRoute.
  ///
  /// In en, this message translates to:
  /// **'Preferred route'**
  String get admitPreferredRoute;

  /// No description provided for @admitPickupPoint.
  ///
  /// In en, this message translates to:
  /// **'Pickup point'**
  String get admitPickupPoint;

  /// No description provided for @admissionDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {fileName}'**
  String admissionDownloaded(String fileName);

  /// No description provided for @admissionPreviewPdf.
  ///
  /// In en, this message translates to:
  /// **'Preview PDF'**
  String get admissionPreviewPdf;

  /// No description provided for @admissionDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get admissionDownloadPdf;

  /// No description provided for @admissionOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'Open PDF'**
  String get admissionOpenPdf;

  /// No description provided for @admissionSchoolName.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get admissionSchoolName;

  /// No description provided for @admissionStudentAdmissionConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Student Admission Confirmation'**
  String get admissionStudentAdmissionConfirmation;

  /// No description provided for @admissionNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Admission no. {admissionNo}'**
  String admissionNoLabel(String admissionNo);

  /// No description provided for @admissionClassStreamYear.
  ///
  /// In en, this message translates to:
  /// **'Class {className} · Stream {streamName} · {academicYear}'**
  String admissionClassStreamYear(
      String className, String streamName, String academicYear);

  /// No description provided for @admissionDayScholar.
  ///
  /// In en, this message translates to:
  /// **'Day scholar'**
  String get admissionDayScholar;

  /// No description provided for @admissionClassStream.
  ///
  /// In en, this message translates to:
  /// **'Class / stream'**
  String get admissionClassStream;

  /// No description provided for @admissionTransferStatus.
  ///
  /// In en, this message translates to:
  /// **'Transfer status'**
  String get admissionTransferStatus;

  /// No description provided for @admissionStudentInformation.
  ///
  /// In en, this message translates to:
  /// **'Student information'**
  String get admissionStudentInformation;

  /// No description provided for @admissionFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get admissionFullName;

  /// No description provided for @admissionNationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get admissionNationality;

  /// No description provided for @admissionBirthCertificateNo.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate no.'**
  String get admissionBirthCertificateNo;

  /// No description provided for @admissionParentsGuardians.
  ///
  /// In en, this message translates to:
  /// **'Parents & guardians'**
  String get admissionParentsGuardians;

  /// No description provided for @admissionFatherNida.
  ///
  /// In en, this message translates to:
  /// **'Father NIDA'**
  String get admissionFatherNida;

  /// No description provided for @admissionFatherPhone.
  ///
  /// In en, this message translates to:
  /// **'Father phone'**
  String get admissionFatherPhone;

  /// No description provided for @admissionFatherEmail.
  ///
  /// In en, this message translates to:
  /// **'Father email'**
  String get admissionFatherEmail;

  /// No description provided for @admissionMotherNida.
  ///
  /// In en, this message translates to:
  /// **'Mother NIDA'**
  String get admissionMotherNida;

  /// No description provided for @admissionMotherPhone.
  ///
  /// In en, this message translates to:
  /// **'Mother phone'**
  String get admissionMotherPhone;

  /// No description provided for @admissionMotherEmail.
  ///
  /// In en, this message translates to:
  /// **'Mother email'**
  String get admissionMotherEmail;

  /// No description provided for @admissionGuardian.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get admissionGuardian;

  /// No description provided for @admissionGuardianNida.
  ///
  /// In en, this message translates to:
  /// **'Guardian NIDA'**
  String get admissionGuardianNida;

  /// No description provided for @admissionGuardianPhone.
  ///
  /// In en, this message translates to:
  /// **'Guardian phone'**
  String get admissionGuardianPhone;

  /// No description provided for @admissionGuardianEmail.
  ///
  /// In en, this message translates to:
  /// **'Guardian email'**
  String get admissionGuardianEmail;

  /// No description provided for @admissionGuardianRelation.
  ///
  /// In en, this message translates to:
  /// **'Guardian relation'**
  String get admissionGuardianRelation;

  /// No description provided for @admissionEmergencyPhone.
  ///
  /// In en, this message translates to:
  /// **'Emergency phone'**
  String get admissionEmergencyPhone;

  /// No description provided for @admissionDocumentsSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Documents submitted'**
  String get admissionDocumentsSubmitted;

  /// No description provided for @admissionNoDocumentsYet.
  ///
  /// In en, this message translates to:
  /// **'No documents on file yet.'**
  String get admissionNoDocumentsYet;

  /// No description provided for @admissionUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get admissionUploaded;

  /// No description provided for @admissionEnrollmentWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Enrollment workflow'**
  String get admissionEnrollmentWorkflow;

  /// No description provided for @admissionAcademicApproval.
  ///
  /// In en, this message translates to:
  /// **'Academic approval'**
  String get admissionAcademicApproval;

  /// No description provided for @admissionTransportAssignment.
  ///
  /// In en, this message translates to:
  /// **'Transport assignment'**
  String get admissionTransportAssignment;

  /// No description provided for @admissionBoardingAssignment.
  ///
  /// In en, this message translates to:
  /// **'Boarding assignment'**
  String get admissionBoardingAssignment;

  /// No description provided for @admissionFinanceFees.
  ///
  /// In en, this message translates to:
  /// **'Finance / fees'**
  String get admissionFinanceFees;

  /// No description provided for @admissionTransportRequired.
  ///
  /// In en, this message translates to:
  /// **'Transport required'**
  String get admissionTransportRequired;

  /// No description provided for @admissionOfficialCopy.
  ///
  /// In en, this message translates to:
  /// **'Official copy'**
  String get admissionOfficialCopy;

  /// No description provided for @admissionOfficialCopySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download or preview the printable admission confirmation (PDF)'**
  String get admissionOfficialCopySubtitle;

  /// No description provided for @admissionSystemsWorkflows.
  ///
  /// In en, this message translates to:
  /// **'Systems & workflows'**
  String get admissionSystemsWorkflows;

  /// No description provided for @admissionViewStudentRecord.
  ///
  /// In en, this message translates to:
  /// **'View student record'**
  String get admissionViewStudentRecord;

  /// No description provided for @admissionNewAdmission.
  ///
  /// In en, this message translates to:
  /// **'New admission'**
  String get admissionNewAdmission;

  /// No description provided for @admissionTransferPending.
  ///
  /// In en, this message translates to:
  /// **'Transfer (pending)'**
  String get admissionTransferPending;

  /// No description provided for @admissionTransferApproved.
  ///
  /// In en, this message translates to:
  /// **'Transfer (approved)'**
  String get admissionTransferApproved;

  /// No description provided for @student360DataLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load student data'**
  String get student360DataLoadFailed;

  /// No description provided for @student360AttendanceTerm.
  ///
  /// In en, this message translates to:
  /// **'Attendance (term)'**
  String get student360AttendanceTerm;

  /// No description provided for @student360PresentCount.
  ///
  /// In en, this message translates to:
  /// **'{count} present'**
  String student360PresentCount(int count);

  /// No description provided for @student360FeeBalance.
  ///
  /// In en, this message translates to:
  /// **'Fee balance'**
  String get student360FeeBalance;

  /// No description provided for @student360Clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get student360Clear;

  /// No description provided for @student360CasesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} cases'**
  String student360CasesCount(int count);

  /// No description provided for @student360ClinicVisits.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits'**
  String get student360ClinicVisits;

  /// No description provided for @student360Identity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get student360Identity;

  /// No description provided for @admissionNoShort.
  ///
  /// In en, this message translates to:
  /// **'Admission no.'**
  String get admissionNoShort;

  /// No description provided for @student360BoardingDay.
  ///
  /// In en, this message translates to:
  /// **'Boarding / day'**
  String get student360BoardingDay;

  /// No description provided for @student360NoAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'No attendance records'**
  String get student360NoAttendanceRecords;

  /// No description provided for @student360AttendanceWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Daily roll call data will appear here once marked.'**
  String get student360AttendanceWillAppear;

  /// No description provided for @student360OpenAcademics.
  ///
  /// In en, this message translates to:
  /// **'Open academics'**
  String get student360OpenAcademics;

  /// No description provided for @student360SubjectTeachers.
  ///
  /// In en, this message translates to:
  /// **'Subject teachers'**
  String get student360SubjectTeachers;

  /// No description provided for @student360FromAcademicAllocations.
  ///
  /// In en, this message translates to:
  /// **'From academic allocations'**
  String get student360FromAcademicAllocations;

  /// No description provided for @student360AbsentExcused.
  ///
  /// In en, this message translates to:
  /// **'Absent / excused'**
  String get student360AbsentExcused;

  /// No description provided for @student360AttendanceTrend.
  ///
  /// In en, this message translates to:
  /// **'Attendance trend'**
  String get student360AttendanceTrend;

  /// No description provided for @student360RecentRollCallEntries.
  ///
  /// In en, this message translates to:
  /// **'Recent roll call entries'**
  String get student360RecentRollCallEntries;

  /// No description provided for @student360Session.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get student360Session;

  /// No description provided for @student360AcademicHistory.
  ///
  /// In en, this message translates to:
  /// **'Academic history'**
  String get student360AcademicHistory;

  /// No description provided for @student360TermResultsPreserved.
  ///
  /// In en, this message translates to:
  /// **'Term results preserved after promotion'**
  String get student360TermResultsPreserved;

  /// No description provided for @student360AcademicHistoryRow.
  ///
  /// In en, this message translates to:
  /// **'{classStream} · Avg {average} · Grade {grade} · Pos {position}'**
  String student360AcademicHistoryRow(
      String classStream, String average, String grade, String position);

  /// No description provided for @student360SubjectPerformance.
  ///
  /// In en, this message translates to:
  /// **'Subject performance'**
  String get student360SubjectPerformance;

  /// No description provided for @student360ResultsAppearAfterPipeline.
  ///
  /// In en, this message translates to:
  /// **'Results appear after marks approval and result generation'**
  String get student360ResultsAppearAfterPipeline;

  /// No description provided for @student360FromApprovedSnapshots.
  ///
  /// In en, this message translates to:
  /// **'From approved academic snapshots'**
  String get student360FromApprovedSnapshots;

  /// No description provided for @student360CompleteMarksPipeline.
  ///
  /// In en, this message translates to:
  /// **'Complete the marks pipeline (entry → approval → results) to populate this panel.'**
  String get student360CompleteMarksPipeline;

  /// No description provided for @student360NoInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices'**
  String get student360NoInvoices;

  /// No description provided for @student360InvoicesAppearAfterCharges.
  ///
  /// In en, this message translates to:
  /// **'Fee invoices appear after accounts assigns charges.'**
  String get student360InvoicesAppearAfterCharges;

  /// No description provided for @student360OpenFinance.
  ///
  /// In en, this message translates to:
  /// **'Open finance'**
  String get student360OpenFinance;

  /// No description provided for @student360TotalBilled.
  ///
  /// In en, this message translates to:
  /// **'Total billed'**
  String get student360TotalBilled;

  /// No description provided for @student360Paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get student360Paid;

  /// No description provided for @student360Balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get student360Balance;

  /// No description provided for @student360Invoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get student360Invoices;

  /// No description provided for @student360Invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get student360Invoice;

  /// No description provided for @student360DuePaid.
  ///
  /// In en, this message translates to:
  /// **'Due {due} · Paid {paid}'**
  String student360DuePaid(String due, String paid);

  /// No description provided for @student360NoHealthRecords.
  ///
  /// In en, this message translates to:
  /// **'No health records'**
  String get student360NoHealthRecords;

  /// No description provided for @student360HealthRecordsWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits and medical history will appear here.'**
  String get student360HealthRecordsWillAppear;

  /// No description provided for @student360OpenHealthModule.
  ///
  /// In en, this message translates to:
  /// **'Open health module'**
  String get student360OpenHealthModule;

  /// No description provided for @student360RecordedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} recorded'**
  String student360RecordedCount(int count);

  /// No description provided for @student360NoClinicVisitsOnRecord.
  ///
  /// In en, this message translates to:
  /// **'No clinic visits on record.'**
  String get student360NoClinicVisitsOnRecord;

  /// No description provided for @student360Visit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get student360Visit;

  /// No description provided for @student360MedicationHistory.
  ///
  /// In en, this message translates to:
  /// **'Medication history'**
  String get student360MedicationHistory;

  /// No description provided for @student360EntriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} entries'**
  String student360EntriesCount(int count);

  /// No description provided for @student360NoMedicationRecords.
  ///
  /// In en, this message translates to:
  /// **'No medication records.'**
  String get student360NoMedicationRecords;

  /// No description provided for @student360Record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get student360Record;

  /// No description provided for @student360Dormitory.
  ///
  /// In en, this message translates to:
  /// **'Dormitory'**
  String get student360Dormitory;

  /// No description provided for @student360Room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get student360Room;

  /// No description provided for @student360Bed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get student360Bed;

  /// No description provided for @student360DayScholarTransportShown.
  ///
  /// In en, this message translates to:
  /// **'Day scholar — transport assignment shown above when applicable.'**
  String get student360DayScholarTransportShown;

  /// No description provided for @student360Vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get student360Vehicle;

  /// No description provided for @student360Driver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get student360Driver;

  /// No description provided for @student360NoDisciplineRecords.
  ///
  /// In en, this message translates to:
  /// **'No discipline records'**
  String get student360NoDisciplineRecords;

  /// No description provided for @student360DisciplineRecordsWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Warnings, cases, and actions will appear here.'**
  String get student360DisciplineRecordsWillAppear;

  /// No description provided for @student360DisciplineModule.
  ///
  /// In en, this message translates to:
  /// **'Discipline module'**
  String get student360DisciplineModule;

  /// No description provided for @student360CasesActions.
  ///
  /// In en, this message translates to:
  /// **'Cases & actions'**
  String get student360CasesActions;

  /// No description provided for @student360OnRecordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} on record'**
  String student360OnRecordCount(int count);

  /// No description provided for @student360Case.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get student360Case;

  /// No description provided for @resultProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Result processing'**
  String get resultProcessingTitle;

  /// No description provided for @resultProcessingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate rankings, GPA, and divisions from approved marks'**
  String get resultProcessingSubtitle;

  /// No description provided for @resultProcessingGenerateResults.
  ///
  /// In en, this message translates to:
  /// **'Generate results'**
  String get resultProcessingGenerateResults;

  /// No description provided for @resultProcessingNoResultsYet.
  ///
  /// In en, this message translates to:
  /// **'No results yet'**
  String get resultProcessingNoResultsYet;

  /// No description provided for @resultProcessingNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Approve mark sheets then generate class results.'**
  String get resultProcessingNoResultsMessage;

  /// No description provided for @resultProcessingExaminationOptional.
  ///
  /// In en, this message translates to:
  /// **'Examination (optional)'**
  String get resultProcessingExaminationOptional;

  /// No description provided for @resultProcessingByExamName.
  ///
  /// In en, this message translates to:
  /// **'By exam name'**
  String get resultProcessingByExamName;

  /// No description provided for @resultProcessingExamName.
  ///
  /// In en, this message translates to:
  /// **'Exam name'**
  String get resultProcessingExamName;

  /// No description provided for @resultProcessingExamNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mid Term Exam'**
  String get resultProcessingExamNameHint;

  /// No description provided for @resultProcessingClassHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Form 1'**
  String get resultProcessingClassHint;

  /// No description provided for @resultProcessingGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get resultProcessingGenerate;

  /// No description provided for @resultProcessingResultsGenerated.
  ///
  /// In en, this message translates to:
  /// **'Results generated'**
  String get resultProcessingResultsGenerated;

  /// No description provided for @resultProcessingPos.
  ///
  /// In en, this message translates to:
  /// **'Pos'**
  String get resultProcessingPos;

  /// No description provided for @resultProcessingAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get resultProcessingAverage;

  /// No description provided for @resultProcessingGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get resultProcessingGrade;

  /// No description provided for @resultProcessingGpa.
  ///
  /// In en, this message translates to:
  /// **'GPA'**
  String get resultProcessingGpa;

  /// No description provided for @resultProcessingDivision.
  ///
  /// In en, this message translates to:
  /// **'Division'**
  String get resultProcessingDivision;

  /// No description provided for @studentAcademicManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Student academic management'**
  String get studentAcademicManagementTitle;

  /// No description provided for @studentAcademicManagementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search, filter, transfer class/stream'**
  String get studentAcademicManagementSubtitle;

  /// No description provided for @studentAcademicPendingAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Pending admissions'**
  String get studentAcademicPendingAdmissions;

  /// No description provided for @studentAcademicAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get studentAcademicAll;

  /// No description provided for @studentAcademicNoEnrolledStudents.
  ///
  /// In en, this message translates to:
  /// **'No enrolled students'**
  String get studentAcademicNoEnrolledStudents;

  /// No description provided for @studentAcademicNoEnrolledMessage.
  ///
  /// In en, this message translates to:
  /// **'Students appear here after you approve their class and stream on Pending admissions.'**
  String get studentAcademicNoEnrolledMessage;

  /// No description provided for @studentAcademicTransferClassStream.
  ///
  /// In en, this message translates to:
  /// **'Transfer class/stream'**
  String get studentAcademicTransferClassStream;

  /// No description provided for @studentAcademicTransferStudent.
  ///
  /// In en, this message translates to:
  /// **'Transfer {name}'**
  String studentAcademicTransferStudent(String name);

  /// No description provided for @studentAcademicNewClass.
  ///
  /// In en, this message translates to:
  /// **'New class'**
  String get studentAcademicNewClass;

  /// No description provided for @studentAcademicNewStream.
  ///
  /// In en, this message translates to:
  /// **'New stream'**
  String get studentAcademicNewStream;

  /// No description provided for @studentAcademicTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get studentAcademicTransfer;

  /// No description provided for @studentAcademicTransferred.
  ///
  /// In en, this message translates to:
  /// **'{name} transferred'**
  String studentAcademicTransferred(String name);

  /// No description provided for @teacherAllocationCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher allocation center'**
  String get teacherAllocationCenterTitle;

  /// No description provided for @teacherAllocationCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Qualification-validated assignments · workload · timetable sync'**
  String get teacherAllocationCenterSubtitle;

  /// No description provided for @teacherAllocationNewAllocation.
  ///
  /// In en, this message translates to:
  /// **'New allocation'**
  String get teacherAllocationNewAllocation;

  /// No description provided for @teacherAllocationNoAllocations.
  ///
  /// In en, this message translates to:
  /// **'No allocations'**
  String get teacherAllocationNoAllocations;

  /// No description provided for @teacherAllocationNoAllocationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a teacher allocation to get started.'**
  String get teacherAllocationNoAllocationsMessage;

  /// No description provided for @teacherAllocationCreateAllocation.
  ///
  /// In en, this message translates to:
  /// **'Create allocation'**
  String get teacherAllocationCreateAllocation;

  /// No description provided for @teacherAllocationTeacherId.
  ///
  /// In en, this message translates to:
  /// **'Teacher ID (HR employee)'**
  String get teacherAllocationTeacherId;

  /// No description provided for @teacherAllocationTeacherName.
  ///
  /// In en, this message translates to:
  /// **'Teacher name *'**
  String get teacherAllocationTeacherName;

  /// No description provided for @teacherAllocationSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject *'**
  String get teacherAllocationSubject;

  /// No description provided for @teacherAllocationClass.
  ///
  /// In en, this message translates to:
  /// **'Class *'**
  String get teacherAllocationClass;

  /// No description provided for @teacherAllocationWeeklyHours.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours'**
  String get teacherAllocationWeeklyHours;

  /// No description provided for @teacherAllocationOverrideLimits.
  ///
  /// In en, this message translates to:
  /// **'Override qualification/workload limits'**
  String get teacherAllocationOverrideLimits;

  /// No description provided for @teacherAllocationOverrideReason.
  ///
  /// In en, this message translates to:
  /// **'Override reason *'**
  String get teacherAllocationOverrideReason;

  /// No description provided for @teacherAllocationAllocate.
  ///
  /// In en, this message translates to:
  /// **'Allocate'**
  String get teacherAllocationAllocate;

  /// No description provided for @teacherAllocationAllocations.
  ///
  /// In en, this message translates to:
  /// **'Allocations'**
  String get teacherAllocationAllocations;

  /// No description provided for @teacherAllocationWeeklyHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours'**
  String get teacherAllocationWeeklyHoursLabel;

  /// No description provided for @teacherAllocationUnassignedSubjects.
  ///
  /// In en, this message translates to:
  /// **'Unassigned subjects'**
  String get teacherAllocationUnassignedSubjects;

  /// No description provided for @teacherAllocationAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get teacherAllocationAnalytics;

  /// No description provided for @teacherAllocationTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get teacherAllocationTeacher;

  /// No description provided for @teacherAllocationTeacherNotQualified.
  ///
  /// In en, this message translates to:
  /// **'Teacher not qualified'**
  String get teacherAllocationTeacherNotQualified;

  /// No description provided for @teacherAllocationOverride.
  ///
  /// In en, this message translates to:
  /// **'Override'**
  String get teacherAllocationOverride;

  /// No description provided for @teacherAllocationSyllabus.
  ///
  /// In en, this message translates to:
  /// **'Syllabus: {covered} / {total} topics'**
  String teacherAllocationSyllabus(int covered, int total);

  /// No description provided for @teacherAllocationUpdateProgress.
  ///
  /// In en, this message translates to:
  /// **'Update progress'**
  String get teacherAllocationUpdateProgress;

  /// No description provided for @teacherAllocationUpdateSyllabusProgress.
  ///
  /// In en, this message translates to:
  /// **'Update syllabus progress'**
  String get teacherAllocationUpdateSyllabusProgress;

  /// No description provided for @teacherAllocationTopicsCovered.
  ///
  /// In en, this message translates to:
  /// **'Topics covered (of {total})'**
  String teacherAllocationTopicsCovered(int total);

  /// No description provided for @promotionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Promotion management'**
  String get promotionsTitle;

  /// No description provided for @promotionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review criteria · promote or repeat · Class Teacher → AM → Principal'**
  String get promotionsSubtitle;

  /// No description provided for @promotionsNoPending.
  ///
  /// In en, this message translates to:
  /// **'No pending promotions'**
  String get promotionsNoPending;

  /// No description provided for @promotionsNoPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Promotion lists will appear here.'**
  String get promotionsNoPendingMessage;

  /// No description provided for @promotionsRecommendation.
  ///
  /// In en, this message translates to:
  /// **'{currentClass} → {proposedClass} · Recommended: {recommendation}'**
  String promotionsRecommendation(
      String currentClass, String proposedClass, String recommendation);

  /// No description provided for @promotionsCriteriaNotMet.
  ///
  /// In en, this message translates to:
  /// **'Does not meet automatic promotion criteria'**
  String get promotionsCriteriaNotMet;

  /// No description provided for @promotionsRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get promotionsRepeat;

  /// No description provided for @promotionsGraduate.
  ///
  /// In en, this message translates to:
  /// **'Graduate'**
  String get promotionsGraduate;

  /// No description provided for @promotionsMarkedRepeat.
  ///
  /// In en, this message translates to:
  /// **'Marked for repeat'**
  String get promotionsMarkedRepeat;

  /// No description provided for @promotionsGraduated.
  ///
  /// In en, this message translates to:
  /// **'Graduated'**
  String get promotionsGraduated;

  /// No description provided for @promotionsApproved.
  ///
  /// In en, this message translates to:
  /// **'Promotion approved'**
  String get promotionsApproved;

  /// No description provided for @subjectGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject groups'**
  String get subjectGroupsTitle;

  /// No description provided for @subjectGroupsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Combination sets for O-Level and A-Level classes'**
  String get subjectGroupsSubtitle;

  /// No description provided for @subjectGroupsAddGroup.
  ///
  /// In en, this message translates to:
  /// **'Add group'**
  String get subjectGroupsAddGroup;

  /// No description provided for @subjectGroupsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No subject groups'**
  String get subjectGroupsEmptyTitle;

  /// No description provided for @subjectGroupsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create groups to bundle subjects for a class stream.'**
  String get subjectGroupsEmptyMessage;

  /// No description provided for @subjectGroupsGroupFallback.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get subjectGroupsGroupFallback;

  /// No description provided for @subjectGroupsClassSubjects.
  ///
  /// In en, this message translates to:
  /// **'{className} · {count} subjects'**
  String subjectGroupsClassSubjects(String className, int count);

  /// No description provided for @subjectGroupsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New subject group'**
  String get subjectGroupsNewTitle;

  /// No description provided for @subjectGroupsGroupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get subjectGroupsGroupName;

  /// No description provided for @subjectGroupsSubjectsComma.
  ///
  /// In en, this message translates to:
  /// **'Subjects (comma-separated)'**
  String get subjectGroupsSubjectsComma;

  /// No description provided for @subjectGroupsCreated.
  ///
  /// In en, this message translates to:
  /// **'Subject group created'**
  String get subjectGroupsCreated;

  /// No description provided for @reportCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Report cards'**
  String get reportCardsTitle;

  /// No description provided for @reportCardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate, submit for headmaster approval, then release to parents'**
  String get reportCardsSubtitle;

  /// No description provided for @reportCardsExportClassPdf.
  ///
  /// In en, this message translates to:
  /// **'Export class PDF'**
  String get reportCardsExportClassPdf;

  /// No description provided for @reportCardsSubmitDrafts.
  ///
  /// In en, this message translates to:
  /// **'Submit {count} draft(s) for headmaster approval'**
  String reportCardsSubmitDrafts(int count);

  /// No description provided for @reportCardsGenerateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate report cards'**
  String get reportCardsGenerateDialogTitle;

  /// No description provided for @reportCardsGeneratedMessage.
  ///
  /// In en, this message translates to:
  /// **'Report cards generated — submit for headmaster approval when ready'**
  String get reportCardsGeneratedMessage;

  /// No description provided for @reportCardsExportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Export class report cards'**
  String get reportCardsExportDialogTitle;

  /// No description provided for @reportCardsTermOptional.
  ///
  /// In en, this message translates to:
  /// **'Term (optional)'**
  String get reportCardsTermOptional;

  /// No description provided for @reportCardsExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get reportCardsExportPdf;

  /// No description provided for @reportCardsClassExported.
  ///
  /// In en, this message translates to:
  /// **'Class report cards exported'**
  String get reportCardsClassExported;

  /// No description provided for @reportCardsSentForApproval.
  ///
  /// In en, this message translates to:
  /// **'{count} report card(s) sent to headmaster for approval'**
  String reportCardsSentForApproval(int count);

  /// No description provided for @reportCardsRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{className} · {term} · Avg {average}% · Grade {grade} · Pos {position}'**
  String reportCardsRowSubtitle(String className, String term, String average,
      String grade, int position);

  /// No description provided for @reportCardsSubmitForHeadmasterApproval.
  ///
  /// In en, this message translates to:
  /// **'Submit for headmaster approval'**
  String get reportCardsSubmitForHeadmasterApproval;

  /// No description provided for @reportCardsPdfDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Report card PDF downloaded'**
  String get reportCardsPdfDownloaded;

  /// No description provided for @reportCardsStudentSentForApproval.
  ///
  /// In en, this message translates to:
  /// **'{studentName} sent to headmaster for approval'**
  String reportCardsStudentSentForApproval(String studentName);

  /// No description provided for @reportCardsAwaitingHeadmaster.
  ///
  /// In en, this message translates to:
  /// **'Awaiting headmaster'**
  String get reportCardsAwaitingHeadmaster;

  /// No description provided for @reportCardsReleasedToParents.
  ///
  /// In en, this message translates to:
  /// **'Released to parents'**
  String get reportCardsReleasedToParents;

  /// No description provided for @alumniGraduatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Alumni & graduates'**
  String get alumniGraduatesTitle;

  /// No description provided for @alumniGraduatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Students who completed or graduated from the school'**
  String get alumniGraduatesSubtitle;

  /// No description provided for @alumniCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load alumni'**
  String get alumniCouldNotLoad;

  /// No description provided for @alumniNoAlumniYet.
  ///
  /// In en, this message translates to:
  /// **'No alumni yet'**
  String get alumniNoAlumniYet;

  /// No description provided for @alumniNoAlumniMessage.
  ///
  /// In en, this message translates to:
  /// **'Graduated students will appear here after promotion workflow marks them ALUMNI or GRADUATED.'**
  String get alumniNoAlumniMessage;

  /// No description provided for @alumniStatusAlumni.
  ///
  /// In en, this message translates to:
  /// **'ALUMNI'**
  String get alumniStatusAlumni;

  /// No description provided for @alumniYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Year: {year}'**
  String alumniYearLabel(String year);

  /// No description provided for @alumniProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Alumni profile'**
  String get alumniProfileTitle;

  /// No description provided for @alumniProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Graduation record and academic history'**
  String get alumniProfileSubtitle;

  /// No description provided for @alumniNotFound.
  ///
  /// In en, this message translates to:
  /// **'Alumni not found'**
  String get alumniNotFound;

  /// No description provided for @alumniYearChip.
  ///
  /// In en, this message translates to:
  /// **'Year {year}'**
  String alumniYearChip(String year);

  /// No description provided for @alumniCouldNotLoadHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not load history: {error}'**
  String alumniCouldNotLoadHistory(String error);

  /// No description provided for @alumniNoArchivedSnapshots.
  ///
  /// In en, this message translates to:
  /// **'No archived academic snapshots yet.'**
  String get alumniNoArchivedSnapshots;

  /// No description provided for @timetableBuilderTitle.
  ///
  /// In en, this message translates to:
  /// **'Timetable builder'**
  String get timetableBuilderTitle;

  /// No description provided for @timetableBuilderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build schedules · detect conflicts · approve & publish'**
  String get timetableBuilderSubtitle;

  /// No description provided for @timetablePublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get timetablePublish;

  /// No description provided for @timetableAddSlot.
  ///
  /// In en, this message translates to:
  /// **'Add slot'**
  String get timetableAddSlot;

  /// No description provided for @timetableConflictsDetected.
  ///
  /// In en, this message translates to:
  /// **'{count} conflict(s) detected'**
  String timetableConflictsDetected(int count);

  /// No description provided for @timetablePublished.
  ///
  /// In en, this message translates to:
  /// **'Timetable published'**
  String get timetablePublished;

  /// No description provided for @timetableAddSlotDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add timetable slot'**
  String get timetableAddSlotDialogTitle;

  /// No description provided for @timetablePeriod.
  ///
  /// In en, this message translates to:
  /// **'Period {period}'**
  String timetablePeriod(int period);

  /// No description provided for @gradingSchemesTitle.
  ///
  /// In en, this message translates to:
  /// **'Grading schemes'**
  String get gradingSchemesTitle;

  /// No description provided for @gradingSchemesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A-F scales, class-specific schemes, NECTA alignment'**
  String get gradingSchemesSubtitle;

  /// No description provided for @gradingSchemesNewScheme.
  ///
  /// In en, this message translates to:
  /// **'New scheme'**
  String get gradingSchemesNewScheme;

  /// No description provided for @gradingSchemesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load grading schemes'**
  String get gradingSchemesLoadFailed;

  /// No description provided for @gradingSchemesClassLabel.
  ///
  /// In en, this message translates to:
  /// **'Class: {className}'**
  String gradingSchemesClassLabel(String className);

  /// No description provided for @gradingSchemesScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get gradingSchemesScore;

  /// No description provided for @gradingSchemesRemark.
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get gradingSchemesRemark;

  /// No description provided for @gradingSchemesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get gradingSchemesEdit;

  /// No description provided for @gradingSchemesCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create grading scheme'**
  String get gradingSchemesCreateTitle;

  /// No description provided for @gradingSchemesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit grading scheme'**
  String get gradingSchemesEditTitle;

  /// No description provided for @gradingSchemesSchemeName.
  ///
  /// In en, this message translates to:
  /// **'Scheme name'**
  String get gradingSchemesSchemeName;

  /// No description provided for @gradingSchemesSchemeType.
  ///
  /// In en, this message translates to:
  /// **'Scheme type'**
  String get gradingSchemesSchemeType;

  /// No description provided for @gradingSchemesApplicableClass.
  ///
  /// In en, this message translates to:
  /// **'Applicable class'**
  String get gradingSchemesApplicableClass;

  /// No description provided for @gradingSchemesGradeBands.
  ///
  /// In en, this message translates to:
  /// **'Grade bands'**
  String get gradingSchemesGradeBands;

  /// No description provided for @gradingSchemesMin.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get gradingSchemesMin;

  /// No description provided for @gradingSchemesMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get gradingSchemesMax;

  /// No description provided for @gradingSchemesGr.
  ///
  /// In en, this message translates to:
  /// **'Gr'**
  String get gradingSchemesGr;

  /// No description provided for @examinationsManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Examination management'**
  String get examinationsManagementTitle;

  /// No description provided for @examinationsManagementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Setup exams, generate timetables & invigilation'**
  String get examinationsManagementSubtitle;

  /// No description provided for @examinationsCreateExam.
  ///
  /// In en, this message translates to:
  /// **'Create exam'**
  String get examinationsCreateExam;

  /// No description provided for @examinationsGenerateExamTimetable.
  ///
  /// In en, this message translates to:
  /// **'Generate exam timetable'**
  String get examinationsGenerateExamTimetable;

  /// No description provided for @examinationsScheduleGenerated.
  ///
  /// In en, this message translates to:
  /// **'Exam schedule generated'**
  String get examinationsScheduleGenerated;

  /// No description provided for @examinationsClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get examinationsClose;

  /// No description provided for @examinationsCreateExamination.
  ///
  /// In en, this message translates to:
  /// **'Create examination'**
  String get examinationsCreateExamination;

  /// No description provided for @examinationsExamType.
  ///
  /// In en, this message translates to:
  /// **'Exam type'**
  String get examinationsExamType;

  /// No description provided for @examinationsAcademicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year: {year}'**
  String examinationsAcademicYear(String year);

  /// No description provided for @examinationsStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get examinationsStartDate;

  /// No description provided for @examinationsEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get examinationsEndDate;

  /// No description provided for @examinationsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get examinationsCreate;

  /// No description provided for @curriculumSubjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Curriculum & subjects'**
  String get curriculumSubjectsTitle;

  /// No description provided for @curriculumSubjectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subject catalog, types, and class assignments'**
  String get curriculumSubjectsSubtitle;

  /// No description provided for @curriculumAddSubject.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get curriculumAddSubject;

  /// No description provided for @curriculumSubjectCatalog.
  ///
  /// In en, this message translates to:
  /// **'Subject catalog'**
  String get curriculumSubjectCatalog;

  /// No description provided for @curriculumSubjectsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} subjects'**
  String curriculumSubjectsCount(int count);

  /// No description provided for @curriculumCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get curriculumCode;

  /// No description provided for @curriculumCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get curriculumCategory;

  /// No description provided for @curriculumType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get curriculumType;

  /// No description provided for @curriculumSubjectAssignments.
  ///
  /// In en, this message translates to:
  /// **'Subject assignments'**
  String get curriculumSubjectAssignments;

  /// No description provided for @curriculumAssignSubject.
  ///
  /// In en, this message translates to:
  /// **'Assign subject'**
  String get curriculumAssignSubject;

  /// No description provided for @curriculumSubjectName.
  ///
  /// In en, this message translates to:
  /// **'Subject name'**
  String get curriculumSubjectName;

  /// No description provided for @curriculumSubjectType.
  ///
  /// In en, this message translates to:
  /// **'Subject type'**
  String get curriculumSubjectType;

  /// No description provided for @curriculumAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get curriculumAssign;

  /// No description provided for @academicYearTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic year & terms'**
  String get academicYearTermsTitle;

  /// No description provided for @academicYearTermsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create years, manage terms, activate and lock'**
  String get academicYearTermsSubtitle;

  /// No description provided for @academicYearNewYear.
  ///
  /// In en, this message translates to:
  /// **'New year'**
  String get academicYearNewYear;

  /// No description provided for @academicYearLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load academic years'**
  String get academicYearLoadFailed;

  /// No description provided for @academicYearEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No academic years'**
  String get academicYearEmptyTitle;

  /// No description provided for @academicYearEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your first academic year to begin term management.'**
  String get academicYearEmptyMessage;

  /// No description provided for @academicYearNewYearDialog.
  ///
  /// In en, this message translates to:
  /// **'New academic year'**
  String get academicYearNewYearDialog;

  /// No description provided for @academicYearNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name (e.g. 2026)'**
  String get academicYearNameHint;

  /// No description provided for @academicYearStartDateHint.
  ///
  /// In en, this message translates to:
  /// **'Start date (YYYY-MM-DD)'**
  String get academicYearStartDateHint;

  /// No description provided for @academicYearEndDateHint.
  ///
  /// In en, this message translates to:
  /// **'End date (YYYY-MM-DD)'**
  String get academicYearEndDateHint;

  /// No description provided for @academicYearCreated.
  ///
  /// In en, this message translates to:
  /// **'Academic year created'**
  String get academicYearCreated;

  /// No description provided for @academicYearSetActive.
  ///
  /// In en, this message translates to:
  /// **'Set active'**
  String get academicYearSetActive;

  /// No description provided for @academicYearTermsCount.
  ///
  /// In en, this message translates to:
  /// **'Terms ({count})'**
  String academicYearTermsCount(int count);

  /// No description provided for @academicYearAddTerm.
  ///
  /// In en, this message translates to:
  /// **'Add term'**
  String get academicYearAddTerm;

  /// No description provided for @academicYearNoTermsYet.
  ///
  /// In en, this message translates to:
  /// **'No terms yet — add Term I, II, III as needed.'**
  String get academicYearNoTermsYet;

  /// No description provided for @academicYearAddTermFor.
  ///
  /// In en, this message translates to:
  /// **'Add term — {yearName}'**
  String academicYearAddTermFor(String yearName);

  /// No description provided for @academicYearTermName.
  ///
  /// In en, this message translates to:
  /// **'Term name'**
  String get academicYearTermName;

  /// No description provided for @academicCommunicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic communications'**
  String get academicCommunicationsTitle;

  /// No description provided for @academicCommunicationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMS · Email · App · Parent portal announcements'**
  String get academicCommunicationsSubtitle;

  /// No description provided for @academicCommunicationsNewAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'New announcement'**
  String get academicCommunicationsNewAnnouncement;

  /// No description provided for @academicCommunicationsAnnouncementSent.
  ///
  /// In en, this message translates to:
  /// **'Announcement sent'**
  String get academicCommunicationsAnnouncementSent;

  /// No description provided for @academicCommunicationsTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get academicCommunicationsTitleLabel;

  /// No description provided for @academicCommunicationsSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get academicCommunicationsSaveDraft;

  /// No description provided for @academicsHodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Head of Department — marks approval workflow'**
  String get academicsHodSubtitle;

  /// No description provided for @academicsHodWorkspace.
  ///
  /// In en, this message translates to:
  /// **'HOD workspace'**
  String get academicsHodWorkspace;

  /// No description provided for @academicsAllModulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Teaching & learning workspaces — full academic authority'**
  String get academicsAllModulesSubtitle;

  /// No description provided for @academicsAcademicMasterModules.
  ///
  /// In en, this message translates to:
  /// **'Academic Master modules'**
  String get academicsAcademicMasterModules;

  /// No description provided for @hrHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Staff records, payroll, leave, and attendance'**
  String get hrHubSubtitle;

  /// No description provided for @hrHubModules.
  ///
  /// In en, this message translates to:
  /// **'HR modules'**
  String get hrHubModules;

  /// No description provided for @hrReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'HR reports'**
  String get hrReportsTitle;

  /// No description provided for @hrReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Workforce analytics and exports'**
  String get hrReportsSubtitle;

  /// No description provided for @hrExportReport.
  ///
  /// In en, this message translates to:
  /// **'Export report'**
  String get hrExportReport;

  /// No description provided for @hrCouldNotLoadReport.
  ///
  /// In en, this message translates to:
  /// **'Could not load report'**
  String get hrCouldNotLoadReport;

  /// No description provided for @hrDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String hrDateLabel(String date);

  /// No description provided for @hrLatestRun.
  ///
  /// In en, this message translates to:
  /// **'Latest run: {period} · {status} · Net {net}'**
  String hrLatestRun(String period, String status, String net);

  /// No description provided for @hrRecordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} records'**
  String hrRecordsCount(int count);

  /// No description provided for @hrRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get hrRecord;

  /// No description provided for @hrLeaveApplicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave applications'**
  String get hrLeaveApplicationsTitle;

  /// No description provided for @hrLeaveApplicationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Apply, review, and track staff leave'**
  String get hrLeaveApplicationsSubtitle;

  /// No description provided for @hrApplyLeave.
  ///
  /// In en, this message translates to:
  /// **'Apply leave'**
  String get hrApplyLeave;

  /// No description provided for @hrCouldNotLoadLeave.
  ///
  /// In en, this message translates to:
  /// **'Could not load leave'**
  String get hrCouldNotLoadLeave;

  /// No description provided for @hrNoLeaveApplications.
  ///
  /// In en, this message translates to:
  /// **'No leave applications'**
  String get hrNoLeaveApplications;

  /// No description provided for @hrLeaveRequestsWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Staff leave requests will appear here.'**
  String get hrLeaveRequestsWillAppear;

  /// No description provided for @hrAddEmployeesBeforeLeave.
  ///
  /// In en, this message translates to:
  /// **'Add employees before applying leave'**
  String get hrAddEmployeesBeforeLeave;

  /// No description provided for @hrApplyForLeave.
  ///
  /// In en, this message translates to:
  /// **'Apply for leave'**
  String get hrApplyForLeave;

  /// No description provided for @hrEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get hrEmployee;

  /// No description provided for @hrLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Leave type'**
  String get hrLeaveType;

  /// No description provided for @hrDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get hrDays;

  /// No description provided for @hrReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get hrReason;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @hrLeaveApplicationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Leave application submitted'**
  String get hrLeaveApplicationSubmitted;

  /// No description provided for @hrLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave {action}'**
  String hrLeaveAction(String action);

  /// No description provided for @hrStage.
  ///
  /// In en, this message translates to:
  /// **'Stage: {stage}'**
  String hrStage(String stage);

  /// No description provided for @hrForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get hrForward;

  /// No description provided for @hrStaffAttendance.
  ///
  /// In en, this message translates to:
  /// **'Staff attendance'**
  String get hrStaffAttendance;

  /// No description provided for @hrDailyPresenceRegister.
  ///
  /// In en, this message translates to:
  /// **'Daily presence register'**
  String get hrDailyPresenceRegister;

  /// No description provided for @hrMarkAttendance.
  ///
  /// In en, this message translates to:
  /// **'Mark attendance'**
  String get hrMarkAttendance;

  /// No description provided for @hrCouldNotLoadAttendance.
  ///
  /// In en, this message translates to:
  /// **'Could not load attendance'**
  String get hrCouldNotLoadAttendance;

  /// No description provided for @hrMarkStaffAttendanceToday.
  ///
  /// In en, this message translates to:
  /// **'Mark staff attendance for today.'**
  String get hrMarkStaffAttendanceToday;

  /// No description provided for @hrDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get hrDate;

  /// No description provided for @hrCheckInTime.
  ///
  /// In en, this message translates to:
  /// **'Check-in time'**
  String get hrCheckInTime;

  /// No description provided for @hrAttendanceRecorded.
  ///
  /// In en, this message translates to:
  /// **'Attendance recorded'**
  String get hrAttendanceRecorded;

  /// No description provided for @hrEmployeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get hrEmployeesTitle;

  /// No description provided for @hrEmployeesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register and manage school staff records.'**
  String get hrEmployeesSubtitle;

  /// No description provided for @hrAddEmployee.
  ///
  /// In en, this message translates to:
  /// **'Add employee'**
  String get hrAddEmployee;

  /// No description provided for @hrCouldNotLoadEmployees.
  ///
  /// In en, this message translates to:
  /// **'Could not load employees'**
  String get hrCouldNotLoadEmployees;

  /// No description provided for @hrNoEmployeesYet.
  ///
  /// In en, this message translates to:
  /// **'No employees yet'**
  String get hrNoEmployeesYet;

  /// No description provided for @hrNoEmployeesMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the first staff member to start HR records.'**
  String get hrNoEmployeesMessage;

  /// No description provided for @hrCouldNotLoadEmployee.
  ///
  /// In en, this message translates to:
  /// **'Could not load employee'**
  String get hrCouldNotLoadEmployee;

  /// No description provided for @hrEnrollmentConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Enrollment confirmation'**
  String get hrEnrollmentConfirmation;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportPdf;

  /// No description provided for @subjectTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject Teacher'**
  String get subjectTeacherTitle;

  /// No description provided for @subjectTeacherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Teaching, assessments, marks & syllabus for your assigned subjects'**
  String get subjectTeacherSubtitle;

  /// No description provided for @subjectTeacherModules.
  ///
  /// In en, this message translates to:
  /// **'Subject teacher modules'**
  String get subjectTeacherModules;

  /// No description provided for @classTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Class Teacher'**
  String get classTeacherTitle;

  /// No description provided for @classTeacherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your assigned class — attendance, academics, discipline & welfare'**
  String get classTeacherSubtitle;

  /// No description provided for @classTeacherModules.
  ///
  /// In en, this message translates to:
  /// **'Class teacher modules'**
  String get classTeacherModules;

  /// No description provided for @timetableEngineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timetable engine'**
  String get timetableEngineTitle;

  /// No description provided for @timetableEngineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduling · clash detection · auto-generation · publication'**
  String get timetableEngineSubtitle;

  /// No description provided for @timetableEngineNewTimetable.
  ///
  /// In en, this message translates to:
  /// **'New timetable'**
  String get timetableEngineNewTimetable;

  /// No description provided for @timetableEngineActiveTimetables.
  ///
  /// In en, this message translates to:
  /// **'Active timetables'**
  String get timetableEngineActiveTimetables;

  /// No description provided for @timetableEngineClashAlerts.
  ///
  /// In en, this message translates to:
  /// **'Clash alerts'**
  String get timetableEngineClashAlerts;

  /// No description provided for @timetableEnginePublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get timetableEnginePublished;

  /// No description provided for @timetableEngineClashesDetected.
  ///
  /// In en, this message translates to:
  /// **'{count} scheduling clash(es) detected — resolve before publishing.'**
  String timetableEngineClashesDetected(String count);

  /// No description provided for @timetableEngineTimetables.
  ///
  /// In en, this message translates to:
  /// **'Timetables'**
  String get timetableEngineTimetables;

  /// No description provided for @timetableEngineNoTimetablesYet.
  ///
  /// In en, this message translates to:
  /// **'No timetables yet. Create one for a class, stream, or A-Level combination.'**
  String get timetableEngineNoTimetablesYet;

  /// No description provided for @timetableEngineCombinationOptional.
  ///
  /// In en, this message translates to:
  /// **'Combination (optional)'**
  String get timetableEngineCombinationOptional;

  /// No description provided for @timetableEngineCombinationHint.
  ///
  /// In en, this message translates to:
  /// **'PCM, PCB, HGE…'**
  String get timetableEngineCombinationHint;

  /// No description provided for @subjectTeacherLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading teaching overview…'**
  String get subjectTeacherLoadingOverview;

  /// No description provided for @subjectTeacherSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get subjectTeacherSignInAgain;

  /// No description provided for @subjectTeacherNoAssignments.
  ///
  /// In en, this message translates to:
  /// **'No assignments'**
  String get subjectTeacherNoAssignments;

  /// No description provided for @subjectTeacherYourSubject.
  ///
  /// In en, this message translates to:
  /// **'Your subject'**
  String get subjectTeacherYourSubject;

  /// No description provided for @subjectTeacherWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String subjectTeacherWelcome(String name);

  /// No description provided for @subjectTeacherWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Teach {subject}, enter marks, track syllabus coverage, and communicate with parents.'**
  String subjectTeacherWelcomeMessage(String subject);

  /// No description provided for @subjectTeacherTeachingSummary.
  ///
  /// In en, this message translates to:
  /// **'Teaching summary'**
  String get subjectTeacherTeachingSummary;

  /// No description provided for @subjectTeacherSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get subjectTeacherSubjects;

  /// No description provided for @subjectTeacherWeeklyLoad.
  ///
  /// In en, this message translates to:
  /// **'Weekly load'**
  String get subjectTeacherWeeklyLoad;

  /// No description provided for @subjectTeacherPendingMarks.
  ///
  /// In en, this message translates to:
  /// **'Pending marks'**
  String get subjectTeacherPendingMarks;

  /// No description provided for @subjectTeacherUpcomingTests.
  ///
  /// In en, this message translates to:
  /// **'Upcoming tests'**
  String get subjectTeacherUpcomingTests;

  /// No description provided for @subjectTeacherSyllabusCoverage.
  ///
  /// In en, this message translates to:
  /// **'Syllabus coverage'**
  String get subjectTeacherSyllabusCoverage;

  /// No description provided for @subjectTeacherMissingMarks.
  ///
  /// In en, this message translates to:
  /// **'Missing marks'**
  String get subjectTeacherMissingMarks;

  /// No description provided for @subjectTeacherStudentsAtRisk.
  ///
  /// In en, this message translates to:
  /// **'Students at risk'**
  String get subjectTeacherStudentsAtRisk;

  /// No description provided for @subjectTeacherAlertsTasks.
  ///
  /// In en, this message translates to:
  /// **'Alerts & tasks'**
  String get subjectTeacherAlertsTasks;

  /// No description provided for @subjectTeacherNoUrgentAlerts.
  ///
  /// In en, this message translates to:
  /// **'No urgent alerts'**
  String get subjectTeacherNoUrgentAlerts;

  /// No description provided for @subjectTeacherMarkAttendance.
  ///
  /// In en, this message translates to:
  /// **'Mark attendance'**
  String get subjectTeacherMarkAttendance;

  /// No description provided for @subjectTeacherEnterMarks.
  ///
  /// In en, this message translates to:
  /// **'Enter marks'**
  String get subjectTeacherEnterMarks;

  /// No description provided for @subjectTeacherMyTimetable.
  ///
  /// In en, this message translates to:
  /// **'My timetable'**
  String get subjectTeacherMyTimetable;

  /// No description provided for @subjectTeacherLogLesson.
  ///
  /// In en, this message translates to:
  /// **'Log lesson'**
  String get subjectTeacherLogLesson;

  /// No description provided for @subjectTeacherMessageParents.
  ///
  /// In en, this message translates to:
  /// **'Message parents'**
  String get subjectTeacherMessageParents;

  /// No description provided for @subjectTeacherSubjectAttendance.
  ///
  /// In en, this message translates to:
  /// **'Subject attendance'**
  String get subjectTeacherSubjectAttendance;

  /// No description provided for @subjectTeacherSubjectAttendanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Present · Absent · Late per lesson'**
  String get subjectTeacherSubjectAttendanceSubtitle;

  /// No description provided for @subjectTeacherNeedAssignmentsBeforeAttendance.
  ///
  /// In en, this message translates to:
  /// **'You need subject assignments before marking attendance.'**
  String get subjectTeacherNeedAssignmentsBeforeAttendance;

  /// No description provided for @subjectTeacherAttendanceSaved.
  ///
  /// In en, this message translates to:
  /// **'Subject attendance saved'**
  String get subjectTeacherAttendanceSaved;

  /// No description provided for @classTeacherLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading class overview…'**
  String get classTeacherLoadingOverview;

  /// No description provided for @classTeacherNoClassAssignment.
  ///
  /// In en, this message translates to:
  /// **'No class assignment'**
  String get classTeacherNoClassAssignment;

  /// No description provided for @classTeacherNoClassAssignmentMessage.
  ///
  /// In en, this message translates to:
  /// **'Ask HR or Academic Office to assign you as class teacher for a class and stream (e.g. Standard IV A) on your employee record.'**
  String get classTeacherNoClassAssignmentMessage;

  /// No description provided for @classTeacherYourClass.
  ///
  /// In en, this message translates to:
  /// **'Your class'**
  String get classTeacherYourClass;

  /// No description provided for @classTeacherWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String classTeacherWelcome(String name);

  /// No description provided for @classTeacherWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Manage {classLabel} — attendance, academic progress, discipline, and parent communication.'**
  String classTeacherWelcomeMessage(String classLabel);

  /// No description provided for @classTeacherClassSummary.
  ///
  /// In en, this message translates to:
  /// **'Class summary'**
  String get classTeacherClassSummary;

  /// No description provided for @classTeacherTotalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total students'**
  String get classTeacherTotalStudents;

  /// No description provided for @classTeacherNewAdmissions.
  ///
  /// In en, this message translates to:
  /// **'New admissions'**
  String get classTeacherNewAdmissions;

  /// No description provided for @classTeacherAttendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Attendance summary'**
  String get classTeacherAttendanceSummary;

  /// No description provided for @classTeacherPresentToday.
  ///
  /// In en, this message translates to:
  /// **'Present today'**
  String get classTeacherPresentToday;

  /// No description provided for @classTeacherAbsentToday.
  ///
  /// In en, this message translates to:
  /// **'Absent today'**
  String get classTeacherAbsentToday;

  /// No description provided for @classTeacherLateArrivals.
  ///
  /// In en, this message translates to:
  /// **'Late arrivals'**
  String get classTeacherLateArrivals;

  /// No description provided for @classTeacherAttendancePercent.
  ///
  /// In en, this message translates to:
  /// **'Attendance %'**
  String get classTeacherAttendancePercent;

  /// No description provided for @classTeacherClassPerformance.
  ///
  /// In en, this message translates to:
  /// **'Class performance'**
  String get classTeacherClassPerformance;

  /// No description provided for @classTeacherClassAverage.
  ///
  /// In en, this message translates to:
  /// **'Class average'**
  String get classTeacherClassAverage;

  /// No description provided for @classTeacherTopPerformers.
  ///
  /// In en, this message translates to:
  /// **'Top performers'**
  String get classTeacherTopPerformers;

  /// No description provided for @classTeacherViewAllAlertsMessages.
  ///
  /// In en, this message translates to:
  /// **'View all alerts & messages'**
  String get classTeacherViewAllAlertsMessages;

  /// No description provided for @classTeacherTakeAttendance.
  ///
  /// In en, this message translates to:
  /// **'Take attendance'**
  String get classTeacherTakeAttendance;

  /// No description provided for @classTeacherReportCardRemarks.
  ///
  /// In en, this message translates to:
  /// **'Report card remarks'**
  String get classTeacherReportCardRemarks;

  /// No description provided for @classTeacherNotifyParents.
  ///
  /// In en, this message translates to:
  /// **'Notify parents'**
  String get classTeacherNotifyParents;

  /// No description provided for @classTeacherDailyAttendance.
  ///
  /// In en, this message translates to:
  /// **'Daily attendance'**
  String get classTeacherDailyAttendance;

  /// No description provided for @classTeacherDailyAttendanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Present · Absent · Sick · Late · Excused'**
  String get classTeacherDailyAttendanceSubtitle;

  /// No description provided for @classTeacherCouldNotLoadRoster.
  ///
  /// In en, this message translates to:
  /// **'Could not load roster'**
  String get classTeacherCouldNotLoadRoster;

  /// No description provided for @classTeacherClassRosterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your class roster is empty.'**
  String get classTeacherClassRosterEmpty;

  /// No description provided for @classTeacherStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String classTeacherStatusLabel(String status);

  /// No description provided for @timetableEngineDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Timetable detail'**
  String get timetableEngineDetailTitle;

  /// No description provided for @timetableEngineALevelCombination.
  ///
  /// In en, this message translates to:
  /// **'A-Level combination: {code}'**
  String timetableEngineALevelCombination(String code);

  /// No description provided for @timetableEngineClassTimetable.
  ///
  /// In en, this message translates to:
  /// **'Class timetable'**
  String get timetableEngineClassTimetable;

  /// No description provided for @timetableEngineClashesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} clash(es)'**
  String timetableEngineClashesCount(int count);

  /// No description provided for @timetableEngineSchedulePeriods.
  ///
  /// In en, this message translates to:
  /// **'Schedule ({count} periods)'**
  String timetableEngineSchedulePeriods(int count);

  /// No description provided for @timetableEngineNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries — use Auto-generate or add manually.'**
  String get timetableEngineNoEntries;

  /// No description provided for @timetableEngineDoneAction.
  ///
  /// In en, this message translates to:
  /// **'Done: {action}'**
  String timetableEngineDoneAction(String action);

  /// No description provided for @subjectTeacherAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject analytics'**
  String get subjectTeacherAnalyticsTitle;

  /// No description provided for @subjectTeacherAnalyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Class average, pass rate & grade distribution'**
  String get subjectTeacherAnalyticsSubtitle;

  /// No description provided for @subjectTeacherPerformanceOverview.
  ///
  /// In en, this message translates to:
  /// **'Performance overview'**
  String get subjectTeacherPerformanceOverview;

  /// No description provided for @subjectTeacherFailureRate.
  ///
  /// In en, this message translates to:
  /// **'Failure rate'**
  String get subjectTeacherFailureRate;

  /// No description provided for @subjectTeacherGradeDistribution.
  ///
  /// In en, this message translates to:
  /// **'Grade distribution'**
  String get subjectTeacherGradeDistribution;

  /// No description provided for @subjectTeacherHighPerformers.
  ///
  /// In en, this message translates to:
  /// **'High performers'**
  String get subjectTeacherHighPerformers;

  /// No description provided for @subjectTeacherNeedsIntervention.
  ///
  /// In en, this message translates to:
  /// **'Needs intervention'**
  String get subjectTeacherNeedsIntervention;

  /// No description provided for @classTeacherExamMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Exam monitoring'**
  String get classTeacherExamMonitoring;

  /// No description provided for @subjectTeacherExamMonitoringSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View timetables · submit marks · cannot approve final results'**
  String get subjectTeacherExamMonitoringSubtitle;

  /// No description provided for @subjectTeacherExamTimetable.
  ///
  /// In en, this message translates to:
  /// **'Exam timetable'**
  String get subjectTeacherExamTimetable;

  /// No description provided for @subjectTeacherInvigilation.
  ///
  /// In en, this message translates to:
  /// **'Invigilation'**
  String get subjectTeacherInvigilation;

  /// No description provided for @subjectTeacherPendingMarkSubmission.
  ///
  /// In en, this message translates to:
  /// **'Pending mark submission'**
  String get subjectTeacherPendingMarkSubmission;

  /// No description provided for @subjectTeacherAssessmentsAwaitingMarks.
  ///
  /// In en, this message translates to:
  /// **'{count} assessment(s) awaiting marks'**
  String subjectTeacherAssessmentsAwaitingMarks(int count);

  /// No description provided for @subjectTeacherReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get subjectTeacherReportsTitle;

  /// No description provided for @subjectTeacherReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subject performance, pass/fail & grade analysis'**
  String get subjectTeacherReportsSubtitle;

  /// No description provided for @subjectTeacherSubjectPerformanceReport.
  ///
  /// In en, this message translates to:
  /// **'Subject performance report'**
  String get subjectTeacherSubjectPerformanceReport;

  /// No description provided for @subjectTeacherFailRate.
  ///
  /// In en, this message translates to:
  /// **'Fail rate'**
  String get subjectTeacherFailRate;

  /// No description provided for @subjectTeacherGradeAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Grade analysis'**
  String get subjectTeacherGradeAnalysis;

  /// No description provided for @subjectTeacherGradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grade {grade}'**
  String subjectTeacherGradeLabel(String grade);

  /// No description provided for @subjectTeacherStudentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} students'**
  String subjectTeacherStudentsCount(String count);

  /// No description provided for @classTeacherAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Class analytics'**
  String get classTeacherAnalyticsTitle;

  /// No description provided for @classTeacherAnalyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Academic, attendance & discipline trends'**
  String get classTeacherAnalyticsSubtitle;

  /// No description provided for @classTeacherClassOverview.
  ///
  /// In en, this message translates to:
  /// **'Class overview'**
  String get classTeacherClassOverview;

  /// No description provided for @classTeacherDisciplineCases.
  ///
  /// In en, this message translates to:
  /// **'Discipline cases'**
  String get classTeacherDisciplineCases;

  /// No description provided for @classTeacherAttendanceTrendLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Attendance trend (last 7 days)'**
  String get classTeacherAttendanceTrendLast7Days;

  /// No description provided for @classTeacherNoTrendData.
  ///
  /// In en, this message translates to:
  /// **'No trend data'**
  String get classTeacherNoTrendData;

  /// No description provided for @classTeacherViewOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{classLabel} — view only'**
  String classTeacherViewOnlySubtitle(String classLabel);

  /// No description provided for @classTeacherExamMonitoringNotice.
  ///
  /// In en, this message translates to:
  /// **'You can monitor exam readiness and results for your class. Creating exams, modifying grading systems, and approving final results require Academic Master authority.'**
  String get classTeacherExamMonitoringNotice;

  /// No description provided for @classTeacherClassParticipation.
  ///
  /// In en, this message translates to:
  /// **'Class participation'**
  String get classTeacherClassParticipation;

  /// No description provided for @classTeacherStudentsInClass.
  ///
  /// In en, this message translates to:
  /// **'Students in class'**
  String get classTeacherStudentsInClass;

  /// No description provided for @classTeacherActiveExamEligible.
  ///
  /// In en, this message translates to:
  /// **'Active (exam eligible)'**
  String get classTeacherActiveExamEligible;

  /// No description provided for @classTeacherPendingMarkApprovals.
  ///
  /// In en, this message translates to:
  /// **'Pending mark approvals'**
  String get classTeacherPendingMarkApprovals;

  /// No description provided for @classTeacherRecentResultsViewOnly.
  ///
  /// In en, this message translates to:
  /// **'Recent results (view only)'**
  String get classTeacherRecentResultsViewOnly;

  /// No description provided for @classTeacherStudentsBelowPassMark.
  ///
  /// In en, this message translates to:
  /// **'Students below pass mark'**
  String get classTeacherStudentsBelowPassMark;

  /// No description provided for @subjectTeacherStudentSubjectRecords.
  ///
  /// In en, this message translates to:
  /// **'Student subject records'**
  String get subjectTeacherStudentSubjectRecords;

  /// No description provided for @subjectTeacherStudentSubjectRecordsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View marks, attendance & progress — no fee access'**
  String get subjectTeacherStudentSubjectRecordsSubtitle;

  /// No description provided for @subjectTeacherNoClasses.
  ///
  /// In en, this message translates to:
  /// **'No classes'**
  String get subjectTeacherNoClasses;

  /// No description provided for @subjectTeacherNoAssignmentsMessage.
  ///
  /// In en, this message translates to:
  /// **'No subject assignments.'**
  String get subjectTeacherNoAssignmentsMessage;

  /// No description provided for @subjectTeacherAdmissionAttendanceMarks.
  ///
  /// In en, this message translates to:
  /// **'{admissionNo} · Subject attendance & marks'**
  String subjectTeacherAdmissionAttendanceMarks(String admissionNo);

  /// No description provided for @parentCommunicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent communication'**
  String get parentCommunicationTitle;

  /// No description provided for @subjectTeacherParentCommunicationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify parents about assessments, homework & progress'**
  String get subjectTeacherParentCommunicationSubtitle;

  /// No description provided for @subjectTeacherSendNotice.
  ///
  /// In en, this message translates to:
  /// **'Send notice'**
  String get subjectTeacherSendNotice;

  /// No description provided for @subjectTeacherYourClasses.
  ///
  /// In en, this message translates to:
  /// **'Your classes'**
  String get subjectTeacherYourClasses;

  /// No description provided for @subjectTeacherAssignmentParentsReached.
  ///
  /// In en, this message translates to:
  /// **'{count} subject assignment(s) — parents reached via class lists'**
  String subjectTeacherAssignmentParentsReached(int count);

  /// No description provided for @subjectTeacherNoNoticesSent.
  ///
  /// In en, this message translates to:
  /// **'No notices sent'**
  String get subjectTeacherNoNoticesSent;

  /// No description provided for @subjectTeacherNoNoticesSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Send SMS, email, or app notifications to parents of your students.'**
  String get subjectTeacherNoNoticesSentMessage;

  /// No description provided for @subjectTeacherSendParentNotice.
  ///
  /// In en, this message translates to:
  /// **'Send parent notice'**
  String get subjectTeacherSendParentNotice;

  /// No description provided for @subjectTeacherNoticeSentToParents.
  ///
  /// In en, this message translates to:
  /// **'Notice sent to parents'**
  String get subjectTeacherNoticeSentToParents;

  /// No description provided for @subjectTeacherRemarksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subject-specific comments — submit for Academic Master approval'**
  String get subjectTeacherRemarksSubtitle;

  /// No description provided for @subjectTeacherNoRemarksYet.
  ///
  /// In en, this message translates to:
  /// **'No remarks yet'**
  String get subjectTeacherNoRemarksYet;

  /// No description provided for @subjectTeacherNoRemarksYetMessage.
  ///
  /// In en, this message translates to:
  /// **'Add subject comments for students on your report cards.'**
  String get subjectTeacherNoRemarksYetMessage;

  /// No description provided for @subjectTeacherRemarksSubmitted.
  ///
  /// In en, this message translates to:
  /// **'{count} remark(s) submitted'**
  String subjectTeacherRemarksSubmitted(int count);

  /// No description provided for @subjectTeacherSubjectRemark.
  ///
  /// In en, this message translates to:
  /// **'Subject remark'**
  String get subjectTeacherSubjectRemark;

  /// No description provided for @studentNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Student name'**
  String get studentNameLabel;

  /// No description provided for @classTeacherStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Class students'**
  String get classTeacherStudentsTitle;

  /// No description provided for @classTeacherRosterLabel.
  ///
  /// In en, this message translates to:
  /// **'{classLabel} roster'**
  String classTeacherRosterLabel(String classLabel);

  /// No description provided for @classTeacherAssignedClassRoster.
  ///
  /// In en, this message translates to:
  /// **'Assigned class roster'**
  String get classTeacherAssignedClassRoster;

  /// No description provided for @classTeacherViewOnlyProfiles.
  ///
  /// In en, this message translates to:
  /// **'View-only student profiles for your class'**
  String get classTeacherViewOnlyProfiles;

  /// No description provided for @classTeacherCouldNotLoadStudents.
  ///
  /// In en, this message translates to:
  /// **'Could not load students'**
  String get classTeacherCouldNotLoadStudents;

  /// No description provided for @classTeacherNoStudentsAssignedYet.
  ///
  /// In en, this message translates to:
  /// **'No students are assigned to your class yet.'**
  String get classTeacherNoStudentsAssignedYet;

  /// No description provided for @classTeacherParentCommunicationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send notices about absences, academics & meetings'**
  String get classTeacherParentCommunicationSubtitle;

  /// No description provided for @classTeacherParentContacts.
  ///
  /// In en, this message translates to:
  /// **'Parent contacts'**
  String get classTeacherParentContacts;

  /// No description provided for @classTeacherFamiliesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} families in your class — view-only from student profiles'**
  String classTeacherFamiliesCount(int count);

  /// No description provided for @classTeacherNoNoticesSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Send SMS, email, or app notifications to parents.'**
  String get classTeacherNoNoticesSentMessage;

  /// No description provided for @classTeacherStudentFamily.
  ///
  /// In en, this message translates to:
  /// **'Student / family'**
  String get classTeacherStudentFamily;

  /// No description provided for @classTeacherNoticeSentVia.
  ///
  /// In en, this message translates to:
  /// **'Notice sent via {channel}'**
  String classTeacherNoticeSentVia(String channel);

  /// No description provided for @classTeacherDisciplineTitle.
  ///
  /// In en, this message translates to:
  /// **'Class discipline'**
  String get classTeacherDisciplineTitle;

  /// No description provided for @classTeacherDisciplineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record and track discipline incidents in your class'**
  String get classTeacherDisciplineSubtitle;

  /// No description provided for @classTeacherNewRecord.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get classTeacherNewRecord;

  /// No description provided for @classTeacherNoDisciplineRecords.
  ///
  /// In en, this message translates to:
  /// **'No discipline records'**
  String get classTeacherNoDisciplineRecords;

  /// No description provided for @classTeacherNoDisciplineRecordsMessage.
  ///
  /// In en, this message translates to:
  /// **'Log incidents to track follow-up and parent communication.'**
  String get classTeacherNoDisciplineRecordsMessage;

  /// No description provided for @classTeacherDisciplineRecord.
  ///
  /// In en, this message translates to:
  /// **'Discipline record'**
  String get classTeacherDisciplineRecord;

  /// No description provided for @classTeacherStudentIdOptional.
  ///
  /// In en, this message translates to:
  /// **'Student ID (optional)'**
  String get classTeacherStudentIdOptional;

  /// No description provided for @classTeacherIncidentType.
  ///
  /// In en, this message translates to:
  /// **'Incident type'**
  String get classTeacherIncidentType;

  /// No description provided for @classTeacherDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get classTeacherDescription;

  /// No description provided for @classTeacherActionTaken.
  ///
  /// In en, this message translates to:
  /// **'Action taken'**
  String get classTeacherActionTaken;

  /// No description provided for @classTeacherLogged.
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get classTeacherLogged;

  /// No description provided for @classTeacherDisciplineRecordSaved.
  ///
  /// In en, this message translates to:
  /// **'Discipline record saved'**
  String get classTeacherDisciplineRecordSaved;

  /// No description provided for @classTeacherStudentWelfareTitle.
  ///
  /// In en, this message translates to:
  /// **'Student welfare'**
  String get classTeacherStudentWelfareTitle;

  /// No description provided for @classTeacherStudentWelfareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track interventions for at-risk students'**
  String get classTeacherStudentWelfareSubtitle;

  /// No description provided for @classTeacherNewCase.
  ///
  /// In en, this message translates to:
  /// **'New case'**
  String get classTeacherNewCase;

  /// No description provided for @classTeacherNoWelfareCases.
  ///
  /// In en, this message translates to:
  /// **'No welfare cases'**
  String get classTeacherNoWelfareCases;

  /// No description provided for @classTeacherNoWelfareCasesMessage.
  ///
  /// In en, this message translates to:
  /// **'Create intervention records for students needing support.'**
  String get classTeacherNoWelfareCasesMessage;

  /// No description provided for @classTeacherNewWelfareCase.
  ///
  /// In en, this message translates to:
  /// **'New welfare case'**
  String get classTeacherNewWelfareCase;

  /// No description provided for @classTeacherIssueType.
  ///
  /// In en, this message translates to:
  /// **'Issue type'**
  String get classTeacherIssueType;

  /// No description provided for @classTeacherPromotionRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Promotion recommendations'**
  String get classTeacherPromotionRecommendations;

  /// No description provided for @classTeacherPromotionRecommendationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recommend promote, repeat, or transfer — Academic Master approves'**
  String get classTeacherPromotionRecommendationsSubtitle;

  /// No description provided for @classTeacherRecommend.
  ///
  /// In en, this message translates to:
  /// **'Recommend'**
  String get classTeacherRecommend;

  /// No description provided for @classTeacherNoRecommendationsYet.
  ///
  /// In en, this message translates to:
  /// **'No recommendations yet'**
  String get classTeacherNoRecommendationsYet;

  /// No description provided for @classTeacherNoRecommendationsYetMessage.
  ///
  /// In en, this message translates to:
  /// **'Submit promotion recommendations with supporting remarks at end of term.'**
  String get classTeacherNoRecommendationsYetMessage;

  /// No description provided for @classTeacherPromotionRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Promotion recommendation'**
  String get classTeacherPromotionRecommendation;

  /// No description provided for @classTeacherRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Recommendation'**
  String get classTeacherRecommendation;

  /// No description provided for @classTeacherRemarksEvidence.
  ///
  /// In en, this message translates to:
  /// **'Remarks & evidence'**
  String get classTeacherRemarksEvidence;

  /// No description provided for @classTeacherRecommendationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Recommendation submitted to Academic Master'**
  String get classTeacherRecommendationSubmitted;

  /// No description provided for @channelLabel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get channelLabel;

  /// No description provided for @subjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subjectLabel;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @studentLabel.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get studentLabel;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @classTeacherRemarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Report card remarks'**
  String get classTeacherRemarksTitle;

  /// No description provided for @submitForApproval.
  ///
  /// In en, this message translates to:
  /// **'Submit for approval'**
  String get submitForApproval;

  /// No description provided for @classTeacherAddRemark.
  ///
  /// In en, this message translates to:
  /// **'Add remark'**
  String get classTeacherAddRemark;

  /// No description provided for @classTeacherRemarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get classTeacherRemarkLabel;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @downloadLabel.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadLabel;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @streamLabel.
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get streamLabel;

  /// No description provided for @periodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodLabel;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @createLabel.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createLabel;

  /// No description provided for @communicationCenter.
  ///
  /// In en, this message translates to:
  /// **'Communication center'**
  String get communicationCenter;

  /// No description provided for @subjectTeacherAssignmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject assignments'**
  String get subjectTeacherAssignmentsTitle;

  /// No description provided for @subjectTeacherAssignmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View-only — assigned by Academic Master'**
  String get subjectTeacherAssignmentsSubtitle;

  /// No description provided for @subjectTeacherTeachingTimetable.
  ///
  /// In en, this message translates to:
  /// **'Teaching timetable'**
  String get subjectTeacherTeachingTimetable;

  /// No description provided for @subjectTeacherDayPeriod.
  ///
  /// In en, this message translates to:
  /// **'{day} · Period {period}'**
  String subjectTeacherDayPeriod(String day, String period);

  /// No description provided for @subjectTeacherLessonPlanning.
  ///
  /// In en, this message translates to:
  /// **'Lesson planning'**
  String get subjectTeacherLessonPlanning;

  /// No description provided for @subjectTeacherLessonPlanningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scheme of work & lesson plans'**
  String get subjectTeacherLessonPlanningSubtitle;

  /// No description provided for @subjectTeacherSchemeOfWork.
  ///
  /// In en, this message translates to:
  /// **'Scheme of work'**
  String get subjectTeacherSchemeOfWork;

  /// No description provided for @subjectTeacherWeeklyTopics.
  ///
  /// In en, this message translates to:
  /// **'Weekly topics'**
  String get subjectTeacherWeeklyTopics;

  /// No description provided for @subjectTeacherWeekTopic.
  ///
  /// In en, this message translates to:
  /// **'Week {week}: {topic}'**
  String subjectTeacherWeekTopic(String week, String topic);

  /// No description provided for @subjectTeacherLessonPlans.
  ///
  /// In en, this message translates to:
  /// **'Lesson plans'**
  String get subjectTeacherLessonPlans;

  /// No description provided for @subjectTeacherNoLessonPlans.
  ///
  /// In en, this message translates to:
  /// **'No lesson plans'**
  String get subjectTeacherNoLessonPlans;

  /// No description provided for @subjectTeacherNoLessonPlansMessage.
  ///
  /// In en, this message translates to:
  /// **'Create lesson plans for your classes.'**
  String get subjectTeacherNoLessonPlansMessage;

  /// No description provided for @subjectTeacherNoticesAlerts.
  ///
  /// In en, this message translates to:
  /// **'Notices & alerts'**
  String get subjectTeacherNoticesAlerts;

  /// No description provided for @subjectTeacherNoticesAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'School announcements and quick links'**
  String get subjectTeacherNoticesAlertsSubtitle;

  /// No description provided for @subjectTeacherQuickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick links'**
  String get subjectTeacherQuickLinks;

  /// No description provided for @subjectTeacherSendNoticesToParents.
  ///
  /// In en, this message translates to:
  /// **'Send notices to parents of your students'**
  String get subjectTeacherSendNoticesToParents;

  /// No description provided for @subjectTeacherSubjectCommentsForReportCards.
  ///
  /// In en, this message translates to:
  /// **'Subject comments for report cards'**
  String get subjectTeacherSubjectCommentsForReportCards;

  /// No description provided for @subjectTeacherSchoolWideMessagesAlerts.
  ///
  /// In en, this message translates to:
  /// **'School-wide messages and alerts'**
  String get subjectTeacherSchoolWideMessagesAlerts;

  /// No description provided for @subjectTeacherNoNotices.
  ///
  /// In en, this message translates to:
  /// **'No notices'**
  String get subjectTeacherNoNotices;

  /// No description provided for @subjectTeacherNoNoticesMessage.
  ///
  /// In en, this message translates to:
  /// **'Parent notices you send appear under Parent communication.'**
  String get subjectTeacherNoNoticesMessage;

  /// No description provided for @subjectTeacherTeachingDiary.
  ///
  /// In en, this message translates to:
  /// **'Teaching diary'**
  String get subjectTeacherTeachingDiary;

  /// No description provided for @subjectTeacherTeachingDiarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log what you taught each lesson — daily teaching record'**
  String get subjectTeacherTeachingDiarySubtitle;

  /// No description provided for @subjectTeacherNoDiaryEntries.
  ///
  /// In en, this message translates to:
  /// **'No diary entries'**
  String get subjectTeacherNoDiaryEntries;

  /// No description provided for @subjectTeacherNoDiaryEntriesMessage.
  ///
  /// In en, this message translates to:
  /// **'Record topics taught and lesson notes after each class.'**
  String get subjectTeacherNoDiaryEntriesMessage;

  /// No description provided for @subjectTeacherDiaryEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{date} · Period {period} · {classStream}\n{notes}'**
  String subjectTeacherDiaryEntrySubtitle(
      String date, String period, String classStream, String notes);

  /// No description provided for @subjectTeacherTopicTaught.
  ///
  /// In en, this message translates to:
  /// **'Topic taught'**
  String get subjectTeacherTopicTaught;

  /// No description provided for @subjectTeacherLessonLogged.
  ///
  /// In en, this message translates to:
  /// **'Lesson logged'**
  String get subjectTeacherLessonLogged;

  /// No description provided for @subjectTeacherAssignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get subjectTeacherAssignments;

  /// No description provided for @subjectTeacherHomeworkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Homework, classwork, projects & practicals'**
  String get subjectTeacherHomeworkSubtitle;

  /// No description provided for @subjectTeacherNoHomeworkMessage.
  ///
  /// In en, this message translates to:
  /// **'Create homework or projects for your classes.'**
  String get subjectTeacherNoHomeworkMessage;

  /// No description provided for @subjectTeacherHomeworkRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{classStream} · Due {dueDate} · {marks} marks · {type}'**
  String subjectTeacherHomeworkRowSubtitle(
      String classStream, String dueDate, String marks, String type);

  /// No description provided for @subjectTeacherAssessmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assessments'**
  String get subjectTeacherAssessmentsTitle;

  /// No description provided for @subjectTeacherAssessmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'CA, quizzes, tests, midterm & terminal exams'**
  String get subjectTeacherAssessmentsSubtitle;

  /// No description provided for @subjectTeacherAssessmentsRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{classStream} · {type} · Max {maxMarks} · Weight {weight}%'**
  String subjectTeacherAssessmentsRowSubtitle(
      String classStream, String type, String maxMarks, String weight);

  /// No description provided for @subjectTeacherTimetableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly teaching schedule — required before subject attendance'**
  String get subjectTeacherTimetableSubtitle;

  /// No description provided for @subjectTeacherNoTimetable.
  ///
  /// In en, this message translates to:
  /// **'No timetable'**
  String get subjectTeacherNoTimetable;

  /// No description provided for @subjectTeacherNoTimetableMessage.
  ///
  /// In en, this message translates to:
  /// **'Ask Academic Office to publish your teaching timetable.'**
  String get subjectTeacherNoTimetableMessage;

  /// No description provided for @subjectTeacherRoomLabel.
  ///
  /// In en, this message translates to:
  /// **'Room {room}'**
  String subjectTeacherRoomLabel(String room);

  /// No description provided for @subjectTeacherMarksEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Marks entry'**
  String get subjectTeacherMarksEntryTitle;

  /// No description provided for @subjectTeacherMarksEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bulk entry · submit → HOD → Academic Master'**
  String get subjectTeacherMarksEntrySubtitle;

  /// No description provided for @subjectTeacherNewAssessment.
  ///
  /// In en, this message translates to:
  /// **'New assessment'**
  String get subjectTeacherNewAssessment;

  /// No description provided for @subjectTeacherSubmitMarks.
  ///
  /// In en, this message translates to:
  /// **'Submit marks'**
  String get subjectTeacherSubmitMarks;

  /// No description provided for @subjectTeacherAssessmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get subjectTeacherAssessmentLabel;

  /// No description provided for @subjectTeacherInvalidScore.
  ///
  /// In en, this message translates to:
  /// **'Invalid score'**
  String get subjectTeacherInvalidScore;

  /// No description provided for @subjectTeacherMaxMarks.
  ///
  /// In en, this message translates to:
  /// **'Max marks'**
  String get subjectTeacherMaxMarks;

  /// No description provided for @subjectTeacherWeightPercent.
  ///
  /// In en, this message translates to:
  /// **'Weight %'**
  String get subjectTeacherWeightPercent;

  /// No description provided for @subjectTeacherAssessmentCreated.
  ///
  /// In en, this message translates to:
  /// **'Assessment \"{name}\" created'**
  String subjectTeacherAssessmentCreated(String name);

  /// No description provided for @subjectTeacherMarksSubmittedReadonly.
  ///
  /// In en, this message translates to:
  /// **'Marks submitted — read-only until approval'**
  String get subjectTeacherMarksSubmittedReadonly;

  /// No description provided for @subjectTeacherCreateAssessmentForClass.
  ///
  /// In en, this message translates to:
  /// **'Create an assessment for this class, subject and stream before entering marks.'**
  String get subjectTeacherCreateAssessmentForClass;

  /// No description provided for @subjectTeacherNoStudentsInClass.
  ///
  /// In en, this message translates to:
  /// **'No students found in this class and stream.'**
  String get subjectTeacherNoStudentsInClass;

  /// No description provided for @subjectTeacherMarksSaved.
  ///
  /// In en, this message translates to:
  /// **'Marks saved'**
  String get subjectTeacherMarksSaved;

  /// No description provided for @subjectTeacherMaxStatus.
  ///
  /// In en, this message translates to:
  /// **'Max {maxMarks} · {status}'**
  String subjectTeacherMaxStatus(String maxMarks, String status);

  /// No description provided for @subjectTeacherScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get subjectTeacherScoreLabel;

  /// No description provided for @subjectTeacherLearningMaterials.
  ///
  /// In en, this message translates to:
  /// **'Learning materials'**
  String get subjectTeacherLearningMaterials;

  /// No description provided for @subjectTeacherLearningMaterialsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notes, PDFs, worksheets & videos for student portal'**
  String get subjectTeacherLearningMaterialsSubtitle;

  /// No description provided for @subjectTeacherNoMaterials.
  ///
  /// In en, this message translates to:
  /// **'No materials'**
  String get subjectTeacherNoMaterials;

  /// No description provided for @subjectTeacherNoMaterialsMessage.
  ///
  /// In en, this message translates to:
  /// **'Upload notes, PDFs, worksheets, or short videos by topic.'**
  String get subjectTeacherNoMaterialsMessage;

  /// No description provided for @subjectTeacherUploadMaterial.
  ///
  /// In en, this message translates to:
  /// **'Upload material'**
  String get subjectTeacherUploadMaterial;

  /// No description provided for @subjectTeacherNeedAssignmentsBeforeMaterials.
  ///
  /// In en, this message translates to:
  /// **'You need subject assignments before uploading materials.'**
  String get subjectTeacherNeedAssignmentsBeforeMaterials;

  /// No description provided for @subjectTeacherCouldNotReadFile.
  ///
  /// In en, this message translates to:
  /// **'Could not read file. Try a smaller file or another browser.'**
  String get subjectTeacherCouldNotReadFile;

  /// No description provided for @subjectTeacherFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File too large — maximum size is 5 MB.'**
  String get subjectTeacherFileTooLarge;

  /// No description provided for @subjectTeacherClassSubject.
  ///
  /// In en, this message translates to:
  /// **'Class & subject'**
  String get subjectTeacherClassSubject;

  /// No description provided for @subjectTeacherTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Algebra worksheet week 3'**
  String get subjectTeacherTitleHint;

  /// No description provided for @subjectTeacherTopicUnit.
  ///
  /// In en, this message translates to:
  /// **'Topic / unit'**
  String get subjectTeacherTopicUnit;

  /// No description provided for @subjectTeacherTopicHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Fractions'**
  String get subjectTeacherTopicHint;

  /// No description provided for @subjectTeacherChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file (PDF, Word, image, video)'**
  String get subjectTeacherChooseFile;

  /// No description provided for @subjectTeacherReplaceFile.
  ///
  /// In en, this message translates to:
  /// **'Replace file'**
  String get subjectTeacherReplaceFile;

  /// No description provided for @subjectTeacherFillTitleTopicChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Fill in title, topic, and choose a file.'**
  String get subjectTeacherFillTitleTopicChooseFile;

  /// No description provided for @subjectTeacherMaterialUploaded.
  ///
  /// In en, this message translates to:
  /// **'Material uploaded'**
  String get subjectTeacherMaterialUploaded;

  /// No description provided for @subjectTeacherNoFileAttached.
  ///
  /// In en, this message translates to:
  /// **'No file attached to this material.'**
  String get subjectTeacherNoFileAttached;

  /// No description provided for @subjectTeacherDisciplineReferrals.
  ///
  /// In en, this message translates to:
  /// **'Discipline referrals'**
  String get subjectTeacherDisciplineReferrals;

  /// No description provided for @subjectTeacherDisciplineReferralsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report misconduct observed during your lessons'**
  String get subjectTeacherDisciplineReferralsSubtitle;

  /// No description provided for @subjectTeacherNewReferral.
  ///
  /// In en, this message translates to:
  /// **'New referral'**
  String get subjectTeacherNewReferral;

  /// No description provided for @subjectTeacherNoReferrals.
  ///
  /// In en, this message translates to:
  /// **'No referrals'**
  String get subjectTeacherNoReferrals;

  /// No description provided for @subjectTeacherNoReferralsMessage.
  ///
  /// In en, this message translates to:
  /// **'Refer serious or repeated misconduct to the Discipline Officer.'**
  String get subjectTeacherNoReferralsMessage;

  /// No description provided for @subjectTeacherDisciplineReferral.
  ///
  /// In en, this message translates to:
  /// **'Discipline referral'**
  String get subjectTeacherDisciplineReferral;

  /// No description provided for @subjectTeacherIncidentDescription.
  ///
  /// In en, this message translates to:
  /// **'Incident description'**
  String get subjectTeacherIncidentDescription;

  /// No description provided for @subjectTeacherSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get subjectTeacherSeverity;

  /// No description provided for @subjectTeacherReferralSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Referral submitted'**
  String get subjectTeacherReferralSubmitted;

  /// No description provided for @subjectTeacherStudentLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Student leave'**
  String get subjectTeacherStudentLeaveTitle;

  /// No description provided for @subjectTeacherStudentLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View-only — approved leave for students in your classes'**
  String get subjectTeacherStudentLeaveSubtitle;

  /// No description provided for @subjectTeacherNoActiveLeave.
  ///
  /// In en, this message translates to:
  /// **'No active leave'**
  String get subjectTeacherNoActiveLeave;

  /// No description provided for @subjectTeacherNoActiveLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'Students on approved leave in your classes will appear here.'**
  String get subjectTeacherNoActiveLeaveMessage;

  /// No description provided for @subjectTeacherSyllabusCoverageTitle.
  ///
  /// In en, this message translates to:
  /// **'Syllabus coverage'**
  String get subjectTeacherSyllabusCoverageTitle;

  /// No description provided for @subjectTeacherSyllabusCoverageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track topics covered & generate reports'**
  String get subjectTeacherSyllabusCoverageSubtitle;

  /// No description provided for @subjectTeacherRecordTopic.
  ///
  /// In en, this message translates to:
  /// **'Record topic'**
  String get subjectTeacherRecordTopic;

  /// No description provided for @subjectTeacherCoverageSummary.
  ///
  /// In en, this message translates to:
  /// **'Coverage summary'**
  String get subjectTeacherCoverageSummary;

  /// No description provided for @subjectTeacherCoveragePercent.
  ///
  /// In en, this message translates to:
  /// **'Coverage %'**
  String get subjectTeacherCoveragePercent;

  /// No description provided for @subjectTeacherCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get subjectTeacherCompleted;

  /// No description provided for @subjectTeacherRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get subjectTeacherRemaining;

  /// No description provided for @subjectTeacherDelayed.
  ///
  /// In en, this message translates to:
  /// **'Delayed'**
  String get subjectTeacherDelayed;

  /// No description provided for @subjectTeacherRecordTopicCovered.
  ///
  /// In en, this message translates to:
  /// **'Record topic covered'**
  String get subjectTeacherRecordTopicCovered;

  /// No description provided for @subjectTeacherTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get subjectTeacherTopic;

  /// No description provided for @classTeacherAcademicMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Academic monitoring'**
  String get classTeacherAcademicMonitoring;

  /// No description provided for @classTeacherAcademicMonitoringSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exam results, rankings & missing marks'**
  String get classTeacherAcademicMonitoringSubtitle;

  /// No description provided for @classTeacherMissingSubjectMarks.
  ///
  /// In en, this message translates to:
  /// **'Missing subject marks'**
  String get classTeacherMissingSubjectMarks;

  /// No description provided for @classTeacherTopPerformingStudents.
  ///
  /// In en, this message translates to:
  /// **'Top performing students'**
  String get classTeacherTopPerformingStudents;

  /// No description provided for @classTeacherNoDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get classTeacherNoDataYet;

  /// No description provided for @classTeacherStudentsRequiringSupport.
  ///
  /// In en, this message translates to:
  /// **'Students requiring support'**
  String get classTeacherStudentsRequiringSupport;

  /// No description provided for @classTeacherNoStudentsFlagged.
  ///
  /// In en, this message translates to:
  /// **'No students flagged'**
  String get classTeacherNoStudentsFlagged;

  /// No description provided for @classTeacherDecliningPerformanceOrMissingMarks.
  ///
  /// In en, this message translates to:
  /// **'Declining performance or missing marks'**
  String get classTeacherDecliningPerformanceOrMissingMarks;

  /// No description provided for @actionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actionsTitle;

  /// No description provided for @classTeacherNotifySubjectTeachersOrAcademicOffice.
  ///
  /// In en, this message translates to:
  /// **'Notify subject teachers or Academic Office'**
  String get classTeacherNotifySubjectTeachersOrAcademicOffice;

  /// No description provided for @classTeacherNotifySubjectTeachersMissingMarks.
  ///
  /// In en, this message translates to:
  /// **'Notify subject teachers about missing marks'**
  String get classTeacherNotifySubjectTeachersMissingMarks;

  /// No description provided for @classTeacherNotificationQueued.
  ///
  /// In en, this message translates to:
  /// **'Notification queued for subject teachers'**
  String get classTeacherNotificationQueued;

  /// No description provided for @classTeacherEscalateToAcademicMaster.
  ///
  /// In en, this message translates to:
  /// **'Escalate to Academic Master'**
  String get classTeacherEscalateToAcademicMaster;

  /// No description provided for @classTeacherEscalationSent.
  ///
  /// In en, this message translates to:
  /// **'Escalation sent to Academic Office'**
  String get classTeacherEscalationSent;

  /// No description provided for @timetableEngineAutoGenerate.
  ///
  /// In en, this message translates to:
  /// **'Auto-generate'**
  String get timetableEngineAutoGenerate;

  /// No description provided for @timetableEngineSubmitForReview.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get timetableEngineSubmitForReview;

  /// No description provided for @timetableEngineAcademicApproval.
  ///
  /// In en, this message translates to:
  /// **'Academic approval'**
  String get timetableEngineAcademicApproval;

  /// No description provided for @subjectTeacherAssessmentTypeExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get subjectTeacherAssessmentTypeExam;

  /// No description provided for @subjectTeacherAssessmentTypeTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get subjectTeacherAssessmentTypeTest;

  /// No description provided for @subjectTeacherAssessmentTypeAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get subjectTeacherAssessmentTypeAssignment;

  /// No description provided for @communicationCenterHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Communication & approvals'**
  String get communicationCenterHubTitle;

  /// No description provided for @communicationCenterHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Workflow actions, alerts, announcements, messages, and emergencies'**
  String get communicationCenterHubSubtitle;

  /// No description provided for @communicationCenterCouldNotLoadCenter.
  ///
  /// In en, this message translates to:
  /// **'Could not load center: {error}'**
  String communicationCenterCouldNotLoadCenter(String error);

  /// No description provided for @communicationCenterUnifiedInbox.
  ///
  /// In en, this message translates to:
  /// **'Unified inbox'**
  String get communicationCenterUnifiedInbox;

  /// No description provided for @communicationCenterApprovalQueue.
  ///
  /// In en, this message translates to:
  /// **'Approval queue'**
  String get communicationCenterApprovalQueue;

  /// No description provided for @communicationCenterAllChannelsOneFeed.
  ///
  /// In en, this message translates to:
  /// **'All channels in one feed'**
  String get communicationCenterAllChannelsOneFeed;

  /// No description provided for @communicationCenterPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String communicationCenterPendingCount(String count);

  /// No description provided for @communicationCenterAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get communicationCenterAnnouncements;

  /// No description provided for @communicationCenterSchoolWideNotices.
  ///
  /// In en, this message translates to:
  /// **'School-wide notices'**
  String get communicationCenterSchoolWideNotices;

  /// No description provided for @communicationCenterMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get communicationCenterMessages;

  /// No description provided for @communicationCenterDirectCommunication.
  ///
  /// In en, this message translates to:
  /// **'Direct communication'**
  String get communicationCenterDirectCommunication;

  /// No description provided for @communicationCenterEmergencyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Emergency alerts'**
  String get communicationCenterEmergencyAlerts;

  /// No description provided for @communicationCenterActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String communicationCenterActiveCount(String count);

  /// No description provided for @communicationCenterPublishAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Publish announcement'**
  String get communicationCenterPublishAnnouncement;

  /// No description provided for @communicationCenterBroadcastParentsStaff.
  ///
  /// In en, this message translates to:
  /// **'Broadcast to parents & staff'**
  String get communicationCenterBroadcastParentsStaff;

  /// No description provided for @communicationCenterEmergencyBroadcast.
  ///
  /// In en, this message translates to:
  /// **'Emergency broadcast'**
  String get communicationCenterEmergencyBroadcast;

  /// No description provided for @communicationCenterHighPriorityCampusAlert.
  ///
  /// In en, this message translates to:
  /// **'High-priority campus alert'**
  String get communicationCenterHighPriorityCampusAlert;

  /// No description provided for @communicationCenterAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get communicationCenterAuditLog;

  /// No description provided for @communicationCenterActivity.
  ///
  /// In en, this message translates to:
  /// **'Communication center activity'**
  String get communicationCenterActivity;

  /// No description provided for @communicationCenterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get communicationCenterUnread;

  /// No description provided for @communicationCenterApprovals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get communicationCenterApprovals;

  /// No description provided for @communicationCenterTotalItems.
  ///
  /// In en, this message translates to:
  /// **'Total items'**
  String get communicationCenterTotalItems;

  /// No description provided for @communicationCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Communication center'**
  String get communicationCenterTitle;

  /// No description provided for @communicationCenterSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Sent successfully'**
  String get communicationCenterSentSuccessfully;

  /// No description provided for @communicationCenterSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get communicationCenterSendMessage;

  /// No description provided for @communicationCenterEmergencyAlert.
  ///
  /// In en, this message translates to:
  /// **'Emergency alert'**
  String get communicationCenterEmergencyAlert;

  /// No description provided for @communicationCenterAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Alert title'**
  String get communicationCenterAlertTitle;

  /// No description provided for @communicationCenterSubjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject / title'**
  String get communicationCenterSubjectTitle;

  /// No description provided for @communicationCenterPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get communicationCenterPriority;

  /// No description provided for @highLabel.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get highLabel;

  /// No description provided for @mediumLabel.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get mediumLabel;

  /// No description provided for @lowLabel.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get lowLabel;

  /// No description provided for @communicationCenterEmergencyType.
  ///
  /// In en, this message translates to:
  /// **'Emergency type'**
  String get communicationCenterEmergencyType;

  /// No description provided for @communicationCenterGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get communicationCenterGeneral;

  /// No description provided for @communicationCenterSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get communicationCenterSecurity;

  /// No description provided for @communicationCenterMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get communicationCenterMedical;

  /// No description provided for @communicationCenterWeatherNaturalEvent.
  ///
  /// In en, this message translates to:
  /// **'Weather / natural event'**
  String get communicationCenterWeatherNaturalEvent;

  /// No description provided for @communicationCenterLockdown.
  ///
  /// In en, this message translates to:
  /// **'Lockdown'**
  String get communicationCenterLockdown;

  /// No description provided for @communicationCenterEmergencyInstructions.
  ///
  /// In en, this message translates to:
  /// **'Emergency instructions'**
  String get communicationCenterEmergencyInstructions;

  /// No description provided for @communicationCenterBroadcastNow.
  ///
  /// In en, this message translates to:
  /// **'Broadcast now'**
  String get communicationCenterBroadcastNow;

  /// No description provided for @communicationCenterInboxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approvals, notifications, announcements, messages & emergencies'**
  String get communicationCenterInboxSubtitle;

  /// No description provided for @allLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allLabel;

  /// No description provided for @communicationCenterCouldNotLoadInbox.
  ///
  /// In en, this message translates to:
  /// **'Could not load inbox'**
  String get communicationCenterCouldNotLoadInbox;

  /// No description provided for @communicationCenterInboxClear.
  ///
  /// In en, this message translates to:
  /// **'Inbox is clear'**
  String get communicationCenterInboxClear;

  /// No description provided for @communicationCenterInboxClearMessage.
  ///
  /// In en, this message translates to:
  /// **'New workflow items and alerts will appear here.'**
  String get communicationCenterInboxClearMessage;

  /// No description provided for @communicationCenterApprovalQueueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Workflow, leave, academics, finance, discipline & executive items'**
  String get communicationCenterApprovalQueueSubtitle;

  /// No description provided for @communicationCenterCouldNotLoadApprovals.
  ///
  /// In en, this message translates to:
  /// **'Could not load approvals'**
  String get communicationCenterCouldNotLoadApprovals;

  /// No description provided for @communicationCenterNoPendingApprovals.
  ///
  /// In en, this message translates to:
  /// **'No pending approvals'**
  String get communicationCenterNoPendingApprovals;

  /// No description provided for @communicationCenterUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You are up to date.'**
  String get communicationCenterUpToDate;

  /// No description provided for @communicationCenterModulePrefix.
  ///
  /// In en, this message translates to:
  /// **'Module:'**
  String get communicationCenterModulePrefix;

  /// No description provided for @communicationCenterAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Communication audit'**
  String get communicationCenterAuditTitle;

  /// No description provided for @communicationCenterAuditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read, publish, broadcast, and acknowledge actions'**
  String get communicationCenterAuditSubtitle;

  /// No description provided for @communicationCenterCouldNotLoadAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Could not load audit log'**
  String get communicationCenterCouldNotLoadAuditLog;

  /// No description provided for @communicationCenterNoAuditEntriesYet.
  ///
  /// In en, this message translates to:
  /// **'No audit entries yet'**
  String get communicationCenterNoAuditEntriesYet;

  /// No description provided for @communicationCenterSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get communicationCenterSendTo;

  /// No description provided for @communicationCenterAudienceStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get communicationCenterAudienceStaff;

  /// No description provided for @communicationCenterAudienceParents.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get communicationCenterAudienceParents;

  /// No description provided for @communicationCenterAudienceEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get communicationCenterAudienceEveryone;

  /// No description provided for @communicationCenterEveryoneHint.
  ///
  /// In en, this message translates to:
  /// **'Alert all active staff and all parents with linked students.'**
  String get communicationCenterEveryoneHint;

  /// No description provided for @communicationCenterRecipientScope.
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get communicationCenterRecipientScope;

  /// No description provided for @communicationCenterAllStaff.
  ///
  /// In en, this message translates to:
  /// **'All staff'**
  String get communicationCenterAllStaff;

  /// No description provided for @communicationCenterAllParents.
  ///
  /// In en, this message translates to:
  /// **'All parents'**
  String get communicationCenterAllParents;

  /// No description provided for @communicationCenterByRole.
  ///
  /// In en, this message translates to:
  /// **'By role'**
  String get communicationCenterByRole;

  /// No description provided for @communicationCenterSelectStaff.
  ///
  /// In en, this message translates to:
  /// **'Select staff members'**
  String get communicationCenterSelectStaff;

  /// No description provided for @communicationCenterSelectParent.
  ///
  /// In en, this message translates to:
  /// **'Select parent(s)'**
  String get communicationCenterSelectParent;

  /// No description provided for @communicationCenterByClassBatch.
  ///
  /// In en, this message translates to:
  /// **'By class / stream'**
  String get communicationCenterByClassBatch;

  /// No description provided for @communicationCenterNoRolesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No staff roles available'**
  String get communicationCenterNoRolesAvailable;

  /// No description provided for @communicationCenterNoRecipientsFound.
  ///
  /// In en, this message translates to:
  /// **'No matching recipients'**
  String get communicationCenterNoRecipientsFound;

  /// No description provided for @communicationCenterLinkedChildren.
  ///
  /// In en, this message translates to:
  /// **'linked children'**
  String get communicationCenterLinkedChildren;

  /// No description provided for @communicationCenterClassBatch.
  ///
  /// In en, this message translates to:
  /// **'Class batch'**
  String get communicationCenterClassBatch;

  /// No description provided for @communicationCenterAllStaffHint.
  ///
  /// In en, this message translates to:
  /// **'Message will be delivered to every active staff account, including headmaster.'**
  String get communicationCenterAllStaffHint;

  /// No description provided for @communicationCenterAllParentsHint.
  ///
  /// In en, this message translates to:
  /// **'Message will be delivered to all parents with linked students.'**
  String get communicationCenterAllParentsHint;

  /// No description provided for @communicationCenterSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all ({count})'**
  String communicationCenterSelectAll(int count);

  /// No description provided for @communicationCenterStaffInSelectedRoles.
  ///
  /// In en, this message translates to:
  /// **'Staff in selected roles ({count})'**
  String communicationCenterStaffInSelectedRoles(int count);

  /// No description provided for @communicationCenterParentsInClass.
  ///
  /// In en, this message translates to:
  /// **'Parents in selected class ({count})'**
  String communicationCenterParentsInClass(int count);

  /// No description provided for @communicationCenterNoStaffInRoles.
  ///
  /// In en, this message translates to:
  /// **'No staff accounts match the selected roles'**
  String get communicationCenterNoStaffInRoles;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approvals, attendance, finance & escalation alerts'**
  String get notificationsSubtitle;

  /// No description provided for @familyLabel.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familyLabel;

  /// No description provided for @revenueLabel.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenueLabel;

  /// No description provided for @feesPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Fees & payments'**
  String get feesPaymentsTitle;

  /// No description provided for @financeTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get financeTitle;

  /// No description provided for @financeInvoicesLinkedChildrenOnly.
  ///
  /// In en, this message translates to:
  /// **'Invoices for your linked children only'**
  String get financeInvoicesLinkedChildrenOnly;

  /// No description provided for @financeInvoicesCollectionsBalances.
  ///
  /// In en, this message translates to:
  /// **'Invoices, collections, and fee balances'**
  String get financeInvoicesCollectionsBalances;

  /// No description provided for @financeNewInvoice.
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get financeNewInvoice;

  /// No description provided for @financeCouldNotLoadData.
  ///
  /// In en, this message translates to:
  /// **'Could not load finance data'**
  String get financeCouldNotLoadData;

  /// No description provided for @financeTotalBilled.
  ///
  /// In en, this message translates to:
  /// **'Total billed'**
  String get financeTotalBilled;

  /// No description provided for @financeCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get financeCollected;

  /// No description provided for @financeOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get financeOutstanding;

  /// No description provided for @invoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceLabel;

  /// No description provided for @dueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dueLabel;

  /// No description provided for @paidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidLabel;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @financeSearchInvoices.
  ///
  /// In en, this message translates to:
  /// **'Search invoices...'**
  String get financeSearchInvoices;

  /// No description provided for @financePaymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get financePaymentRecorded;

  /// No description provided for @failedWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String failedWithError(String error);

  /// No description provided for @financeRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get financeRecordPayment;

  /// No description provided for @financeRecordPaymentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Post fee collection against an invoice'**
  String get financeRecordPaymentSubtitle;

  /// No description provided for @financeCouldNotLoadInvoices.
  ///
  /// In en, this message translates to:
  /// **'Could not load invoices: {error}'**
  String financeCouldNotLoadInvoices(String error);

  /// No description provided for @financeSelectInvoice.
  ///
  /// In en, this message translates to:
  /// **'Select an invoice'**
  String get financeSelectInvoice;

  /// No description provided for @financeAmountTzs.
  ///
  /// In en, this message translates to:
  /// **'Amount (TZS)'**
  String get financeAmountTzs;

  /// No description provided for @financeAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount required'**
  String get financeAmountRequired;

  /// No description provided for @financeEnterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get financeEnterValidAmount;

  /// No description provided for @financePaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get financePaymentMethod;

  /// No description provided for @financeSavePrintReceipt.
  ///
  /// In en, this message translates to:
  /// **'Save & print receipt'**
  String get financeSavePrintReceipt;

  /// No description provided for @financeFeeCollection.
  ///
  /// In en, this message translates to:
  /// **'Fee collection'**
  String get financeFeeCollection;

  /// No description provided for @financeInvoicesLinkedChildren.
  ///
  /// In en, this message translates to:
  /// **'Invoices for your linked children'**
  String get financeInvoicesLinkedChildren;

  /// No description provided for @financeInvoicesBalancesReceipts.
  ///
  /// In en, this message translates to:
  /// **'Invoices, balances, and receipts'**
  String get financeInvoicesBalancesReceipts;

  /// No description provided for @financeViewFeeReceipt.
  ///
  /// In en, this message translates to:
  /// **'View fee receipt'**
  String get financeViewFeeReceipt;

  /// No description provided for @financeFeeCategories.
  ///
  /// In en, this message translates to:
  /// **'Fee categories'**
  String get financeFeeCategories;

  /// No description provided for @financeFeeCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Active fee structures for billing runs'**
  String get financeFeeCategoriesSubtitle;

  /// No description provided for @financeCouldNotLoadFeeStructures.
  ///
  /// In en, this message translates to:
  /// **'Could not load fee structures'**
  String get financeCouldNotLoadFeeStructures;

  /// No description provided for @financeNoFeeStructures.
  ///
  /// In en, this message translates to:
  /// **'No fee structures'**
  String get financeNoFeeStructures;

  /// No description provided for @financeNoFeeStructuresMessage.
  ///
  /// In en, this message translates to:
  /// **'Create fee structures on the server (finance API) or enable MySQL billing.'**
  String get financeNoFeeStructuresMessage;

  /// No description provided for @financeActiveFeeStructures.
  ///
  /// In en, this message translates to:
  /// **'Active fee structures'**
  String get financeActiveFeeStructures;

  /// No description provided for @financeFeeStructure.
  ///
  /// In en, this message translates to:
  /// **'Fee structure'**
  String get financeFeeStructure;

  /// No description provided for @activeLabel.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get activeLabel;

  /// No description provided for @financeUseFeeCollectionHint.
  ///
  /// In en, this message translates to:
  /// **'Use Fee collection and billing runs to generate invoices from these structures.'**
  String get financeUseFeeCollectionHint;

  /// No description provided for @workflowMyRequests.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get workflowMyRequests;

  /// No description provided for @workflowPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approvals, escalations, and clearance pipelines'**
  String get workflowPageSubtitle;

  /// No description provided for @analyticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsLabel;

  /// No description provided for @workflowSearchSemantic.
  ///
  /// In en, this message translates to:
  /// **'Search workflow requests'**
  String get workflowSearchSemantic;

  /// No description provided for @workflowSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by request ID, type, or stage…'**
  String get workflowSearchHint;

  /// No description provided for @workflowFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load workflows'**
  String get workflowFailedToLoad;

  /// No description provided for @workflowNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No workflow requests'**
  String get workflowNoRequests;

  /// No description provided for @workflowNoRequestsMessage.
  ///
  /// In en, this message translates to:
  /// **'Requests created by parents or staff will show up here.'**
  String get workflowNoRequestsMessage;

  /// No description provided for @noMatchesLabel.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noMatchesLabel;

  /// No description provided for @tryDifferentSearchTerm.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term.'**
  String get tryDifferentSearchTerm;

  /// No description provided for @workflowRequestDetail.
  ///
  /// In en, this message translates to:
  /// **'{type} · Stage {stage}'**
  String workflowRequestDetail(String type, String stage);

  /// No description provided for @intelligenceEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Intelligence'**
  String get intelligenceEyebrow;

  /// No description provided for @workflowAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Workflow analytics'**
  String get workflowAnalyticsTitle;

  /// No description provided for @workflowAnalyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approval rates, SLA performance, and stage funnel'**
  String get workflowAnalyticsSubtitle;

  /// No description provided for @policyLabel.
  ///
  /// In en, this message translates to:
  /// **'Policy'**
  String get policyLabel;

  /// No description provided for @workflowFailedAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Failed analytics: {error}'**
  String workflowFailedAnalytics(String error);

  /// No description provided for @workflowTotalRequests.
  ///
  /// In en, this message translates to:
  /// **'Total requests'**
  String get workflowTotalRequests;

  /// No description provided for @approvalRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Approval rate'**
  String get approvalRateLabel;

  /// No description provided for @rejectionRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rejection rate'**
  String get rejectionRateLabel;

  /// No description provided for @workflowAvgActionsPerRequest.
  ///
  /// In en, this message translates to:
  /// **'Avg actions / request'**
  String get workflowAvgActionsPerRequest;

  /// No description provided for @outcomeDistribution.
  ///
  /// In en, this message translates to:
  /// **'Outcome distribution'**
  String get outcomeDistribution;

  /// No description provided for @approvedLabel.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approvedLabel;

  /// No description provided for @rejectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejectedLabel;

  /// No description provided for @stageFunnelLabel.
  ///
  /// In en, this message translates to:
  /// **'Stage funnel'**
  String get stageFunnelLabel;

  /// No description provided for @workflowSlaProfiles.
  ///
  /// In en, this message translates to:
  /// **'SLA profiles'**
  String get workflowSlaProfiles;

  /// No description provided for @trendUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Trend unavailable: {error}'**
  String trendUnavailable(String error);

  /// No description provided for @workflowSlaProfilesByType.
  ///
  /// In en, this message translates to:
  /// **'SLA profiles by workflow type'**
  String get workflowSlaProfilesByType;

  /// No description provided for @workflowSlaHoursEntry.
  ///
  /// In en, this message translates to:
  /// **'{key}: {value}h'**
  String workflowSlaHoursEntry(String key, String value);

  /// No description provided for @workflowBreachEntry.
  ///
  /// In en, this message translates to:
  /// **'Breach {key}: {value}'**
  String workflowBreachEntry(String key, String value);

  /// No description provided for @workflowSlaPolicyControls.
  ///
  /// In en, this message translates to:
  /// **'SLA policy controls'**
  String get workflowSlaPolicyControls;

  /// No description provided for @workflowFailedLoadingSla.
  ///
  /// In en, this message translates to:
  /// **'Failed loading SLA settings: {error}'**
  String workflowFailedLoadingSla(String error);

  /// No description provided for @workflowAdminSlaPolicyControls.
  ///
  /// In en, this message translates to:
  /// **'Admin SLA policy controls'**
  String get workflowAdminSlaPolicyControls;

  /// No description provided for @workflowAdjustHoursPerCategory.
  ///
  /// In en, this message translates to:
  /// **'Adjust hours per workflow category'**
  String get workflowAdjustHoursPerCategory;

  /// No description provided for @workflowBoardingHours.
  ///
  /// In en, this message translates to:
  /// **'Boarding (hours)'**
  String get workflowBoardingHours;

  /// No description provided for @workflowMedicalHours.
  ///
  /// In en, this message translates to:
  /// **'Medical (hours)'**
  String get workflowMedicalHours;

  /// No description provided for @workflowDayScholarHours.
  ///
  /// In en, this message translates to:
  /// **'Day Scholar (hours)'**
  String get workflowDayScholarHours;

  /// No description provided for @savingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get savingLabel;

  /// No description provided for @workflowUpdateSlaPolicies.
  ///
  /// In en, this message translates to:
  /// **'Update SLA Policies'**
  String get workflowUpdateSlaPolicies;

  /// No description provided for @workflowEnterValidSlaHours.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid SLA hours'**
  String get workflowEnterValidSlaHours;

  /// No description provided for @workflowSlaProfilesUpdated.
  ///
  /// In en, this message translates to:
  /// **'SLA profiles updated'**
  String get workflowSlaProfilesUpdated;

  /// No description provided for @workflowTimelineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline and actions'**
  String get workflowTimelineSubtitle;

  /// No description provided for @workflowTimelineUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Timeline unavailable'**
  String get workflowTimelineUnavailable;

  /// No description provided for @workflowApprovalPipeline.
  ///
  /// In en, this message translates to:
  /// **'Approval pipeline'**
  String get workflowApprovalPipeline;

  /// No description provided for @workflowClearanceStages.
  ///
  /// In en, this message translates to:
  /// **'Clearance stages'**
  String get workflowClearanceStages;

  /// No description provided for @workflowCurrentStage.
  ///
  /// In en, this message translates to:
  /// **'Current stage · {stage}'**
  String workflowCurrentStage(String stage);

  /// No description provided for @workflowTakeAction.
  ///
  /// In en, this message translates to:
  /// **'Take action'**
  String get workflowTakeAction;

  /// No description provided for @workflowTakeActionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit a review, recommendation, or decision'**
  String get workflowTakeActionSubtitle;

  /// No description provided for @workflowActionReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get workflowActionReview;

  /// No description provided for @workflowActionRecommend.
  ///
  /// In en, this message translates to:
  /// **'Recommend'**
  String get workflowActionRecommend;

  /// No description provided for @workflowActionEscalate.
  ///
  /// In en, this message translates to:
  /// **'Escalate'**
  String get workflowActionEscalate;

  /// No description provided for @workflowActionReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get workflowActionReject;

  /// No description provided for @workflowActionFinalApprove.
  ///
  /// In en, this message translates to:
  /// **'Final approve'**
  String get workflowActionFinalApprove;

  /// No description provided for @workflowSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit action'**
  String get workflowSubmitAction;

  /// No description provided for @workflowActionSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Workflow action submitted'**
  String get workflowActionSubmitted;

  /// No description provided for @workflowSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Submit failed: {error}'**
  String workflowSubmitFailed(String error);

  /// No description provided for @workflowActivityHistory.
  ///
  /// In en, this message translates to:
  /// **'Activity history'**
  String get workflowActivityHistory;

  /// No description provided for @workflowRecordedActions.
  ///
  /// In en, this message translates to:
  /// **'{count} recorded actions'**
  String workflowRecordedActions(int count);

  /// No description provided for @workflowNoActionsYet.
  ///
  /// In en, this message translates to:
  /// **'No actions recorded yet.'**
  String get workflowNoActionsYet;

  /// No description provided for @workflowSystemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Module map and step-by-step pipelines on the Kimara Islamic Centre platform'**
  String get workflowSystemsSubtitle;

  /// No description provided for @workflowMyApprovals.
  ///
  /// In en, this message translates to:
  /// **'My approvals'**
  String get workflowMyApprovals;

  /// No description provided for @workflowHowDelloWorks.
  ///
  /// In en, this message translates to:
  /// **'How the system works'**
  String get workflowHowDelloWorks;

  /// No description provided for @workflowHowDelloWorksDesc.
  ///
  /// In en, this message translates to:
  /// **'Each system handles daily operations. Workflows connect departments in order — tap any step to go there.'**
  String get workflowHowDelloWorksDesc;

  /// No description provided for @workflowCatalogCounts.
  ///
  /// In en, this message translates to:
  /// **'{systems} systems · {workflows} workflows · {roles} roles'**
  String workflowCatalogCounts(int systems, int workflows, int roles);

  /// No description provided for @workflowsTab.
  ///
  /// In en, this message translates to:
  /// **'Workflows'**
  String get workflowsTab;

  /// No description provided for @rolesTab.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get rolesTab;

  /// No description provided for @erpModules.
  ///
  /// In en, this message translates to:
  /// **'ERP modules'**
  String get erpModules;

  /// No description provided for @workflowPipelineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{system} · {count} steps'**
  String workflowPipelineSubtitle(String system, int count);

  /// No description provided for @optionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalLabel;

  /// No description provided for @openLabel.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openLabel;

  /// No description provided for @workflowSearchRolesHint.
  ///
  /// In en, this message translates to:
  /// **'Search roles, modules, or tasks…'**
  String get workflowSearchRolesHint;

  /// No description provided for @responsibleModules.
  ///
  /// In en, this message translates to:
  /// **'Responsible modules'**
  String get responsibleModules;

  /// No description provided for @keyTasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Key tasks'**
  String get keyTasksLabel;

  /// No description provided for @workflowOpenWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Open {role} workspace'**
  String workflowOpenWorkspace(String role);

  /// No description provided for @workflowPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Workflow policy'**
  String get workflowPolicyTitle;

  /// No description provided for @workflowPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Channels, timeouts, escalation matrix, and automation'**
  String get workflowPolicySubtitle;

  /// No description provided for @adminRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'Admin role required'**
  String get adminRoleRequired;

  /// No description provided for @workflowFailedLoadPolicy.
  ///
  /// In en, this message translates to:
  /// **'Failed to load policy: {error}'**
  String workflowFailedLoadPolicy(String error);

  /// No description provided for @workflowNotificationChannels.
  ///
  /// In en, this message translates to:
  /// **'Notification channels'**
  String get workflowNotificationChannels;

  /// No description provided for @workflowStageTimeouts.
  ///
  /// In en, this message translates to:
  /// **'Stage timeouts (hours)'**
  String get workflowStageTimeouts;

  /// No description provided for @workflowEscalationMatrix.
  ///
  /// In en, this message translates to:
  /// **'Escalation matrix'**
  String get workflowEscalationMatrix;

  /// No description provided for @workflowInvalidTimeout.
  ///
  /// In en, this message translates to:
  /// **'Invalid timeout for {key}'**
  String workflowInvalidTimeout(String key);

  /// No description provided for @workflowEscalationRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'Escalation role required for {key}'**
  String workflowEscalationRoleRequired(String key);

  /// No description provided for @workflowPolicyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Workflow policy updated'**
  String get workflowPolicyUpdated;

  /// No description provided for @workflowSavePolicy.
  ///
  /// In en, this message translates to:
  /// **'Save Policy'**
  String get workflowSavePolicy;

  /// No description provided for @workflowRunTimeoutScan.
  ///
  /// In en, this message translates to:
  /// **'Run Timeout Scan'**
  String get workflowRunTimeoutScan;

  /// No description provided for @workflowRefreshEvents.
  ///
  /// In en, this message translates to:
  /// **'Refresh Events'**
  String get workflowRefreshEvents;

  /// No description provided for @workflowTimeoutScanCompleted.
  ///
  /// In en, this message translates to:
  /// **'Timeout scan completed. Escalations: {count}'**
  String workflowTimeoutScanCompleted(String count);

  /// No description provided for @workflowTimeoutScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Timeout scan failed: {error}'**
  String workflowTimeoutScanFailed(String error);

  /// No description provided for @workflowRecentEscalationEvents.
  ///
  /// In en, this message translates to:
  /// **'Recent escalation events'**
  String get workflowRecentEscalationEvents;

  /// No description provided for @workflowNoEscalationEvents.
  ///
  /// In en, this message translates to:
  /// **'No escalation events yet.'**
  String get workflowNoEscalationEvents;

  /// No description provided for @workflowEscalationEventTitle.
  ///
  /// In en, this message translates to:
  /// **'{fromStage} → {toRole}'**
  String workflowEscalationEventTitle(String fromStage, String toRole);

  /// No description provided for @workflowEscalationEventSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Request: {requestId} · {reason}\n{createdAt}'**
  String workflowEscalationEventSubtitle(
      String requestId, String reason, String createdAt);

  /// No description provided for @securityEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityEyebrow;

  /// No description provided for @secStatusUpdatedTo.
  ///
  /// In en, this message translates to:
  /// **'Status updated to {status}'**
  String secStatusUpdatedTo(String status);

  /// No description provided for @secInvestigationNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Investigation note'**
  String get secInvestigationNoteTitle;

  /// No description provided for @secNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get secNoteLabel;

  /// No description provided for @secAuthorLabel.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get secAuthorLabel;

  /// No description provided for @secHeadOfSecurity.
  ///
  /// In en, this message translates to:
  /// **'Head of Security'**
  String get secHeadOfSecurity;

  /// No description provided for @secInvestigationNoteAdded.
  ///
  /// In en, this message translates to:
  /// **'Investigation note added'**
  String get secInvestigationNoteAdded;

  /// No description provided for @secIncidentFallback.
  ///
  /// In en, this message translates to:
  /// **'Incident'**
  String get secIncidentFallback;

  /// No description provided for @secSetStatus.
  ///
  /// In en, this message translates to:
  /// **'Set status: {status}'**
  String secSetStatus(String status);

  /// No description provided for @secAddInvestigationNote.
  ///
  /// In en, this message translates to:
  /// **'Add investigation note'**
  String get secAddInvestigationNote;

  /// No description provided for @secSecurityPersonnelTitle.
  ///
  /// In en, this message translates to:
  /// **'Security personnel'**
  String get secSecurityPersonnelTitle;

  /// No description provided for @secSecurityPersonnelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guards, supervisors & duty assignments'**
  String get secSecurityPersonnelSubtitle;

  /// No description provided for @secAssignStaff.
  ///
  /// In en, this message translates to:
  /// **'Assign staff'**
  String get secAssignStaff;

  /// No description provided for @secAssignSecurityStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign security staff'**
  String get secAssignSecurityStaffTitle;

  /// No description provided for @secFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get secFullNameLabel;

  /// No description provided for @secEmployeeNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee number'**
  String get secEmployeeNumberLabel;

  /// No description provided for @secRankLabel.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get secRankLabel;

  /// No description provided for @secContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get secContactLabel;

  /// No description provided for @secDutyAssignmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Duty assignment'**
  String get secDutyAssignmentLabel;

  /// No description provided for @secShiftLabel.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get secShiftLabel;

  /// No description provided for @secStaffAssigned.
  ///
  /// In en, this message translates to:
  /// **'Staff assigned'**
  String get secStaffAssigned;

  /// No description provided for @secDutyRostersTitle.
  ///
  /// In en, this message translates to:
  /// **'Duty rosters'**
  String get secDutyRostersTitle;

  /// No description provided for @secDutyRostersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shift schedules & patrol assignments'**
  String get secDutyRostersSubtitle;

  /// No description provided for @secCreateRoster.
  ///
  /// In en, this message translates to:
  /// **'Create roster'**
  String get secCreateRoster;

  /// No description provided for @secDutyRosterTitle.
  ///
  /// In en, this message translates to:
  /// **'Duty roster'**
  String get secDutyRosterTitle;

  /// No description provided for @secPatrolAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Patrol area'**
  String get secPatrolAreaLabel;

  /// No description provided for @secGuardNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Guard name'**
  String get secGuardNameLabel;

  /// No description provided for @secRosterCreated.
  ///
  /// In en, this message translates to:
  /// **'Roster created'**
  String get secRosterCreated;

  /// No description provided for @secAccessControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Access control'**
  String get secAccessControlTitle;

  /// No description provided for @secAccessControlSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gate logs & unauthorized entry attempts'**
  String get secAccessControlSubtitle;

  /// No description provided for @secLogAccess.
  ///
  /// In en, this message translates to:
  /// **'Log access'**
  String get secLogAccess;

  /// No description provided for @secDenied.
  ///
  /// In en, this message translates to:
  /// **'DENIED'**
  String get secDenied;

  /// No description provided for @secOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get secOk;

  /// No description provided for @secAccessLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Access log'**
  String get secAccessLogTitle;

  /// No description provided for @secEntryPointLabel.
  ///
  /// In en, this message translates to:
  /// **'Entry point'**
  String get secEntryPointLabel;

  /// No description provided for @secPersonNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Person name'**
  String get secPersonNameLabel;

  /// No description provided for @secPersonTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Person type'**
  String get secPersonTypeLabel;

  /// No description provided for @secEntryExitLabel.
  ///
  /// In en, this message translates to:
  /// **'ENTRY / EXIT'**
  String get secEntryExitLabel;

  /// No description provided for @secNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get secNotesLabel;

  /// No description provided for @secAccessLogged.
  ///
  /// In en, this message translates to:
  /// **'Access logged'**
  String get secAccessLogged;

  /// No description provided for @secVisitorManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitor management'**
  String get secVisitorManagementTitle;

  /// No description provided for @secVisitorManagementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register, approve & track visitors'**
  String get secVisitorManagementSubtitle;

  /// No description provided for @secRegisterVisitor.
  ///
  /// In en, this message translates to:
  /// **'Register visitor'**
  String get secRegisterVisitor;

  /// No description provided for @secExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get secExit;

  /// No description provided for @secExited.
  ///
  /// In en, this message translates to:
  /// **'EXITED'**
  String get secExited;

  /// No description provided for @secRegisterVisitorTitle.
  ///
  /// In en, this message translates to:
  /// **'Register visitor'**
  String get secRegisterVisitorTitle;

  /// No description provided for @secVisitorNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Visitor name'**
  String get secVisitorNameLabel;

  /// No description provided for @secIdNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'ID number'**
  String get secIdNumberLabel;

  /// No description provided for @secPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get secPhoneLabel;

  /// No description provided for @secVisitingLabel.
  ///
  /// In en, this message translates to:
  /// **'Visiting'**
  String get secVisitingLabel;

  /// No description provided for @secPurposeLabel.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get secPurposeLabel;

  /// No description provided for @secVisitorRegistered.
  ///
  /// In en, this message translates to:
  /// **'Visitor registered'**
  String get secVisitorRegistered;

  /// No description provided for @secVisitorApproved.
  ///
  /// In en, this message translates to:
  /// **'Visitor approved'**
  String get secVisitorApproved;

  /// No description provided for @secVisitorExited.
  ///
  /// In en, this message translates to:
  /// **'Visitor exited'**
  String get secVisitorExited;

  /// No description provided for @secVehicleLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle logs'**
  String get secVehicleLogsTitle;

  /// No description provided for @secVehicleLogsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'School buses, staff & visitor vehicles'**
  String get secVehicleLogsSubtitle;

  /// No description provided for @secRecordVehicle.
  ///
  /// In en, this message translates to:
  /// **'Record vehicle'**
  String get secRecordVehicle;

  /// No description provided for @secVehicleEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle entry'**
  String get secVehicleEntryTitle;

  /// No description provided for @secPlateNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get secPlateNumberLabel;

  /// No description provided for @secDriverNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver name'**
  String get secDriverNameLabel;

  /// No description provided for @secVehicleTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get secVehicleTypeLabel;

  /// No description provided for @secVehicleRecorded.
  ///
  /// In en, this message translates to:
  /// **'Vehicle recorded'**
  String get secVehicleRecorded;

  /// No description provided for @secSecurityIncidentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Security incidents'**
  String get secSecurityIncidentsTitle;

  /// No description provided for @secSecurityIncidentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report & track campus incidents'**
  String get secSecurityIncidentsSubtitle;

  /// No description provided for @secReportIncident.
  ///
  /// In en, this message translates to:
  /// **'Report incident'**
  String get secReportIncident;

  /// No description provided for @secSecurityIncidentTitle.
  ///
  /// In en, this message translates to:
  /// **'Security incident'**
  String get secSecurityIncidentTitle;

  /// No description provided for @secCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get secCategoryLabel;

  /// No description provided for @secPersonsInvolvedLabel.
  ///
  /// In en, this message translates to:
  /// **'Persons involved'**
  String get secPersonsInvolvedLabel;

  /// No description provided for @secIncidentReported.
  ///
  /// In en, this message translates to:
  /// **'Incident reported'**
  String get secIncidentReported;

  /// No description provided for @secInvestigationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Investigations'**
  String get secInvestigationsTitle;

  /// No description provided for @secInvestigationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Case notes & investigation progress'**
  String get secInvestigationsSubtitle;

  /// No description provided for @secInvestigationFallback.
  ///
  /// In en, this message translates to:
  /// **'Investigation'**
  String get secInvestigationFallback;

  /// No description provided for @secStudentSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Student safety'**
  String get secStudentSafetyTitle;

  /// No description provided for @secStudentSafetySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Missing students & safety alerts'**
  String get secStudentSafetySubtitle;

  /// No description provided for @secReportAlert.
  ///
  /// In en, this message translates to:
  /// **'Report alert'**
  String get secReportAlert;

  /// No description provided for @secSafetyAlertFallback.
  ///
  /// In en, this message translates to:
  /// **'Safety alert'**
  String get secSafetyAlertFallback;

  /// No description provided for @secStudentSafetyAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Student safety alert'**
  String get secStudentSafetyAlertTitle;

  /// No description provided for @secStudentsInvolvedLabel.
  ///
  /// In en, this message translates to:
  /// **'Student(s) involved'**
  String get secStudentsInvolvedLabel;

  /// No description provided for @secSafetyAlertReported.
  ///
  /// In en, this message translates to:
  /// **'Safety alert reported'**
  String get secSafetyAlertReported;

  /// No description provided for @secEmergenciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergencies'**
  String get secEmergenciesTitle;

  /// No description provided for @secEmergenciesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Active emergency alerts and responses'**
  String get secEmergenciesSubtitle;

  /// No description provided for @secRecordEmergency.
  ///
  /// In en, this message translates to:
  /// **'Record emergency'**
  String get secRecordEmergency;

  /// No description provided for @secEmergencyRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency record'**
  String get secEmergencyRecordTitle;

  /// No description provided for @secEmergencyTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency type'**
  String get secEmergencyTypeLabel;

  /// No description provided for @secResponseTeamLabel.
  ///
  /// In en, this message translates to:
  /// **'Response team'**
  String get secResponseTeamLabel;

  /// No description provided for @secActionsTakenLabel.
  ///
  /// In en, this message translates to:
  /// **'Actions taken'**
  String get secActionsTakenLabel;

  /// No description provided for @secEmergencyRecorded.
  ///
  /// In en, this message translates to:
  /// **'Emergency recorded'**
  String get secEmergencyRecorded;

  /// No description provided for @secEmergencyDrillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency drills'**
  String get secEmergencyDrillsTitle;

  /// No description provided for @secEmergencyDrillsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fire, lockdown & evacuation drills'**
  String get secEmergencyDrillsSubtitle;

  /// No description provided for @secRecordDrill.
  ///
  /// In en, this message translates to:
  /// **'Record drill'**
  String get secRecordDrill;

  /// No description provided for @secEmergencyDrillTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency drill'**
  String get secEmergencyDrillTitle;

  /// No description provided for @secDrillTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Drill type'**
  String get secDrillTypeLabel;

  /// No description provided for @secParticipationRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Participation rate'**
  String get secParticipationRateLabel;

  /// No description provided for @secOutcomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get secOutcomeLabel;

  /// No description provided for @secDrillRecorded.
  ///
  /// In en, this message translates to:
  /// **'Drill recorded'**
  String get secDrillRecorded;

  /// No description provided for @secCctvMonitoringTitle.
  ///
  /// In en, this message translates to:
  /// **'CCTV monitoring'**
  String get secCctvMonitoringTitle;

  /// No description provided for @secCctvMonitoringSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Camera status & recording health (read-only)'**
  String get secCctvMonitoringSubtitle;

  /// No description provided for @secUnknown.
  ///
  /// In en, this message translates to:
  /// **'UNKNOWN'**
  String get secUnknown;

  /// No description provided for @secPatrolRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Patrol records'**
  String get secPatrolRecordsTitle;

  /// No description provided for @secPatrolRecordsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Perimeter & campus patrol logs'**
  String get secPatrolRecordsSubtitle;

  /// No description provided for @secRecordPatrol.
  ///
  /// In en, this message translates to:
  /// **'Record patrol'**
  String get secRecordPatrol;

  /// No description provided for @secPatrolRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Patrol record'**
  String get secPatrolRecordTitle;

  /// No description provided for @secPatrolOfficerLabel.
  ///
  /// In en, this message translates to:
  /// **'Patrol officer'**
  String get secPatrolOfficerLabel;

  /// No description provided for @secFindingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Findings'**
  String get secFindingsLabel;

  /// No description provided for @secPatrolRecorded.
  ///
  /// In en, this message translates to:
  /// **'Patrol recorded'**
  String get secPatrolRecorded;

  /// No description provided for @secLostFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Lost & found'**
  String get secLostFoundTitle;

  /// No description provided for @secLostFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Items reported lost or found on campus'**
  String get secLostFoundSubtitle;

  /// No description provided for @secRecordItem.
  ///
  /// In en, this message translates to:
  /// **'Record item'**
  String get secRecordItem;

  /// No description provided for @secLostFoundItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Lost & found item'**
  String get secLostFoundItemTitle;

  /// No description provided for @secLostFoundTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'LOST / FOUND'**
  String get secLostFoundTypeLabel;

  /// No description provided for @secItemRecorded.
  ///
  /// In en, this message translates to:
  /// **'Item recorded'**
  String get secItemRecorded;

  /// No description provided for @secSecurityEquipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Security equipment'**
  String get secSecurityEquipmentTitle;

  /// No description provided for @secSecurityEquipmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Radios, detectors & access systems (read-only)'**
  String get secSecurityEquipmentSubtitle;

  /// No description provided for @secCommunicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Communications'**
  String get secCommunicationsTitle;

  /// No description provided for @secCommunicationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Security alerts and radio log'**
  String get secCommunicationsSubtitle;

  /// No description provided for @secSendAlert.
  ///
  /// In en, this message translates to:
  /// **'Send alert'**
  String get secSendAlert;

  /// No description provided for @secSecurityCommunicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Security communication'**
  String get secSecurityCommunicationTitle;

  /// No description provided for @secRecipientLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get secRecipientLabel;

  /// No description provided for @secCommunicationTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type (ALERT / INSTRUCTION)'**
  String get secCommunicationTypeLabel;

  /// No description provided for @secCommunicationSent.
  ///
  /// In en, this message translates to:
  /// **'Communication sent'**
  String get secCommunicationSent;

  /// No description provided for @secDailySecuritySnapshotSummary.
  ///
  /// In en, this message translates to:
  /// **'Daily security snapshot with incident, visitor, and patrol counts.'**
  String get secDailySecuritySnapshotSummary;

  /// No description provided for @secSecurityReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Security reports'**
  String get secSecurityReportsTitle;

  /// No description provided for @secSecurityReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily, incident & patrol analytics'**
  String get secSecurityReportsSubtitle;

  /// No description provided for @secIncidentsKpi.
  ///
  /// In en, this message translates to:
  /// **'Incidents'**
  String get secIncidentsKpi;

  /// No description provided for @secVisitorsKpi.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get secVisitorsKpi;

  /// No description provided for @secPatrolsKpi.
  ///
  /// In en, this message translates to:
  /// **'Patrols'**
  String get secPatrolsKpi;

  /// No description provided for @auditLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get auditLogTitle;

  /// No description provided for @auditLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Authentication, data changes, and workflow actions'**
  String get auditLogSubtitle;

  /// No description provided for @auditCouldNotLoadEvents.
  ///
  /// In en, this message translates to:
  /// **'Could not load audit events'**
  String get auditCouldNotLoadEvents;

  /// No description provided for @auditNoEventsYet.
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get auditNoEventsYet;

  /// No description provided for @auditNoEventsMessage.
  ///
  /// In en, this message translates to:
  /// **'Activity will appear here as users sign in and change records.'**
  String get auditNoEventsMessage;

  /// No description provided for @auditRecentEvents.
  ///
  /// In en, this message translates to:
  /// **'{count} recent events'**
  String auditRecentEvents(int count);

  /// No description provided for @auditActorLine.
  ///
  /// In en, this message translates to:
  /// **'Actor: {actor}{roleSuffix}'**
  String auditActorLine(String actor, String roleSuffix);

  /// No description provided for @complianceEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Compliance'**
  String get complianceEyebrow;

  /// No description provided for @complianceTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit & compliance center'**
  String get complianceTitle;

  /// No description provided for @complianceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Login, workflow, finance, and student record activity'**
  String get complianceSubtitle;

  /// No description provided for @exportCsvLabel.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsvLabel;

  /// No description provided for @filtersLabel.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersLabel;

  /// No description provided for @complianceActorUserId.
  ///
  /// In en, this message translates to:
  /// **'Actor user ID'**
  String get complianceActorUserId;

  /// No description provided for @complianceActionContains.
  ///
  /// In en, this message translates to:
  /// **'Action contains'**
  String get complianceActionContains;

  /// No description provided for @dateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRangeLabel;

  /// No description provided for @applyLabel.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyLabel;

  /// No description provided for @complianceModuleAuditTrails.
  ///
  /// In en, this message translates to:
  /// **'Module audit trails'**
  String get complianceModuleAuditTrails;

  /// No description provided for @communicationLabel.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get communicationLabel;

  /// No description provided for @directorLabel.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get directorLabel;

  /// No description provided for @complianceEventsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} events'**
  String complianceEventsCount(int count);

  /// No description provided for @complianceNoMatchingEvents.
  ///
  /// In en, this message translates to:
  /// **'No matching events'**
  String get complianceNoMatchingEvents;

  /// No description provided for @complianceAdjustFilters.
  ///
  /// In en, this message translates to:
  /// **'Adjust filters or check back later.'**
  String get complianceAdjustFilters;

  /// No description provided for @complianceAuditExportCopied.
  ///
  /// In en, this message translates to:
  /// **'Audit export copied to clipboard (CSV)'**
  String get complianceAuditExportCopied;

  /// No description provided for @complianceLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get complianceLogin;

  /// No description provided for @complianceRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get complianceRoles;

  /// No description provided for @csvTimestamp.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get csvTimestamp;

  /// No description provided for @csvAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get csvAction;

  /// No description provided for @csvActor.
  ///
  /// In en, this message translates to:
  /// **'Actor'**
  String get csvActor;

  /// No description provided for @csvRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get csvRole;

  /// No description provided for @csvResource.
  ///
  /// In en, this message translates to:
  /// **'Resource'**
  String get csvResource;

  /// No description provided for @csvResourceId.
  ///
  /// In en, this message translates to:
  /// **'Resource ID'**
  String get csvResourceId;

  /// No description provided for @eventLabel.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get eventLabel;

  /// No description provided for @complianceTimelineActor.
  ///
  /// In en, this message translates to:
  /// **'Actor {actor} · {resourceType} {resourceId}'**
  String complianceTimelineActor(
      String actor, String resourceType, String resourceId);

  /// No description provided for @errorLabel.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorLabel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reasonLabel;

  /// No description provided for @runLabel.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get runLabel;

  /// No description provided for @entryLabel.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entryLabel;

  /// No description provided for @otherLabel.
  ///
  /// In en, this message translates to:
  /// **'OTHER'**
  String get otherLabel;

  /// No description provided for @financeAccountsDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get financeAccountsDefaultName;

  /// No description provided for @financeAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts & Finance'**
  String get financeAccountsTitle;

  /// No description provided for @financeLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading finance overview…'**
  String get financeLoadingOverview;

  /// No description provided for @financeCouldNotLoadDashboard.
  ///
  /// In en, this message translates to:
  /// **'Could not load dashboard'**
  String get financeCouldNotLoadDashboard;

  /// No description provided for @financeAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fee assignment, collections & receipts'**
  String get financeAccountsSubtitle;

  /// No description provided for @financeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String financeWelcome(String name);

  /// No description provided for @financeWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Review new students, assign tuition installments and term charges, then track collections.'**
  String get financeWelcomeMessage;

  /// No description provided for @financeSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance summary'**
  String get financeSummaryTitle;

  /// No description provided for @financeOutstandingFees.
  ///
  /// In en, this message translates to:
  /// **'Outstanding fees'**
  String get financeOutstandingFees;

  /// No description provided for @financeDefaulters.
  ///
  /// In en, this message translates to:
  /// **'Defaulters'**
  String get financeDefaulters;

  /// No description provided for @financeTotalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total students'**
  String get financeTotalStudents;

  /// No description provided for @financePendingApprovals.
  ///
  /// In en, this message translates to:
  /// **'Pending approvals'**
  String get financePendingApprovals;

  /// No description provided for @financePendingApprovalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New students awaiting fee assignment'**
  String get financePendingApprovalsSubtitle;

  /// No description provided for @financePendingFeeAssignment.
  ///
  /// In en, this message translates to:
  /// **'Pending fee assignment'**
  String get financePendingFeeAssignment;

  /// No description provided for @financeDailyWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Daily workflow'**
  String get financeDailyWorkflow;

  /// No description provided for @financeAssignFeesToNewStudents.
  ///
  /// In en, this message translates to:
  /// **'Assign fees to new students'**
  String get financeAssignFeesToNewStudents;

  /// No description provided for @financeCollectionAndInvoices.
  ///
  /// In en, this message translates to:
  /// **'Fee collection & invoices'**
  String get financeCollectionAndInvoices;

  /// No description provided for @financeScholarshipsWaiversTitle.
  ///
  /// In en, this message translates to:
  /// **'Scholarships & waivers'**
  String get financeScholarshipsWaiversTitle;

  /// No description provided for @financeScholarshipsWaiversSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fee discounts applied during billing runs'**
  String get financeScholarshipsWaiversSubtitle;

  /// No description provided for @financeAddAward.
  ///
  /// In en, this message translates to:
  /// **'Add award'**
  String get financeAddAward;

  /// No description provided for @financeNoScholarshipsYet.
  ///
  /// In en, this message translates to:
  /// **'No scholarships yet'**
  String get financeNoScholarshipsYet;

  /// No description provided for @financeNoScholarshipsMessage.
  ///
  /// In en, this message translates to:
  /// **'Award scholarships or fee waivers to reduce billed amounts.'**
  String get financeNoScholarshipsMessage;

  /// No description provided for @financeStudentWithReason.
  ///
  /// In en, this message translates to:
  /// **'Student {studentId}\n{reason}'**
  String financeStudentWithReason(String studentId, String reason);

  /// No description provided for @financeFeeAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Fee adjustment'**
  String get financeFeeAdjustment;

  /// No description provided for @financeStudentId.
  ///
  /// In en, this message translates to:
  /// **'Student ID'**
  String get financeStudentId;

  /// No description provided for @financeGeneralLedgerTitle.
  ///
  /// In en, this message translates to:
  /// **'General ledger'**
  String get financeGeneralLedgerTitle;

  /// No description provided for @financeGeneralLedgerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Posted journal entries (fee payments and payroll)'**
  String get financeGeneralLedgerSubtitle;

  /// No description provided for @financeNoJournalEntries.
  ///
  /// In en, this message translates to:
  /// **'No journal entries'**
  String get financeNoJournalEntries;

  /// No description provided for @financeNoJournalEntriesMessage.
  ///
  /// In en, this message translates to:
  /// **'Fee payments and payroll runs post entries here automatically.'**
  String get financeNoJournalEntriesMessage;

  /// No description provided for @financeBillingRunsTitle.
  ///
  /// In en, this message translates to:
  /// **'Billing runs'**
  String get financeBillingRunsTitle;

  /// No description provided for @financeBillingRunsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate invoices from fee structures'**
  String get financeBillingRunsSubtitle;

  /// No description provided for @financeRunBilling.
  ///
  /// In en, this message translates to:
  /// **'Run billing'**
  String get financeRunBilling;

  /// No description provided for @financeNoBillingRuns.
  ///
  /// In en, this message translates to:
  /// **'No billing runs'**
  String get financeNoBillingRuns;

  /// No description provided for @financeNoBillingRunsMessage.
  ///
  /// In en, this message translates to:
  /// **'Run billing against an active fee structure to create invoices.'**
  String get financeNoBillingRunsMessage;

  /// No description provided for @financeBillingRunFallback.
  ///
  /// In en, this message translates to:
  /// **'Billing run'**
  String get financeBillingRunFallback;

  /// No description provided for @financeInvoicesCountWithStatus.
  ///
  /// In en, this message translates to:
  /// **'Invoices: {count} · {status}'**
  String financeInvoicesCountWithStatus(String count, String status);

  /// No description provided for @financeCreateFeeStructureFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a fee structure first'**
  String get financeCreateFeeStructureFirst;

  /// No description provided for @financeTermBilling.
  ///
  /// In en, this message translates to:
  /// **'Term billing {year}'**
  String financeTermBilling(int year);

  /// No description provided for @financeRunLabel.
  ///
  /// In en, this message translates to:
  /// **'Run label'**
  String get financeRunLabel;

  /// No description provided for @financeBillingRunCompleted.
  ///
  /// In en, this message translates to:
  /// **'Billing run completed'**
  String get financeBillingRunCompleted;

  /// No description provided for @financeChartOfAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chart of accounts'**
  String get financeChartOfAccountsTitle;

  /// No description provided for @financeChartOfAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'School ledger account codes used for GL posting'**
  String get financeChartOfAccountsSubtitle;

  /// No description provided for @financeNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts'**
  String get financeNoAccounts;

  /// No description provided for @financeNoAccountsMessage.
  ///
  /// In en, this message translates to:
  /// **'Accounts are seeded automatically when finance is first accessed.'**
  String get financeNoAccountsMessage;

  /// No description provided for @financeNormalBalance.
  ///
  /// In en, this message translates to:
  /// **'{code} · Normal {balance}'**
  String financeNormalBalance(String code, String balance);

  /// No description provided for @financeFeeReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Fee receipt'**
  String get financeFeeReceiptTitle;

  /// No description provided for @financeFeeReceiptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Official payment acknowledgement'**
  String get financeFeeReceiptSubtitle;

  /// No description provided for @financePrintInstruction.
  ///
  /// In en, this message translates to:
  /// **'Use your browser Print (Ctrl+P) to print this receipt'**
  String get financePrintInstruction;

  /// No description provided for @financePrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get financePrint;

  /// No description provided for @financeInvoiceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Invoice not found'**
  String get financeInvoiceNotFound;

  /// No description provided for @financeReceiptNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This receipt may no longer be available.'**
  String get financeReceiptNotAvailable;

  /// No description provided for @financeAcademicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year {year}'**
  String financeAcademicYear(String year);

  /// No description provided for @financeReceiptHeader.
  ///
  /// In en, this message translates to:
  /// **'FEE RECEIPT'**
  String get financeReceiptHeader;

  /// No description provided for @financeReceiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt no.'**
  String get financeReceiptNumber;

  /// No description provided for @financeInvoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice no.'**
  String get financeInvoiceNumber;

  /// No description provided for @financeAmountBilled.
  ///
  /// In en, this message translates to:
  /// **'Amount billed'**
  String get financeAmountBilled;

  /// No description provided for @financeAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get financeAmountPaid;

  /// No description provided for @financeBalanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get financeBalanceDue;

  /// No description provided for @financeReceiptAutoGenerated.
  ///
  /// In en, this message translates to:
  /// **'This is a computer-generated receipt. Thank you for your payment.'**
  String get financeReceiptAutoGenerated;

  /// No description provided for @financeReceivedByAccountsOffice.
  ///
  /// In en, this message translates to:
  /// **'Received by: Accounts office'**
  String get financeReceivedByAccountsOffice;

  /// No description provided for @hmSchoolStatisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'School statistics'**
  String get hmSchoolStatisticsTitle;

  /// No description provided for @hmSchoolStatisticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enrollment, academics, finance, staff & operations'**
  String get hmSchoolStatisticsSubtitle;

  /// No description provided for @hmExecutiveView.
  ///
  /// In en, this message translates to:
  /// **'Executive view'**
  String get hmExecutiveView;

  /// No description provided for @hmCouldNotLoadStatistics.
  ///
  /// In en, this message translates to:
  /// **'Could not load statistics'**
  String get hmCouldNotLoadStatistics;

  /// No description provided for @hmAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get hmAttendance;

  /// No description provided for @hmKeyRatios.
  ///
  /// In en, this message translates to:
  /// **'Key ratios'**
  String get hmKeyRatios;

  /// No description provided for @hmEnrollmentBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Enrollment breakdown'**
  String get hmEnrollmentBreakdown;

  /// No description provided for @hmNewAdmissions.
  ///
  /// In en, this message translates to:
  /// **'New admissions ({year})'**
  String hmNewAdmissions(int year);

  /// No description provided for @hmTransfersIn.
  ///
  /// In en, this message translates to:
  /// **'Transfers in'**
  String get hmTransfersIn;

  /// No description provided for @hmTransfersWithdrawals.
  ///
  /// In en, this message translates to:
  /// **'Transfers / withdrawals'**
  String get hmTransfersWithdrawals;

  /// No description provided for @hmActiveStudents.
  ///
  /// In en, this message translates to:
  /// **'Active students'**
  String get hmActiveStudents;

  /// No description provided for @hmAdmissionsTrend6Months.
  ///
  /// In en, this message translates to:
  /// **'Admissions trend (6 months)'**
  String get hmAdmissionsTrend6Months;

  /// No description provided for @hmNewAdmissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'New admissions'**
  String get hmNewAdmissionsTitle;

  /// No description provided for @hmFailureRate.
  ///
  /// In en, this message translates to:
  /// **'Failure rate'**
  String get hmFailureRate;

  /// No description provided for @hmSchoolAverage.
  ///
  /// In en, this message translates to:
  /// **'School average'**
  String get hmSchoolAverage;

  /// No description provided for @hmUpcomingExams.
  ///
  /// In en, this message translates to:
  /// **'Upcoming exams'**
  String get hmUpcomingExams;

  /// No description provided for @hmStaffAndFinance.
  ///
  /// In en, this message translates to:
  /// **'Staff & finance'**
  String get hmStaffAndFinance;

  /// No description provided for @hmTotalStaff.
  ///
  /// In en, this message translates to:
  /// **'Total staff'**
  String get hmTotalStaff;

  /// No description provided for @hmTeachersPresentToday.
  ///
  /// In en, this message translates to:
  /// **'Teachers present today'**
  String get hmTeachersPresentToday;

  /// No description provided for @hmTeachersAbsentToday.
  ///
  /// In en, this message translates to:
  /// **'Teachers absent today'**
  String get hmTeachersAbsentToday;

  /// No description provided for @hmPendingLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending leave requests'**
  String get hmPendingLeaveRequests;

  /// No description provided for @hmDisciplineAndOperations.
  ///
  /// In en, this message translates to:
  /// **'Discipline & operations'**
  String get hmDisciplineAndOperations;

  /// No description provided for @hmActiveDisciplineCases.
  ///
  /// In en, this message translates to:
  /// **'Active discipline cases'**
  String get hmActiveDisciplineCases;

  /// No description provided for @hmSuspensions.
  ///
  /// In en, this message translates to:
  /// **'Suspensions'**
  String get hmSuspensions;

  /// No description provided for @hmExpulsionsPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Expulsions pending approval'**
  String get hmExpulsionsPendingApproval;

  /// No description provided for @hmHostelOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Hostel occupancy'**
  String get hmHostelOccupancy;

  /// No description provided for @hmVehiclesOnRoute.
  ///
  /// In en, this message translates to:
  /// **'Vehicles on route'**
  String get hmVehiclesOnRoute;

  /// No description provided for @hmMedicalAlerts.
  ///
  /// In en, this message translates to:
  /// **'Medical alerts'**
  String get hmMedicalAlerts;

  /// No description provided for @hmGateClearancePending.
  ///
  /// In en, this message translates to:
  /// **'Gate clearance pending'**
  String get hmGateClearancePending;

  /// No description provided for @hmPendingWorkflows.
  ///
  /// In en, this message translates to:
  /// **'Pending workflows'**
  String get hmPendingWorkflows;

  /// No description provided for @hmLeadershipSupportCounts.
  ///
  /// In en, this message translates to:
  /// **'{leadership} leadership modules · {support} support workspaces'**
  String hmLeadershipSupportCounts(int leadership, int support);

  /// No description provided for @hmHeadmasterDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Headmaster'**
  String get hmHeadmasterDefaultName;

  /// No description provided for @hmRanking.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get hmRanking;

  /// No description provided for @hmPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get hmPresent;

  /// No description provided for @hmAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get hmAbsent;

  /// No description provided for @hmOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get hmOnLeave;

  /// No description provided for @hmSmsLabel.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get hmSmsLabel;

  /// No description provided for @hmApplicationMeta.
  ///
  /// In en, this message translates to:
  /// **'{date} · Docs: {docs} · {status}'**
  String hmApplicationMeta(String date, String docs, String status);

  /// No description provided for @hmStudentDirectoryEntry.
  ///
  /// In en, this message translates to:
  /// **'{admissionNo} · {status} · {boarding}'**
  String hmStudentDirectoryEntry(
      String admissionNo, String status, String boarding);

  /// No description provided for @hmReportCardSummary.
  ///
  /// In en, this message translates to:
  /// **'{className} · {term} · Avg {average}% · Grade {grade}'**
  String hmReportCardSummary(
      String className, String term, String average, String grade);

  /// No description provided for @hmApprovalRequestMeta.
  ///
  /// In en, this message translates to:
  /// **'{category} · {requestedBy} · {date} · {priority} · {status}'**
  String hmApprovalRequestMeta(String category, String requestedBy, String date,
      String priority, String status);

  /// No description provided for @hmAuditEntryMeta.
  ///
  /// In en, this message translates to:
  /// **'{userName} · {module} · {timestamp} · {previous} → {newValue}'**
  String hmAuditEntryMeta(String userName, String module, String timestamp,
      String previous, String newValue);

  /// No description provided for @hmCountWithLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} {label}'**
  String hmCountWithLabel(int count, String label);

  /// No description provided for @hmPendingAdmissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'pending admission(s)'**
  String get hmPendingAdmissionsLabel;

  /// No description provided for @hmPendingTimetableApprovalsLabel.
  ///
  /// In en, this message translates to:
  /// **'timetable approval(s)'**
  String get hmPendingTimetableApprovalsLabel;

  /// No description provided for @hmPendingMarksApprovalsLabel.
  ///
  /// In en, this message translates to:
  /// **'marks approval(s)'**
  String get hmPendingMarksApprovalsLabel;

  /// No description provided for @hmPendingPromotionApprovalsLabel.
  ///
  /// In en, this message translates to:
  /// **'promotion approval(s)'**
  String get hmPendingPromotionApprovalsLabel;

  /// No description provided for @hmPendingReportCardReleasesLabel.
  ///
  /// In en, this message translates to:
  /// **'report card release(s)'**
  String get hmPendingReportCardReleasesLabel;

  /// No description provided for @hmReportExportButton.
  ///
  /// In en, this message translates to:
  /// **'{report} · {format}'**
  String hmReportExportButton(String report, String format);

  /// No description provided for @hmModTimetableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Published schedules & utilization'**
  String get hmModTimetableSubtitle;

  /// No description provided for @hmModHrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Employees, payroll & leave'**
  String get hmModHrSubtitle;

  /// No description provided for @hmModAutomationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No-code rules & scheduled jobs'**
  String get hmModAutomationSubtitle;

  /// No description provided for @hmModCommunicationCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approvals, alerts, announcements & emergencies'**
  String get hmModCommunicationCenterSubtitle;

  /// No description provided for @hmModStudentLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Student leave'**
  String get hmModStudentLeaveTitle;

  /// No description provided for @hmModStudentLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Final approval for leave requests'**
  String get hmModStudentLeaveSubtitle;

  /// No description provided for @hmModReportCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Report cards'**
  String get hmModReportCardsTitle;

  /// No description provided for @hmModReportCardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approve release to parents'**
  String get hmModReportCardsSubtitle;

  /// No description provided for @hmModAuditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Audit logs'**
  String get hmModAuditSubtitle;

  /// No description provided for @hmSupGroupAcademicTeaching.
  ///
  /// In en, this message translates to:
  /// **'Academic & teaching'**
  String get hmSupGroupAcademicTeaching;

  /// No description provided for @hmSupGroupFinanceHr.
  ///
  /// In en, this message translates to:
  /// **'Finance & human resources'**
  String get hmSupGroupFinanceHr;

  /// No description provided for @hmSupGroupTransportBoarding.
  ///
  /// In en, this message translates to:
  /// **'Transport & boarding'**
  String get hmSupGroupTransportBoarding;

  /// No description provided for @hmSupGroupHealthSecurity.
  ///
  /// In en, this message translates to:
  /// **'Health & security'**
  String get hmSupGroupHealthSecurity;

  /// No description provided for @hmSupGroupOperationsSupport.
  ///
  /// In en, this message translates to:
  /// **'Operations & support'**
  String get hmSupGroupOperationsSupport;

  /// No description provided for @hmSupGroupSchoolWide.
  ///
  /// In en, this message translates to:
  /// **'School-wide systems'**
  String get hmSupGroupSchoolWide;

  /// No description provided for @hmSupportRoleLine.
  ///
  /// In en, this message translates to:
  /// **'{role} · {subtitle}'**
  String hmSupportRoleLine(String role, String subtitle);

  /// No description provided for @hmSupAcademicMasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic master'**
  String get hmSupAcademicMasterTitle;

  /// No description provided for @hmSupAcademicMasterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Curriculum, exams, marks, promotions, pending admissions'**
  String get hmSupAcademicMasterSubtitle;

  /// No description provided for @hmSupAcademicMasterRole.
  ///
  /// In en, this message translates to:
  /// **'Academic master'**
  String get hmSupAcademicMasterRole;

  /// No description provided for @hmSupAcademicsHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Academics hub'**
  String get hmSupAcademicsHubTitle;

  /// No description provided for @hmSupAcademicsHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Classes, timetable, attendance, exams, report cards'**
  String get hmSupAcademicsHubSubtitle;

  /// No description provided for @hmSupAcademicsHubRole.
  ///
  /// In en, this message translates to:
  /// **'Academic office'**
  String get hmSupAcademicsHubRole;

  /// No description provided for @hmSupClassTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Class teacher workspace'**
  String get hmSupClassTeacherTitle;

  /// No description provided for @hmSupClassTeacherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Class attendance, welfare, discipline, parent contact'**
  String get hmSupClassTeacherSubtitle;

  /// No description provided for @hmSupClassTeacherRole.
  ///
  /// In en, this message translates to:
  /// **'Class teacher'**
  String get hmSupClassTeacherRole;

  /// No description provided for @hmSupSubjectTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject teacher workspace'**
  String get hmSupSubjectTeacherTitle;

  /// No description provided for @hmSupSubjectTeacherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Marks entry, lesson planning, subject attendance'**
  String get hmSupSubjectTeacherSubtitle;

  /// No description provided for @hmSupSubjectTeacherRole.
  ///
  /// In en, this message translates to:
  /// **'Subject teacher'**
  String get hmSupSubjectTeacherRole;

  /// No description provided for @hmSupStudentsHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Students hub'**
  String get hmSupStudentsHubTitle;

  /// No description provided for @hmSupStudentsHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Directory, admission, batch registration, student 360°'**
  String get hmSupStudentsHubSubtitle;

  /// No description provided for @hmSupStudentsHubRole.
  ///
  /// In en, this message translates to:
  /// **'Registry'**
  String get hmSupStudentsHubRole;

  /// No description provided for @hmSupFinanceHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance hub'**
  String get hmSupFinanceHubTitle;

  /// No description provided for @hmSupFinanceHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fee assignment, invoices, payments, categories'**
  String get hmSupFinanceHubSubtitle;

  /// No description provided for @hmSupFinanceHubRole.
  ///
  /// In en, this message translates to:
  /// **'Accounts staff'**
  String get hmSupFinanceHubRole;

  /// No description provided for @hmSupHrStaffRole.
  ///
  /// In en, this message translates to:
  /// **'HR staff'**
  String get hmSupHrStaffRole;

  /// No description provided for @hmSupHeadDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Head driver / transport'**
  String get hmSupHeadDriverTitle;

  /// No description provided for @hmSupHeadDriverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet, routes, drivers, transport admissions'**
  String get hmSupHeadDriverSubtitle;

  /// No description provided for @hmSupHeadDriverRole.
  ///
  /// In en, this message translates to:
  /// **'Head driver'**
  String get hmSupHeadDriverRole;

  /// No description provided for @hmSupDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver workspace'**
  String get hmSupDriverTitle;

  /// No description provided for @hmSupDriverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily trips, inspections, passenger lists'**
  String get hmSupDriverSubtitle;

  /// No description provided for @hmSupDriverRole.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get hmSupDriverRole;

  /// No description provided for @hmSupTransportHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Transport hub'**
  String get hmSupTransportHubTitle;

  /// No description provided for @hmSupTransportHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles, routes, operations overview'**
  String get hmSupTransportHubSubtitle;

  /// No description provided for @hmSupTransportHubRole.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get hmSupTransportHubRole;

  /// No description provided for @hmSupHeadBoardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Head matron / boarding'**
  String get hmSupHeadBoardingTitle;

  /// No description provided for @hmSupHeadBoardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding admissions, dormitories, hostel operations'**
  String get hmSupHeadBoardingSubtitle;

  /// No description provided for @hmSupHeadBoardingRole.
  ///
  /// In en, this message translates to:
  /// **'Head matron'**
  String get hmSupHeadBoardingRole;

  /// No description provided for @hmSupBoardingGuardianTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding guardian'**
  String get hmSupBoardingGuardianTitle;

  /// No description provided for @hmSupBoardingGuardianSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bed assignments, roll call, welfare'**
  String get hmSupBoardingGuardianSubtitle;

  /// No description provided for @hmSupBoardingGuardianRole.
  ///
  /// In en, this message translates to:
  /// **'Matron / patron'**
  String get hmSupBoardingGuardianRole;

  /// No description provided for @hmSupBoardingHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding hub'**
  String get hmSupBoardingHubTitle;

  /// No description provided for @hmSupBoardingHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dormitories, room allocation'**
  String get hmSupBoardingHubSubtitle;

  /// No description provided for @hmSupSchoolDoctorTitle.
  ///
  /// In en, this message translates to:
  /// **'School doctor'**
  String get hmSupSchoolDoctorTitle;

  /// No description provided for @hmSupSchoolDoctorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic, medical leave, referrals, screenings'**
  String get hmSupSchoolDoctorSubtitle;

  /// No description provided for @hmSupSchoolDoctorRole.
  ///
  /// In en, this message translates to:
  /// **'School doctor'**
  String get hmSupSchoolDoctorRole;

  /// No description provided for @hmSupSchoolNurseTitle.
  ///
  /// In en, this message translates to:
  /// **'School nurse'**
  String get hmSupSchoolNurseTitle;

  /// No description provided for @hmSupSchoolNurseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits, sick bay, first aid'**
  String get hmSupSchoolNurseSubtitle;

  /// No description provided for @hmSupSchoolNurseRole.
  ///
  /// In en, this message translates to:
  /// **'School nurse'**
  String get hmSupSchoolNurseRole;

  /// No description provided for @hmSupHealthHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Health hub'**
  String get hmSupHealthHubTitle;

  /// No description provided for @hmSupHealthHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Medical records and clinic overview'**
  String get hmSupHealthHubSubtitle;

  /// No description provided for @hmSupHeadSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Head of security'**
  String get hmSupHeadSecurityTitle;

  /// No description provided for @hmSupHeadSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gate passes, incidents, rosters, emergencies'**
  String get hmSupHeadSecuritySubtitle;

  /// No description provided for @hmSupHeadSecurityRole.
  ///
  /// In en, this message translates to:
  /// **'Head of security'**
  String get hmSupHeadSecurityRole;

  /// No description provided for @hmSupSecurityGuardTitle.
  ///
  /// In en, this message translates to:
  /// **'Security guard'**
  String get hmSupSecurityGuardTitle;

  /// No description provided for @hmSupSecurityGuardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visitors, student exits, patrols'**
  String get hmSupSecurityGuardSubtitle;

  /// No description provided for @hmSupSecurityGuardRole.
  ///
  /// In en, this message translates to:
  /// **'Security guard'**
  String get hmSupSecurityGuardRole;

  /// No description provided for @hmSupSecurityHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Security hub'**
  String get hmSupSecurityHubTitle;

  /// No description provided for @hmSupSecurityHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gate passes and visitor management'**
  String get hmSupSecurityHubSubtitle;

  /// No description provided for @hmSupDisciplineOfficerTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline officer'**
  String get hmSupDisciplineOfficerTitle;

  /// No description provided for @hmSupDisciplineOfficerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cases, investigations, warnings, suspensions'**
  String get hmSupDisciplineOfficerSubtitle;

  /// No description provided for @hmSupDisciplineOfficerRole.
  ///
  /// In en, this message translates to:
  /// **'Discipline officer'**
  String get hmSupDisciplineOfficerRole;

  /// No description provided for @hmSupDisciplineHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline hub'**
  String get hmSupDisciplineHubTitle;

  /// No description provided for @hmSupDisciplineHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Conduct cases overview'**
  String get hmSupDisciplineHubSubtitle;

  /// No description provided for @hmSupHeadChefTitle.
  ///
  /// In en, this message translates to:
  /// **'Head chef / kitchen'**
  String get hmSupHeadChefTitle;

  /// No description provided for @hmSupHeadChefSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meals, inventory, hygiene, kitchen staff'**
  String get hmSupHeadChefSubtitle;

  /// No description provided for @hmSupHeadChefRole.
  ///
  /// In en, this message translates to:
  /// **'Head chef'**
  String get hmSupHeadChefRole;

  /// No description provided for @hmSupKitchenHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen hub'**
  String get hmSupKitchenHubTitle;

  /// No description provided for @hmSupKitchenHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meal schedule and inventory'**
  String get hmSupKitchenHubSubtitle;

  /// No description provided for @hmSupSchoolSecretaryTitle.
  ///
  /// In en, this message translates to:
  /// **'School secretary'**
  String get hmSupSchoolSecretaryTitle;

  /// No description provided for @hmSupSchoolSecretarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Records, correspondence, admissions paperwork'**
  String get hmSupSchoolSecretarySubtitle;

  /// No description provided for @hmSupSchoolSecretaryRole.
  ///
  /// In en, this message translates to:
  /// **'School secretary'**
  String get hmSupSchoolSecretaryRole;

  /// No description provided for @hmSupPrintingOfficerTitle.
  ///
  /// In en, this message translates to:
  /// **'Printing officer'**
  String get hmSupPrintingOfficerTitle;

  /// No description provided for @hmSupPrintingOfficerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Print queue, printers, scanning'**
  String get hmSupPrintingOfficerSubtitle;

  /// No description provided for @hmSupPrintingOfficerRole.
  ///
  /// In en, this message translates to:
  /// **'Printing officer'**
  String get hmSupPrintingOfficerRole;

  /// No description provided for @hmSupSchoolStatisticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enrollment, academics, finance, staff & operations KPIs'**
  String get hmSupSchoolStatisticsSubtitle;

  /// No description provided for @hmSupParentsHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Parents hub'**
  String get hmSupParentsHubTitle;

  /// No description provided for @hmSupParentsHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guardian directory and family links'**
  String get hmSupParentsHubSubtitle;

  /// No description provided for @hmSupWorkflowTitle.
  ///
  /// In en, this message translates to:
  /// **'Workflow & approvals'**
  String get hmSupWorkflowTitle;

  /// No description provided for @hmSupWorkflowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pending requests and approval chains'**
  String get hmSupWorkflowSubtitle;

  /// No description provided for @hmSupSystemsGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Systems & workflows guide'**
  String get hmSupSystemsGuideTitle;

  /// No description provided for @hmSupSystemsGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Module map, pipelines, and role responsibilities'**
  String get hmSupSystemsGuideSubtitle;

  /// No description provided for @hmSupReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'School-wide reporting and exports'**
  String get hmSupReportsSubtitle;

  /// No description provided for @hmSupStaffAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts'**
  String get hmSupStaffAccountsTitle;

  /// No description provided for @hmSupStaffAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'System logins, roles, and profile assignment'**
  String get hmSupStaffAccountsSubtitle;

  /// No description provided for @hmSupSchoolSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'School settings'**
  String get hmSupSchoolSettingsTitle;

  /// No description provided for @hmSupSchoolSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Branding, modules, and configuration'**
  String get hmSupSchoolSettingsSubtitle;

  /// No description provided for @hmSupReferenceRole.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get hmSupReferenceRole;

  /// No description provided for @hmSupAdministrationRole.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get hmSupAdministrationRole;

  /// No description provided for @parentPortalTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent portal'**
  String get parentPortalTitle;

  /// No description provided for @parentPortalLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get parentPortalLoading;

  /// No description provided for @parentCouldNotLoadPortal.
  ///
  /// In en, this message translates to:
  /// **'Could not load portal'**
  String get parentCouldNotLoadPortal;

  /// No description provided for @parentNoLinkedStudents.
  ///
  /// In en, this message translates to:
  /// **'No linked students'**
  String get parentNoLinkedStudents;

  /// No description provided for @parentDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get parentDefaultName;

  /// No description provided for @parentAverageKpi.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get parentAverageKpi;

  /// No description provided for @parentFeesDue.
  ///
  /// In en, this message translates to:
  /// **'Fees due'**
  String get parentFeesDue;

  /// No description provided for @parentRecentResults.
  ///
  /// In en, this message translates to:
  /// **'Recent results'**
  String get parentRecentResults;

  /// No description provided for @parentViewReportCard.
  ///
  /// In en, this message translates to:
  /// **'View report card'**
  String get parentViewReportCard;

  /// No description provided for @parentNoRecentResults.
  ///
  /// In en, this message translates to:
  /// **'No recent results'**
  String get parentNoRecentResults;

  /// No description provided for @parentExamColumn.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get parentExamColumn;

  /// No description provided for @parentAverageColumn.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get parentAverageColumn;

  /// No description provided for @parentPositionColumn.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get parentPositionColumn;

  /// No description provided for @parentAttendanceAndFees.
  ///
  /// In en, this message translates to:
  /// **'Attendance & fees'**
  String get parentAttendanceAndFees;

  /// No description provided for @parentLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get parentLate;

  /// No description provided for @parentBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get parentBalance;

  /// No description provided for @parentViewFeeStatement.
  ///
  /// In en, this message translates to:
  /// **'View fee statement'**
  String get parentViewFeeStatement;

  /// No description provided for @parentManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get parentManage;

  /// No description provided for @parentLoadingLeaveStatus.
  ///
  /// In en, this message translates to:
  /// **'Loading leave status…'**
  String get parentLoadingLeaveStatus;

  /// No description provided for @parentCouldNotLoadLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'Could not load leave requests'**
  String get parentCouldNotLoadLeaveRequests;

  /// No description provided for @parentNoActiveLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'No active leave requests'**
  String get parentNoActiveLeaveRequests;

  /// No description provided for @parentAnnouncementsMessages.
  ///
  /// In en, this message translates to:
  /// **'Announcements & messages'**
  String get parentAnnouncementsMessages;

  /// No description provided for @parentNoNewNotifications.
  ///
  /// In en, this message translates to:
  /// **'No new notifications'**
  String get parentNoNewNotifications;

  /// No description provided for @parentUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming events'**
  String get parentUpcomingEvents;

  /// No description provided for @parentNoUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events'**
  String get parentNoUpcomingEvents;

  /// No description provided for @parentModulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent modules'**
  String get parentModulesTitle;

  /// No description provided for @parentGuardianFather.
  ///
  /// In en, this message translates to:
  /// **'Father / Guardian account'**
  String get parentGuardianFather;

  /// No description provided for @parentGuardianMother.
  ///
  /// In en, this message translates to:
  /// **'Mother / Guardian account'**
  String get parentGuardianMother;

  /// No description provided for @parentGuardianSponsor.
  ///
  /// In en, this message translates to:
  /// **'Sponsor account'**
  String get parentGuardianSponsor;

  /// No description provided for @parentGuardianRelative.
  ///
  /// In en, this message translates to:
  /// **'Relative / Guardian account'**
  String get parentGuardianRelative;

  /// No description provided for @parentGuardianDefault.
  ///
  /// In en, this message translates to:
  /// **'Parent / Guardian account'**
  String get parentGuardianDefault;

  /// No description provided for @parentAdmissionNumber.
  ///
  /// In en, this message translates to:
  /// **'Admission: {number}'**
  String parentAdmissionNumber(String number);

  /// No description provided for @parentResultTimeline.
  ///
  /// In en, this message translates to:
  /// **'Avg {average} · Pos {position}'**
  String parentResultTimeline(String average, String position);

  /// No description provided for @parentModLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave requests'**
  String get parentModLeaveTitle;

  /// No description provided for @parentModLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Request absence or campus exit'**
  String get parentModLeaveSubtitle;

  /// No description provided for @parentModProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Student profile'**
  String get parentModProfileTitle;

  /// No description provided for @parentModProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View your child\'s details'**
  String get parentModProfileSubtitle;

  /// No description provided for @parentModAttendanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Present, absent & late history'**
  String get parentModAttendanceSubtitle;

  /// No description provided for @parentModTimetableTitle.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get parentModTimetableTitle;

  /// No description provided for @parentModTimetableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily & weekly class schedule'**
  String get parentModTimetableSubtitle;

  /// No description provided for @parentModResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get parentModResultsTitle;

  /// No description provided for @parentModResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exams & report cards'**
  String get parentModResultsSubtitle;

  /// No description provided for @parentModFeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get parentModFeesTitle;

  /// No description provided for @parentModFeesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Statements & payment history'**
  String get parentModFeesSubtitle;

  /// No description provided for @parentModHealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits & medical alerts'**
  String get parentModHealthSubtitle;

  /// No description provided for @parentModDisciplineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Warnings & case records'**
  String get parentModDisciplineSubtitle;

  /// No description provided for @parentModTransportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Route & driver contact'**
  String get parentModTransportSubtitle;

  /// No description provided for @parentModAnnouncementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get parentModAnnouncementsTitle;

  /// No description provided for @parentModAnnouncementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'School notices & schedules'**
  String get parentModAnnouncementsSubtitle;

  /// No description provided for @parentModMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get parentModMessagesTitle;

  /// No description provided for @parentModMessagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contact teachers & administration'**
  String get parentModMessagesSubtitle;

  /// No description provided for @parentModEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming events'**
  String get parentModEventsTitle;

  /// No description provided for @parentModEventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exams, meetings & closing day'**
  String get parentModEventsSubtitle;

  /// No description provided for @parentModContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact details'**
  String get parentModContactTitle;

  /// No description provided for @parentModContactSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update phone or email (approval required)'**
  String get parentModContactSubtitle;

  /// No description provided for @parentModulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Monitor and communicate about your children'**
  String get parentModulesSubtitle;

  /// No description provided for @parentNewRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get parentNewRequest;

  /// No description provided for @parentDateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} → {end}'**
  String parentDateRange(String start, String end);

  /// No description provided for @parentLeaveRequestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Leave request submitted'**
  String get parentLeaveRequestSubmitted;

  /// No description provided for @parentPresentDays.
  ///
  /// In en, this message translates to:
  /// **'Present days'**
  String get parentPresentDays;

  /// No description provided for @parentAbsentDays.
  ///
  /// In en, this message translates to:
  /// **'Absent days'**
  String get parentAbsentDays;

  /// No description provided for @parentReportCardTitle.
  ///
  /// In en, this message translates to:
  /// **'{term} · {year}'**
  String parentReportCardTitle(String term, String year);

  /// No description provided for @parentReportCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{className} {streamName} · Avg {average} · Grade {grade}'**
  String parentReportCardSubtitle(
      String className, String streamName, String average, String grade);

  /// No description provided for @parentResultFallback.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get parentResultFallback;

  /// No description provided for @parentTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get parentTotalDue;

  /// No description provided for @parentClinicVisit.
  ///
  /// In en, this message translates to:
  /// **'Clinic visit'**
  String get parentClinicVisit;

  /// No description provided for @parentDisciplineCase.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get parentDisciplineCase;

  /// No description provided for @parentRouteDetails.
  ///
  /// In en, this message translates to:
  /// **'Route details'**
  String get parentRouteDetails;

  /// No description provided for @parentRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get parentRouteLabel;

  /// No description provided for @parentVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get parentVehicleLabel;

  /// No description provided for @parentDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get parentDriverLabel;

  /// No description provided for @parentPickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get parentPickupLabel;

  /// No description provided for @parentMessageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get parentMessageSent;

  /// No description provided for @parentContactSchoolTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact school'**
  String get parentContactSchoolTitle;

  /// No description provided for @parentContactSchoolSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your details or request a meeting'**
  String get parentContactSchoolSubtitle;

  /// No description provided for @parentUpdateContactDetails.
  ///
  /// In en, this message translates to:
  /// **'Update contact details'**
  String get parentUpdateContactDetails;

  /// No description provided for @parentSubmitUpdate.
  ///
  /// In en, this message translates to:
  /// **'Submit update'**
  String get parentSubmitUpdate;

  /// No description provided for @parentRequestMeeting.
  ///
  /// In en, this message translates to:
  /// **'Request meeting'**
  String get parentRequestMeeting;

  /// No description provided for @parentPreferredDate.
  ///
  /// In en, this message translates to:
  /// **'Preferred date'**
  String get parentPreferredDate;

  /// No description provided for @parentPreferredDateHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get parentPreferredDateHint;

  /// No description provided for @parentContactUpdateSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Contact update submitted'**
  String get parentContactUpdateSubmitted;

  /// No description provided for @parentMeetingRequestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Meeting request submitted'**
  String get parentMeetingRequestSubmitted;

  /// No description provided for @parentMeetingDefaultTopic.
  ///
  /// In en, this message translates to:
  /// **'Parent meeting'**
  String get parentMeetingDefaultTopic;

  /// No description provided for @parentSelectChild.
  ///
  /// In en, this message translates to:
  /// **'Select child'**
  String get parentSelectChild;

  /// No description provided for @parentCouldNotLoadChildren.
  ///
  /// In en, this message translates to:
  /// **'Could not load children: {error}'**
  String parentCouldNotLoadChildren(String error);

  /// No description provided for @parentNavContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get parentNavContact;

  /// No description provided for @doHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline Officer'**
  String get doHubTitle;

  /// No description provided for @doHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'School-wide student conduct & corrective actions'**
  String get doHubSubtitle;

  /// No description provided for @doYourModules.
  ///
  /// In en, this message translates to:
  /// **'Your modules'**
  String get doYourModules;

  /// No description provided for @doLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading discipline overview…'**
  String get doLoadingOverview;

  /// No description provided for @doDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Student conduct, investigations & corrective actions'**
  String get doDashboardSubtitle;

  /// No description provided for @doDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Officer'**
  String get doDefaultName;

  /// No description provided for @doWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Maintain school discipline, investigate misconduct, and coordinate corrective actions across the school.'**
  String get doWelcomeMessage;

  /// No description provided for @doOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline overview'**
  String get doOverviewTitle;

  /// No description provided for @doActiveCases.
  ///
  /// In en, this message translates to:
  /// **'Active cases'**
  String get doActiveCases;

  /// No description provided for @doOpenedThisTerm.
  ///
  /// In en, this message translates to:
  /// **'Opened this term'**
  String get doOpenedThisTerm;

  /// No description provided for @doClosedThisTerm.
  ///
  /// In en, this message translates to:
  /// **'Closed this term'**
  String get doClosedThisTerm;

  /// No description provided for @doUnderWarning.
  ///
  /// In en, this message translates to:
  /// **'Under warning'**
  String get doUnderWarning;

  /// No description provided for @doUnderSuspension.
  ///
  /// In en, this message translates to:
  /// **'Under suspension'**
  String get doUnderSuspension;

  /// No description provided for @doIncidentStatistics.
  ///
  /// In en, this message translates to:
  /// **'Incident statistics'**
  String get doIncidentStatistics;

  /// No description provided for @doFighting.
  ///
  /// In en, this message translates to:
  /// **'Fighting'**
  String get doFighting;

  /// No description provided for @doTruancy.
  ///
  /// In en, this message translates to:
  /// **'Truancy'**
  String get doTruancy;

  /// No description provided for @doBullying.
  ///
  /// In en, this message translates to:
  /// **'Bullying'**
  String get doBullying;

  /// No description provided for @doVandalism.
  ///
  /// In en, this message translates to:
  /// **'Vandalism'**
  String get doVandalism;

  /// No description provided for @doAcademicMisconduct.
  ///
  /// In en, this message translates to:
  /// **'Academic misconduct'**
  String get doAcademicMisconduct;

  /// No description provided for @doViewAllAlerts.
  ///
  /// In en, this message translates to:
  /// **'View all alerts & messages'**
  String get doViewAllAlerts;

  /// No description provided for @doDailyWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Daily workflow'**
  String get doDailyWorkflow;

  /// No description provided for @doQuickReviewIncidents.
  ///
  /// In en, this message translates to:
  /// **'Review new incident reports'**
  String get doQuickReviewIncidents;

  /// No description provided for @doQuickFollowInvestigations.
  ///
  /// In en, this message translates to:
  /// **'Follow up investigations'**
  String get doQuickFollowInvestigations;

  /// No description provided for @doQuickNotifyParents.
  ///
  /// In en, this message translates to:
  /// **'Notify parents when required'**
  String get doQuickNotifyParents;

  /// No description provided for @doQuickGenerateReports.
  ///
  /// In en, this message translates to:
  /// **'Generate discipline reports'**
  String get doQuickGenerateReports;

  /// No description provided for @doModCasesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open, investigate & close misconduct cases'**
  String get doModCasesSubtitle;

  /// No description provided for @doModInvestigationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Investigations'**
  String get doModInvestigationsTitle;

  /// No description provided for @doModInvestigationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notes, statements & evidence tracking'**
  String get doModInvestigationsSubtitle;

  /// No description provided for @doModBehaviorTitle.
  ///
  /// In en, this message translates to:
  /// **'Student behavior records'**
  String get doModBehaviorTitle;

  /// No description provided for @doModBehaviorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Warnings, suspensions & case history'**
  String get doModBehaviorSubtitle;

  /// No description provided for @doModWarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get doModWarningsTitle;

  /// No description provided for @doModWarningsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verbal, written & final warnings'**
  String get doModWarningsSubtitle;

  /// No description provided for @doModSuspensionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspensions'**
  String get doModSuspensionsTitle;

  /// No description provided for @doModSuspensionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'In-school & out-of-school suspensions'**
  String get doModSuspensionsSubtitle;

  /// No description provided for @doModExpulsionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Expulsion recommendations'**
  String get doModExpulsionsTitle;

  /// No description provided for @doModExpulsionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit severe cases to headmaster'**
  String get doModExpulsionsSubtitle;

  /// No description provided for @doModReferralsTitle.
  ///
  /// In en, this message translates to:
  /// **'Counseling referrals'**
  String get doModReferralsTitle;

  /// No description provided for @doModReferralsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Counselor, matron & parent meetings'**
  String get doModReferralsSubtitle;

  /// No description provided for @doModCommunicationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMS, email & portal notifications'**
  String get doModCommunicationsSubtitle;

  /// No description provided for @doModPositiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Positive conduct'**
  String get doModPositiveTitle;

  /// No description provided for @doModPositiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Leadership, awards & community service'**
  String get doModPositiveSubtitle;

  /// No description provided for @doModRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'School rules & policies'**
  String get doModRulesTitle;

  /// No description provided for @doModRulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Code of conduct & punishment guidelines'**
  String get doModRulesSubtitle;

  /// No description provided for @doModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Trends, repeat offenders & summaries'**
  String get doModReportsSubtitle;

  /// No description provided for @doCasesPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open cases, investigations, and resolutions'**
  String get doCasesPageSubtitle;

  /// No description provided for @doNewCase.
  ///
  /// In en, this message translates to:
  /// **'New case'**
  String get doNewCase;

  /// No description provided for @doNoCases.
  ///
  /// In en, this message translates to:
  /// **'No cases'**
  String get doNoCases;

  /// No description provided for @doNoCasesMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a case when a referral or incident needs formal tracking.'**
  String get doNoCasesMessage;

  /// No description provided for @doNewDisciplineCase.
  ///
  /// In en, this message translates to:
  /// **'New discipline case'**
  String get doNewDisciplineCase;

  /// No description provided for @doDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get doDescription;

  /// No description provided for @doSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get doSeverity;

  /// No description provided for @doSetStatus.
  ///
  /// In en, this message translates to:
  /// **'Set status: {status}'**
  String doSetStatus(String status);

  /// No description provided for @doAddInvestigationNote.
  ///
  /// In en, this message translates to:
  /// **'Add investigation note'**
  String get doAddInvestigationNote;

  /// No description provided for @doInvestigationNote.
  ///
  /// In en, this message translates to:
  /// **'Investigation note'**
  String get doInvestigationNote;

  /// No description provided for @doWarningsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Formal warnings issued to students'**
  String get doWarningsPageSubtitle;

  /// No description provided for @doIssueWarning.
  ///
  /// In en, this message translates to:
  /// **'Issue warning'**
  String get doIssueWarning;

  /// No description provided for @doNoWarnings.
  ///
  /// In en, this message translates to:
  /// **'No warnings'**
  String get doNoWarnings;

  /// No description provided for @doNoWarningsMessage.
  ///
  /// In en, this message translates to:
  /// **'Issue a formal warning after repeated or serious misconduct.'**
  String get doNoWarningsMessage;

  /// No description provided for @doIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get doIssue;

  /// No description provided for @doReportsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Case volume, severity mix, and trends'**
  String get doReportsPageSubtitle;

  /// No description provided for @doKpiOpenCases.
  ///
  /// In en, this message translates to:
  /// **'Open cases'**
  String get doKpiOpenCases;

  /// No description provided for @doKpiWarningsTerm.
  ///
  /// In en, this message translates to:
  /// **'Warnings (term)'**
  String get doKpiWarningsTerm;

  /// No description provided for @doKpiSuspensions.
  ///
  /// In en, this message translates to:
  /// **'Suspensions'**
  String get doKpiSuspensions;

  /// No description provided for @doKpiReferrals.
  ///
  /// In en, this message translates to:
  /// **'Referrals'**
  String get doKpiReferrals;

  /// No description provided for @doInvestigationsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cases currently under investigation'**
  String get doInvestigationsPageSubtitle;

  /// No description provided for @doBehaviorPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Behavior records'**
  String get doBehaviorPageTitle;

  /// No description provided for @doBehaviorPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Referrals linked to student conduct'**
  String get doBehaviorPageSubtitle;

  /// No description provided for @doNewReferral.
  ///
  /// In en, this message translates to:
  /// **'New referral'**
  String get doNewReferral;

  /// No description provided for @doBehaviorReferral.
  ///
  /// In en, this message translates to:
  /// **'Behavior referral'**
  String get doBehaviorReferral;

  /// No description provided for @doReferralRecorded.
  ///
  /// In en, this message translates to:
  /// **'Referral recorded'**
  String get doReferralRecorded;

  /// No description provided for @doSuspensionsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Active and recent student suspensions'**
  String get doSuspensionsPageSubtitle;

  /// No description provided for @doCreateSuspension.
  ///
  /// In en, this message translates to:
  /// **'Create suspension'**
  String get doCreateSuspension;

  /// No description provided for @doSuspensionTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get doSuspensionTitle;

  /// No description provided for @doSuspensionRecorded.
  ///
  /// In en, this message translates to:
  /// **'Suspension recorded'**
  String get doSuspensionRecorded;

  /// No description provided for @doExpulsionsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Expulsions'**
  String get doExpulsionsPageTitle;

  /// No description provided for @doExpulsionsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Expulsion recommendations and decisions'**
  String get doExpulsionsPageSubtitle;

  /// No description provided for @doRecommendExpulsion.
  ///
  /// In en, this message translates to:
  /// **'Recommend expulsion'**
  String get doRecommendExpulsion;

  /// No description provided for @doExpulsionRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Expulsion recommendation'**
  String get doExpulsionRecommendation;

  /// No description provided for @doSupportingNotes.
  ///
  /// In en, this message translates to:
  /// **'Supporting notes'**
  String get doSupportingNotes;

  /// No description provided for @doExpulsionRecommended.
  ///
  /// In en, this message translates to:
  /// **'Expulsion recommended'**
  String get doExpulsionRecommended;

  /// No description provided for @doReferralsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Incoming misconduct referrals'**
  String get doReferralsPageSubtitle;

  /// No description provided for @doLogReferral.
  ///
  /// In en, this message translates to:
  /// **'Log referral'**
  String get doLogReferral;

  /// No description provided for @doReferralTitle.
  ///
  /// In en, this message translates to:
  /// **'Referral'**
  String get doReferralTitle;

  /// No description provided for @doReferredBy.
  ///
  /// In en, this message translates to:
  /// **'Referred by'**
  String get doReferredBy;

  /// No description provided for @doReferralLogged.
  ///
  /// In en, this message translates to:
  /// **'Referral logged'**
  String get doReferralLogged;

  /// No description provided for @doCommunicationsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Communications'**
  String get doCommunicationsPageTitle;

  /// No description provided for @doCommunicationsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Parent and staff discipline notices'**
  String get doCommunicationsPageSubtitle;

  /// No description provided for @doSendNotice.
  ///
  /// In en, this message translates to:
  /// **'Send notice'**
  String get doSendNotice;

  /// No description provided for @doDisciplineNotice.
  ///
  /// In en, this message translates to:
  /// **'Discipline notice'**
  String get doDisciplineNotice;

  /// No description provided for @doRecipientField.
  ///
  /// In en, this message translates to:
  /// **'Recipient (PARENT / STAFF)'**
  String get doRecipientField;

  /// No description provided for @doNoticeSent.
  ///
  /// In en, this message translates to:
  /// **'Notice sent'**
  String get doNoticeSent;

  /// No description provided for @doPositivePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Positive conduct'**
  String get doPositivePageTitle;

  /// No description provided for @doPositivePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Merit and good behavior recognition'**
  String get doPositivePageSubtitle;

  /// No description provided for @doRecordMerit.
  ///
  /// In en, this message translates to:
  /// **'Record merit'**
  String get doRecordMerit;

  /// No description provided for @doReasonAchievement.
  ///
  /// In en, this message translates to:
  /// **'Reason / achievement'**
  String get doReasonAchievement;

  /// No description provided for @doMeritRecorded.
  ///
  /// In en, this message translates to:
  /// **'Merit recorded'**
  String get doMeritRecorded;

  /// No description provided for @doRulesPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Rules & policies'**
  String get doRulesPageTitle;

  /// No description provided for @doRulesPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'School discipline code (read-only)'**
  String get doRulesPageSubtitle;

  /// No description provided for @doCaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get doCaseLabel;

  /// No description provided for @sdHubTitle.
  ///
  /// In en, this message translates to:
  /// **'School Director'**
  String get sdHubTitle;

  /// No description provided for @sdInstitutionHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get sdInstitutionHubTitle;

  /// No description provided for @sdHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{schoolName} · Executive oversight & strategic leadership'**
  String sdHubSubtitle(String schoolName);

  /// No description provided for @sdDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{schoolName} · Executive oversight'**
  String sdDashboardSubtitle(String schoolName);

  /// No description provided for @sdExecutiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Executive'**
  String get sdExecutiveTitle;

  /// No description provided for @sdLoadingExecutiveOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading executive overview…'**
  String get sdLoadingExecutiveOverview;

  /// No description provided for @sdDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get sdDefaultName;

  /// No description provided for @sdMobileWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Your mobile executive snapshot — no need to open operational modules.'**
  String get sdMobileWelcomeMessage;

  /// No description provided for @sdApprovalsAwaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} approval(s) awaiting decision'**
  String sdApprovalsAwaiting(int count);

  /// No description provided for @sdSchoolPerformance.
  ///
  /// In en, this message translates to:
  /// **'School performance'**
  String get sdSchoolPerformance;

  /// No description provided for @sdEnrollment.
  ///
  /// In en, this message translates to:
  /// **'Enrollment'**
  String get sdEnrollment;

  /// No description provided for @sdStaffAttendanceKpi.
  ///
  /// In en, this message translates to:
  /// **'Staff attendance'**
  String get sdStaffAttendanceKpi;

  /// No description provided for @sdSecurityAlerts.
  ///
  /// In en, this message translates to:
  /// **'Security alerts'**
  String get sdSecurityAlerts;

  /// No description provided for @sdEmergencies.
  ///
  /// In en, this message translates to:
  /// **'Emergencies'**
  String get sdEmergencies;

  /// No description provided for @sdKeyFinancialIndicator.
  ///
  /// In en, this message translates to:
  /// **'Key financial indicator'**
  String get sdKeyFinancialIndicator;

  /// No description provided for @sdQuickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get sdQuickAccess;

  /// No description provided for @sdWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Monitor school performance, approve executive requests, and oversee all departments.'**
  String get sdWelcomeMessage;

  /// No description provided for @sdTotalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total students'**
  String get sdTotalStudents;

  /// No description provided for @sdBoarding.
  ///
  /// In en, this message translates to:
  /// **'Boarding'**
  String get sdBoarding;

  /// No description provided for @sdDayScholars.
  ///
  /// In en, this message translates to:
  /// **'Day scholars'**
  String get sdDayScholars;

  /// No description provided for @sdNewAdmissions.
  ///
  /// In en, this message translates to:
  /// **'New admissions'**
  String get sdNewAdmissions;

  /// No description provided for @sdWithdrawals.
  ///
  /// In en, this message translates to:
  /// **'Withdrawals'**
  String get sdWithdrawals;

  /// No description provided for @sdTotalEmployees.
  ///
  /// In en, this message translates to:
  /// **'Total employees'**
  String get sdTotalEmployees;

  /// No description provided for @sdTeachingStaff.
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get sdTeachingStaff;

  /// No description provided for @sdNonTeachingStaff.
  ///
  /// In en, this message translates to:
  /// **'Non-teaching'**
  String get sdNonTeachingStaff;

  /// No description provided for @sdSchoolAverage.
  ///
  /// In en, this message translates to:
  /// **'School average'**
  String get sdSchoolAverage;

  /// No description provided for @sdPassRate.
  ///
  /// In en, this message translates to:
  /// **'Pass rate'**
  String get sdPassRate;

  /// No description provided for @sdBestClass.
  ///
  /// In en, this message translates to:
  /// **'Best class'**
  String get sdBestClass;

  /// No description provided for @sdBestSubject.
  ///
  /// In en, this message translates to:
  /// **'Best subject'**
  String get sdBestSubject;

  /// No description provided for @sdRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get sdRevenue;

  /// No description provided for @sdFeesCollected.
  ///
  /// In en, this message translates to:
  /// **'Fees collected'**
  String get sdFeesCollected;

  /// No description provided for @sdProfitLoss.
  ///
  /// In en, this message translates to:
  /// **'Profit / loss'**
  String get sdProfitLoss;

  /// No description provided for @sdActiveVehicles.
  ///
  /// In en, this message translates to:
  /// **'Active vehicles'**
  String get sdActiveVehicles;

  /// No description provided for @sdHostelOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Hostel occupancy'**
  String get sdHostelOccupancy;

  /// No description provided for @sdSecurityIncidents.
  ///
  /// In en, this message translates to:
  /// **'Security incidents'**
  String get sdSecurityIncidents;

  /// No description provided for @sdPendingApprovalsSection.
  ///
  /// In en, this message translates to:
  /// **'Pending approvals'**
  String get sdPendingApprovalsSection;

  /// No description provided for @sdAwaitingDecision.
  ///
  /// In en, this message translates to:
  /// **'Awaiting decision'**
  String get sdAwaitingDecision;

  /// No description provided for @sdDepartmentHeads.
  ///
  /// In en, this message translates to:
  /// **'Department heads'**
  String get sdDepartmentHeads;

  /// No description provided for @sdNoDepartmentHeads.
  ///
  /// In en, this message translates to:
  /// **'No department heads listed'**
  String get sdNoDepartmentHeads;

  /// No description provided for @sdQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get sdQuickActions;

  /// No description provided for @sdReviewApprovals.
  ///
  /// In en, this message translates to:
  /// **'Review approvals'**
  String get sdReviewApprovals;

  /// No description provided for @sdViewAnalytics.
  ///
  /// In en, this message translates to:
  /// **'View analytics'**
  String get sdViewAnalytics;

  /// No description provided for @sdMonitorDepartments.
  ///
  /// In en, this message translates to:
  /// **'Monitor departments'**
  String get sdMonitorDepartments;

  /// No description provided for @sdExecutiveReports.
  ///
  /// In en, this message translates to:
  /// **'Executive reports'**
  String get sdExecutiveReports;

  /// No description provided for @sdCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'{fileName} copied to clipboard'**
  String sdCopiedToClipboard(String fileName);

  /// No description provided for @sdExported.
  ///
  /// In en, this message translates to:
  /// **'Exported {fileName} ({format})'**
  String sdExported(String fileName, String format);

  /// No description provided for @sdExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String sdExportFailed(String error);

  /// No description provided for @sdAuditPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Executive audit logs'**
  String get sdAuditPageTitle;

  /// No description provided for @sdAuditPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'System activity, approvals, and compliance events'**
  String get sdAuditPageSubtitle;

  /// No description provided for @sdCouldNotLoadAuditLogs.
  ///
  /// In en, this message translates to:
  /// **'Could not load audit logs'**
  String get sdCouldNotLoadAuditLogs;

  /// No description provided for @sdNoAuditEntries.
  ///
  /// In en, this message translates to:
  /// **'No audit entries'**
  String get sdNoAuditEntries;

  /// No description provided for @sdNoAuditEntriesMessage.
  ///
  /// In en, this message translates to:
  /// **'Executive actions and system events will appear here.'**
  String get sdNoAuditEntriesMessage;

  /// No description provided for @sdActionFallback.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get sdActionFallback;

  /// No description provided for @sdModApprovalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Approval center'**
  String get sdModApprovalsTitle;

  /// No description provided for @sdModApprovalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review & decide executive requests'**
  String get sdModApprovalsSubtitle;

  /// No description provided for @sdModAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Executive analytics'**
  String get sdModAnalyticsTitle;

  /// No description provided for @sdModAnalyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Academic, financial & HR insights'**
  String get sdModAnalyticsSubtitle;

  /// No description provided for @sdModDepartmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Department monitoring'**
  String get sdModDepartmentsTitle;

  /// No description provided for @sdModDepartmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Status across school departments'**
  String get sdModDepartmentsSubtitle;

  /// No description provided for @sdModCommunicationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send announcements to staff & parents'**
  String get sdModCommunicationsSubtitle;

  /// No description provided for @sdModStrategicTitle.
  ///
  /// In en, this message translates to:
  /// **'Strategic goals'**
  String get sdModStrategicTitle;

  /// No description provided for @sdModStrategicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track goals & institutional targets'**
  String get sdModStrategicSubtitle;

  /// No description provided for @sdModRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Risk & compliance'**
  String get sdModRiskTitle;

  /// No description provided for @sdModRiskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open risks & regulatory documents'**
  String get sdModRiskSubtitle;

  /// No description provided for @sdModAdmissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Admissions oversight'**
  String get sdModAdmissionsTitle;

  /// No description provided for @sdModAdmissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enrollment capacity & applications'**
  String get sdModAdmissionsSubtitle;

  /// No description provided for @sdModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Executive reports'**
  String get sdModReportsTitle;

  /// No description provided for @sdModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Academic, financial & operational summaries'**
  String get sdModReportsSubtitle;

  /// No description provided for @sdModAuditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'System activity & executive actions'**
  String get sdModAuditSubtitle;

  /// No description provided for @sdApprovalsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review and decide executive requests'**
  String get sdApprovalsPageSubtitle;

  /// No description provided for @sdRequestDecision.
  ///
  /// In en, this message translates to:
  /// **'Request {decision}'**
  String sdRequestDecision(String decision);

  /// No description provided for @sdAnalyticsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Academic, financial and HR insights'**
  String get sdAnalyticsPageSubtitle;

  /// No description provided for @sdDepartmentsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Status across school departments'**
  String get sdDepartmentsPageSubtitle;

  /// No description provided for @sdCommsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send announcements to staff and parents'**
  String get sdCommsPageSubtitle;

  /// No description provided for @sdSendAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Send announcement'**
  String get sdSendAnnouncement;

  /// No description provided for @sdAudienceField.
  ///
  /// In en, this message translates to:
  /// **'Audience (ALL / STAFF / PARENTS)'**
  String get sdAudienceField;

  /// No description provided for @sdAnnouncementSent.
  ///
  /// In en, this message translates to:
  /// **'Announcement sent'**
  String get sdAnnouncementSent;

  /// No description provided for @sdStrategicPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track goals and institutional targets'**
  String get sdStrategicPageSubtitle;

  /// No description provided for @sdCreateGoal.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get sdCreateGoal;

  /// No description provided for @sdStrategicGoal.
  ///
  /// In en, this message translates to:
  /// **'Strategic goal'**
  String get sdStrategicGoal;

  /// No description provided for @sdGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal title'**
  String get sdGoalTitle;

  /// No description provided for @sdGoalCreated.
  ///
  /// In en, this message translates to:
  /// **'Goal created'**
  String get sdGoalCreated;

  /// No description provided for @sdRiskPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Regulatory documents and compliance status'**
  String get sdRiskPageSubtitle;

  /// No description provided for @sdAdmissionsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enrollment capacity and applications'**
  String get sdAdmissionsPageSubtitle;

  /// No description provided for @sdReportsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Academic, financial and operational summaries'**
  String get sdReportsPageSubtitle;

  /// No description provided for @sdHelloGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String sdHelloGreeting(String name);

  /// No description provided for @drvHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get drvHubTitle;

  /// No description provided for @drvHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle, route, trips & passenger operations'**
  String get drvHubSubtitle;

  /// No description provided for @drvModulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver modules'**
  String get drvModulesTitle;

  /// No description provided for @drvDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get drvDefaultName;

  /// No description provided for @drvLoadingAssignment.
  ///
  /// In en, this message translates to:
  /// **'Loading today\'s assignment…'**
  String get drvLoadingAssignment;

  /// No description provided for @drvNoAssignmentTitle.
  ///
  /// In en, this message translates to:
  /// **'No assignment'**
  String get drvNoAssignmentTitle;

  /// No description provided for @drvTodayRoute.
  ///
  /// In en, this message translates to:
  /// **'Today\'s route'**
  String get drvTodayRoute;

  /// No description provided for @drvWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete your inspection, run your route, and record trip details safely.'**
  String get drvWelcomeMessage;

  /// No description provided for @drvTodayAssignmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s assignment'**
  String get drvTodayAssignmentTitle;

  /// No description provided for @drvRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get drvRouteLabel;

  /// No description provided for @drvPickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get drvPickupLabel;

  /// No description provided for @drvDropOffLabel.
  ///
  /// In en, this message translates to:
  /// **'Drop-off'**
  String get drvDropOffLabel;

  /// No description provided for @drvTripLabel.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get drvTripLabel;

  /// No description provided for @drvPlateLabel.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get drvPlateLabel;

  /// No description provided for @drvMileageLabel.
  ///
  /// In en, this message translates to:
  /// **'Mileage'**
  String get drvMileageLabel;

  /// No description provided for @drvFuelLabel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get drvFuelLabel;

  /// No description provided for @drvConditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get drvConditionLabel;

  /// No description provided for @drvLastServiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Last service'**
  String get drvLastServiceLabel;

  /// No description provided for @drvMorningWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Morning workflow'**
  String get drvMorningWorkflow;

  /// No description provided for @drvCompleteInspection.
  ///
  /// In en, this message translates to:
  /// **'Complete pre-trip inspection'**
  String get drvCompleteInspection;

  /// No description provided for @drvInspectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Inspection: {status}'**
  String drvInspectionStatus(String status);

  /// No description provided for @drvReviewPassengerList.
  ///
  /// In en, this message translates to:
  /// **'Review passenger list'**
  String get drvReviewPassengerList;

  /// No description provided for @drvStartTrip.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get drvStartTrip;

  /// No description provided for @drvManageActiveTrip.
  ///
  /// In en, this message translates to:
  /// **'Manage active trip'**
  String get drvManageActiveTrip;

  /// No description provided for @drvReportIncidentOrDelay.
  ///
  /// In en, this message translates to:
  /// **'Report incident or delay'**
  String get drvReportIncidentOrDelay;

  /// No description provided for @drvModVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned vehicle'**
  String get drvModVehicleTitle;

  /// No description provided for @drvModVehicleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plate, model, capacity & compliance'**
  String get drvModVehicleSubtitle;

  /// No description provided for @drvModRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned route'**
  String get drvModRouteTitle;

  /// No description provided for @drvModRouteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup/drop-off points & schedule'**
  String get drvModRouteSubtitle;

  /// No description provided for @drvModInspectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily inspection'**
  String get drvModInspectionTitle;

  /// No description provided for @drvModInspectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pre-trip vehicle checklist'**
  String get drvModInspectionSubtitle;

  /// No description provided for @drvModPassengersTitle.
  ///
  /// In en, this message translates to:
  /// **'Passenger list'**
  String get drvModPassengersTitle;

  /// No description provided for @drvModPassengersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verify students at pickup & drop-off'**
  String get drvModPassengersSubtitle;

  /// No description provided for @drvModTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip management'**
  String get drvModTripTitle;

  /// No description provided for @drvModTripSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start/end trip & attendance'**
  String get drvModTripSubtitle;

  /// No description provided for @drvModFuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Fuel recording'**
  String get drvModFuelTitle;

  /// No description provided for @drvModFuelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit fuel quantity & cost'**
  String get drvModFuelSubtitle;

  /// No description provided for @drvModIncidentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incident reporting'**
  String get drvModIncidentsTitle;

  /// No description provided for @drvModIncidentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accidents, delays & safety issues'**
  String get drvModIncidentsSubtitle;

  /// No description provided for @drvModMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance requests'**
  String get drvModMaintenanceTitle;

  /// No description provided for @drvModMaintenanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report vehicle problems'**
  String get drvModMaintenanceSubtitle;

  /// No description provided for @drvModMessagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notices from transport office'**
  String get drvModMessagesSubtitle;

  /// No description provided for @drvModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get drvModReportsTitle;

  /// No description provided for @drvModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Trip, fuel & incident history'**
  String get drvModReportsSubtitle;

  /// No description provided for @drvVehiclePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View only — vehicle details for your shift'**
  String get drvVehiclePageSubtitle;

  /// No description provided for @drvCouldNotLoadVehicle.
  ///
  /// In en, this message translates to:
  /// **'Could not load vehicle'**
  String get drvCouldNotLoadVehicle;

  /// No description provided for @drvNoVehicleAssigned.
  ///
  /// In en, this message translates to:
  /// **'No vehicle assigned'**
  String get drvNoVehicleAssigned;

  /// No description provided for @drvContactHeadDriver.
  ///
  /// In en, this message translates to:
  /// **'Contact the head driver.'**
  String get drvContactHeadDriver;

  /// No description provided for @drvRoutePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup points, schedule & assigned students'**
  String get drvRoutePageSubtitle;

  /// No description provided for @drvCouldNotLoadRoute.
  ///
  /// In en, this message translates to:
  /// **'Could not load route'**
  String get drvCouldNotLoadRoute;

  /// No description provided for @drvNoRouteAssigned.
  ///
  /// In en, this message translates to:
  /// **'No route assigned'**
  String get drvNoRouteAssigned;

  /// No description provided for @drvPickupPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup points'**
  String get drvPickupPointsTitle;

  /// No description provided for @drvAssignedStudents.
  ///
  /// In en, this message translates to:
  /// **'Assigned students ({count})'**
  String drvAssignedStudents(int count);

  /// No description provided for @drvPassengerPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verify passengers during pickup and drop-off'**
  String get drvPassengerPageSubtitle;

  /// No description provided for @drvCouldNotLoadPassengers.
  ///
  /// In en, this message translates to:
  /// **'Could not load passengers'**
  String get drvCouldNotLoadPassengers;

  /// No description provided for @drvNoPassengers.
  ///
  /// In en, this message translates to:
  /// **'No passengers'**
  String get drvNoPassengers;

  /// No description provided for @drvNoStudentsAssigned.
  ///
  /// In en, this message translates to:
  /// **'No students assigned to your route.'**
  String get drvNoStudentsAssigned;

  /// No description provided for @drvStudentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} students'**
  String drvStudentsCount(int count);

  /// No description provided for @drvInspectionPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete pre-trip checklist — report defects immediately'**
  String get drvInspectionPageSubtitle;

  /// No description provided for @drvTripPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start/end trip and mark passenger attendance'**
  String get drvTripPageSubtitle;

  /// No description provided for @drvFuelPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit fuel quantity, cost & mileage — approval required'**
  String get drvFuelPageSubtitle;

  /// No description provided for @drvNewFuelEntry.
  ///
  /// In en, this message translates to:
  /// **'New fuel entry'**
  String get drvNewFuelEntry;

  /// No description provided for @drvFuelQuantityLitres.
  ///
  /// In en, this message translates to:
  /// **'Fuel quantity (litres)'**
  String get drvFuelQuantityLitres;

  /// No description provided for @drvFuelCostTzs.
  ///
  /// In en, this message translates to:
  /// **'Fuel cost (TZS)'**
  String get drvFuelCostTzs;

  /// No description provided for @drvMileageAtRefueling.
  ///
  /// In en, this message translates to:
  /// **'Mileage at refueling'**
  String get drvMileageAtRefueling;

  /// No description provided for @drvSubmitForApproval.
  ///
  /// In en, this message translates to:
  /// **'Submit for approval'**
  String get drvSubmitForApproval;

  /// No description provided for @drvHistoryLabel.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get drvHistoryLabel;

  /// No description provided for @drvFuelHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Fuel history'**
  String get drvFuelHistoryTitle;

  /// No description provided for @drvNoFuelRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No fuel records yet'**
  String get drvNoFuelRecordsYet;

  /// No description provided for @drvFuelSubmittedForApproval.
  ///
  /// In en, this message translates to:
  /// **'Fuel record submitted for approval'**
  String get drvFuelSubmittedForApproval;

  /// No description provided for @drvIncidentPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report accidents, breakdowns, delays & safety issues'**
  String get drvIncidentPageSubtitle;

  /// No description provided for @drvNewReportTitle.
  ///
  /// In en, this message translates to:
  /// **'New report'**
  String get drvNewReportTitle;

  /// No description provided for @drvIncidentType.
  ///
  /// In en, this message translates to:
  /// **'Incident type'**
  String get drvIncidentType;

  /// No description provided for @drvIncidentAccident.
  ///
  /// In en, this message translates to:
  /// **'Accident'**
  String get drvIncidentAccident;

  /// No description provided for @drvIncidentBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get drvIncidentBreakdown;

  /// No description provided for @drvIncidentDelay.
  ///
  /// In en, this message translates to:
  /// **'Delay'**
  String get drvIncidentDelay;

  /// No description provided for @drvIncidentStudentSafety.
  ///
  /// In en, this message translates to:
  /// **'Student safety issue'**
  String get drvIncidentStudentSafety;

  /// No description provided for @drvLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get drvLocationLabel;

  /// No description provided for @drvSubmitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get drvSubmitReport;

  /// No description provided for @drvIncidentHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Incident history'**
  String get drvIncidentHistoryTitle;

  /// No description provided for @drvNoIncidentsReported.
  ///
  /// In en, this message translates to:
  /// **'No incidents reported'**
  String get drvNoIncidentsReported;

  /// No description provided for @drvIncidentReported.
  ///
  /// In en, this message translates to:
  /// **'Incident reported to head driver'**
  String get drvIncidentReported;

  /// No description provided for @drvMaintenancePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report vehicle problems for review'**
  String get drvMaintenancePageSubtitle;

  /// No description provided for @drvNewRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get drvNewRequestTitle;

  /// No description provided for @drvIssueType.
  ///
  /// In en, this message translates to:
  /// **'Issue type'**
  String get drvIssueType;

  /// No description provided for @drvIssueBrakes.
  ///
  /// In en, this message translates to:
  /// **'Brake issues'**
  String get drvIssueBrakes;

  /// No description provided for @drvIssueTires.
  ///
  /// In en, this message translates to:
  /// **'Tire damage'**
  String get drvIssueTires;

  /// No description provided for @drvIssueEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine warning'**
  String get drvIssueEngine;

  /// No description provided for @drvIssueElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical fault'**
  String get drvIssueElectrical;

  /// No description provided for @drvCreateTicket.
  ///
  /// In en, this message translates to:
  /// **'Create ticket'**
  String get drvCreateTicket;

  /// No description provided for @drvRequestHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Request history'**
  String get drvRequestHistoryTitle;

  /// No description provided for @drvNoMaintenanceRequests.
  ///
  /// In en, this message translates to:
  /// **'No maintenance requests'**
  String get drvNoMaintenanceRequests;

  /// No description provided for @drvMaintenanceRequestCreated.
  ///
  /// In en, this message translates to:
  /// **'Maintenance request created'**
  String get drvMaintenanceRequestCreated;

  /// No description provided for @drvMessagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notices from head driver, administration & transport office'**
  String get drvMessagesSubtitle;

  /// No description provided for @drvCouldNotLoadMessages.
  ///
  /// In en, this message translates to:
  /// **'Could not load messages'**
  String get drvCouldNotLoadMessages;

  /// No description provided for @drvNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages'**
  String get drvNoMessages;

  /// No description provided for @drvCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up.'**
  String get drvCaughtUp;

  /// No description provided for @drvNotificationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} notifications'**
  String drvNotificationsCount(int count);

  /// No description provided for @drvReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Trip, fuel, incident & vehicle usage history'**
  String get drvReportsSubtitle;

  /// No description provided for @drvCouldNotLoadReports.
  ///
  /// In en, this message translates to:
  /// **'Could not load reports'**
  String get drvCouldNotLoadReports;

  /// No description provided for @drvTripHistory.
  ///
  /// In en, this message translates to:
  /// **'Trip history ({count})'**
  String drvTripHistory(int count);

  /// No description provided for @drvNoTripsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No trips recorded'**
  String get drvNoTripsRecorded;

  /// No description provided for @drvFuelHistory.
  ///
  /// In en, this message translates to:
  /// **'Fuel history ({count})'**
  String drvFuelHistory(int count);

  /// No description provided for @drvNoFuelRecords.
  ///
  /// In en, this message translates to:
  /// **'No fuel records'**
  String get drvNoFuelRecords;

  /// No description provided for @drvIncidentHistory.
  ///
  /// In en, this message translates to:
  /// **'Incident history ({count})'**
  String drvIncidentHistory(int count);

  /// No description provided for @drvNoIncidents.
  ///
  /// In en, this message translates to:
  /// **'No incidents'**
  String get drvNoIncidents;

  /// No description provided for @hdLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading transport overview…'**
  String get hdLoadingOverview;

  /// No description provided for @hdCommandCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transport supervisor command centre'**
  String get hdCommandCenterSubtitle;

  /// No description provided for @hdWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Oversee fleet, routes, drivers, fuel, and student transport safety.'**
  String get hdWelcomeMessage;

  /// No description provided for @hdTransportOverview.
  ///
  /// In en, this message translates to:
  /// **'Transport overview'**
  String get hdTransportOverview;

  /// No description provided for @hdKpiTotalVehicles.
  ///
  /// In en, this message translates to:
  /// **'Total vehicles'**
  String get hdKpiTotalVehicles;

  /// No description provided for @hdKpiActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get hdKpiActive;

  /// No description provided for @hdKpiMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get hdKpiMaintenance;

  /// No description provided for @hdKpiDrivers.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get hdKpiDrivers;

  /// No description provided for @hdKpiActiveRoutes.
  ///
  /// In en, this message translates to:
  /// **'Active routes'**
  String get hdKpiActiveRoutes;

  /// No description provided for @hdDailyOperations.
  ///
  /// In en, this message translates to:
  /// **'Daily operations'**
  String get hdDailyOperations;

  /// No description provided for @hdKpiScheduledToday.
  ///
  /// In en, this message translates to:
  /// **'Scheduled today'**
  String get hdKpiScheduledToday;

  /// No description provided for @hdKpiDriversAssigned.
  ///
  /// In en, this message translates to:
  /// **'Drivers assigned'**
  String get hdKpiDriversAssigned;

  /// No description provided for @hdKpiTransportUsers.
  ///
  /// In en, this message translates to:
  /// **'Transport users'**
  String get hdKpiTransportUsers;

  /// No description provided for @hdKpiRouteCompletion.
  ///
  /// In en, this message translates to:
  /// **'Route completion'**
  String get hdKpiRouteCompletion;

  /// No description provided for @hdTransportAdmissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transport admissions'**
  String get hdTransportAdmissionsTitle;

  /// No description provided for @hdTransportAdmissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Academically approved day scholars awaiting bus & route'**
  String get hdTransportAdmissionsSubtitle;

  /// No description provided for @hdDailyWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Daily workflow'**
  String get hdDailyWorkflow;

  /// No description provided for @hdWorkflowPendingAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Review pending transport admissions'**
  String get hdWorkflowPendingAdmissions;

  /// No description provided for @hdWorkflowVehicleReadiness.
  ///
  /// In en, this message translates to:
  /// **'Verify vehicle readiness'**
  String get hdWorkflowVehicleReadiness;

  /// No description provided for @hdWorkflowAssignDrivers.
  ///
  /// In en, this message translates to:
  /// **'Assign drivers & vehicles'**
  String get hdWorkflowAssignDrivers;

  /// No description provided for @hdWorkflowMonitorRoutes.
  ///
  /// In en, this message translates to:
  /// **'Monitor route operations'**
  String get hdWorkflowMonitorRoutes;

  /// No description provided for @hdWorkflowRecordIncidents.
  ///
  /// In en, this message translates to:
  /// **'Record incidents & delays'**
  String get hdWorkflowRecordIncidents;

  /// No description provided for @hdModVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle management'**
  String get hdModVehiclesTitle;

  /// No description provided for @hdModVehiclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet status, capacity & licenses'**
  String get hdModVehiclesSubtitle;

  /// No description provided for @hdModMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance tracking'**
  String get hdModMaintenanceTitle;

  /// No description provided for @hdModMaintenanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Service history & preventive schedules'**
  String get hdModMaintenanceSubtitle;

  /// No description provided for @hdModDriversTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver management'**
  String get hdModDriversTitle;

  /// No description provided for @hdModDriversSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Records, assignments & license monitoring'**
  String get hdModDriversSubtitle;

  /// No description provided for @hdModRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Route management'**
  String get hdModRoutesTitle;

  /// No description provided for @hdModRoutesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup/drop-off, capacity & assignments'**
  String get hdModRoutesSubtitle;

  /// No description provided for @hdModStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Student transport'**
  String get hdModStudentsTitle;

  /// No description provided for @hdModStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Route assignments & passenger lists'**
  String get hdModStudentsSubtitle;

  /// No description provided for @hdModTripsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily operations'**
  String get hdModTripsTitle;

  /// No description provided for @hdModTripsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Trips, delays & attendance verification'**
  String get hdModTripsSubtitle;

  /// No description provided for @hdModFuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Fuel management'**
  String get hdModFuelTitle;

  /// No description provided for @hdModFuelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Purchases, consumption & efficiency'**
  String get hdModFuelSubtitle;

  /// No description provided for @hdModIncidentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incident management'**
  String get hdModIncidentsTitle;

  /// No description provided for @hdModIncidentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accidents, breakdowns & delays'**
  String get hdModIncidentsSubtitle;

  /// No description provided for @hdModComplianceTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety compliance'**
  String get hdModComplianceTitle;

  /// No description provided for @hdModComplianceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Insurance, licenses & inspections'**
  String get hdModComplianceSubtitle;

  /// No description provided for @hdModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transport reports'**
  String get hdModReportsTitle;

  /// No description provided for @hdModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Utilization, fuel & route performance'**
  String get hdModReportsSubtitle;

  /// No description provided for @hdModCommunicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get hdModCommunicationTitle;

  /// No description provided for @hdModCommunicationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify drivers, parents & admin'**
  String get hdModCommunicationSubtitle;

  /// No description provided for @hdModPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending admissions'**
  String get hdModPendingTitle;

  /// No description provided for @hdModPendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept day scholars & assign bus & route'**
  String get hdModPendingSubtitle;

  /// No description provided for @hdVehiclesPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plate, type, capacity, model, year & status'**
  String get hdVehiclesPageSubtitle;

  /// No description provided for @hdVehicleListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{type} · {capacity} seats · {year}\nInsurance: {insurance} · License: {license}'**
  String hdVehicleListSubtitle(String type, String capacity, String year,
      String insurance, String license);

  /// No description provided for @hdMaintenancePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Preventive, breakdown & inspection history'**
  String get hdMaintenancePageSubtitle;

  /// No description provided for @hdRecordService.
  ///
  /// In en, this message translates to:
  /// **'Record service'**
  String get hdRecordService;

  /// No description provided for @hdNoMaintenanceRecords.
  ///
  /// In en, this message translates to:
  /// **'No maintenance records'**
  String get hdNoMaintenanceRecords;

  /// No description provided for @hdNoMaintenanceMessage.
  ///
  /// In en, this message translates to:
  /// **'Record preventive or breakdown service.'**
  String get hdNoMaintenanceMessage;

  /// No description provided for @hdRecordMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Record maintenance'**
  String get hdRecordMaintenanceTitle;

  /// No description provided for @hdVehiclePlateLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle plate'**
  String get hdVehiclePlateLabel;

  /// No description provided for @hdServiceTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Service type'**
  String get hdServiceTypeLabel;

  /// No description provided for @hdServicePreventive.
  ///
  /// In en, this message translates to:
  /// **'Preventive'**
  String get hdServicePreventive;

  /// No description provided for @hdServiceBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown repair'**
  String get hdServiceBreakdown;

  /// No description provided for @hdServiceInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get hdServiceInspection;

  /// No description provided for @hdRepairDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Repair details'**
  String get hdRepairDetailsLabel;

  /// No description provided for @hdDriversPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'License, contact, assignments & attendance'**
  String get hdDriversPageSubtitle;

  /// No description provided for @hdDriverLicenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Driving license'**
  String get hdDriverLicenseLabel;

  /// No description provided for @hdDriverLicenseMissing.
  ///
  /// In en, this message translates to:
  /// **'No license on file'**
  String get hdDriverLicenseMissing;

  /// No description provided for @hdDriverLicenseFormatOk.
  ///
  /// In en, this message translates to:
  /// **'Valid format'**
  String get hdDriverLicenseFormatOk;

  /// No description provided for @hdDriverLicenseFormatBad.
  ///
  /// In en, this message translates to:
  /// **'Invalid format'**
  String get hdDriverLicenseFormatBad;

  /// No description provided for @hdDriverLicenseUpdateHint.
  ///
  /// In en, this message translates to:
  /// **'Update the driving license in HR employee profile using DL/TZ/ followed by 8 or 9 digits.'**
  String get hdDriverLicenseUpdateHint;

  /// No description provided for @hdDriverExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String hdDriverExpiresOn(String date);

  /// No description provided for @hdDriverListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{employeeNumber} · License {licenseNumber}\nExpires {expiry} · {phone}'**
  String hdDriverListSubtitle(
      String employeeNumber, String licenseNumber, String expiry, String phone);

  /// No description provided for @hdAssignDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign {name}'**
  String hdAssignDriverTitle(String name);

  /// No description provided for @hdVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get hdVehicleLabel;

  /// No description provided for @hdAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get hdAssign;

  /// No description provided for @hdDriverAssignedSnack.
  ///
  /// In en, this message translates to:
  /// **'Driver assigned to vehicle'**
  String get hdDriverAssignedSnack;

  /// No description provided for @hdRoutesPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup, drop-off, capacity & occupancy'**
  String get hdRoutesPageSubtitle;

  /// No description provided for @hdPickupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickups: {locations}'**
  String hdPickupsLabel(String locations);

  /// No description provided for @hdRouteDetail.
  ///
  /// In en, this message translates to:
  /// **'Drop-off: {dropOff}\n{distance} km · {minutes} min · Occupancy {rate}%'**
  String hdRouteDetail(
      String dropOff, String distance, String minutes, String rate);

  /// No description provided for @hdPassengers.
  ///
  /// In en, this message translates to:
  /// **'Passengers'**
  String get hdPassengers;

  /// No description provided for @hdStudentsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Route assignments, pickup/drop-off & passenger lists'**
  String get hdStudentsPageSubtitle;

  /// No description provided for @hdPassengerList.
  ///
  /// In en, this message translates to:
  /// **'Passenger list'**
  String get hdPassengerList;

  /// No description provided for @hdStudentRouteDetail.
  ///
  /// In en, this message translates to:
  /// **'Pickup: {pickup} → {dropOff}'**
  String hdStudentRouteDetail(String pickup, String dropOff);

  /// No description provided for @hdRoutePassengerLists.
  ///
  /// In en, this message translates to:
  /// **'Route passenger lists'**
  String get hdRoutePassengerLists;

  /// No description provided for @hdClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get hdClose;

  /// No description provided for @hdUnknownRoute.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get hdUnknownRoute;

  /// No description provided for @hdTripsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Trips, delays, attendance verification'**
  String get hdTripsPageSubtitle;

  /// No description provided for @hdRecordDelay.
  ///
  /// In en, this message translates to:
  /// **'Record delay'**
  String get hdRecordDelay;

  /// No description provided for @hdTripSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{plate} · {driver}\nDep {departure} · Arr {arrival}{delay}\nStudents picked up & dropped off verified'**
  String hdTripSubtitle(String plate, String driver, String departure,
      String arrival, String delay);

  /// No description provided for @hdTripDelaySuffix.
  ///
  /// In en, this message translates to:
  /// **' · Delay {minutes} min'**
  String hdTripDelaySuffix(String minutes);

  /// No description provided for @hdTripDelayRecorded.
  ///
  /// In en, this message translates to:
  /// **'Trip delay recorded'**
  String get hdTripDelayRecorded;

  /// No description provided for @hdTripAttendanceVerified.
  ///
  /// In en, this message translates to:
  /// **'Students picked up & dropped off verified'**
  String get hdTripAttendanceVerified;

  /// No description provided for @hdFuelPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Purchases, consumption & vehicle efficiency'**
  String get hdFuelPageSubtitle;

  /// No description provided for @hdRecordPurchase.
  ///
  /// In en, this message translates to:
  /// **'Record purchase'**
  String get hdRecordPurchase;

  /// No description provided for @hdFuelRecordDetail.
  ///
  /// In en, this message translates to:
  /// **'{litres} L · TZS {cost} · Mileage {mileage} km'**
  String hdFuelRecordDetail(String litres, String cost, String mileage);

  /// No description provided for @hdFuelRecordSaved.
  ///
  /// In en, this message translates to:
  /// **'Fuel record saved'**
  String get hdFuelRecordSaved;

  /// No description provided for @hdIncidentsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accidents, breakdowns, delays & student incidents'**
  String get hdIncidentsPageSubtitle;

  /// No description provided for @hdRecordIncident.
  ///
  /// In en, this message translates to:
  /// **'Record incident'**
  String get hdRecordIncident;

  /// No description provided for @hdIncidentDetail.
  ///
  /// In en, this message translates to:
  /// **'{date} {time} · {driver}\n{description}\nAction: {action}'**
  String hdIncidentDetail(String date, String time, String driver,
      String description, String action);

  /// No description provided for @hdCompliancePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Insurance, road license & driver license monitoring'**
  String get hdCompliancePageSubtitle;

  /// No description provided for @hdComplianceStatus.
  ///
  /// In en, this message translates to:
  /// **'Compliance status'**
  String get hdComplianceStatus;

  /// No description provided for @hdInspectionsDue.
  ///
  /// In en, this message translates to:
  /// **'Inspections due'**
  String get hdInspectionsDue;

  /// No description provided for @hdInsuranceExpiring.
  ///
  /// In en, this message translates to:
  /// **'Insurance expiring'**
  String get hdInsuranceExpiring;

  /// No description provided for @hdRoadLicenseExpiring.
  ///
  /// In en, this message translates to:
  /// **'Road license expiring'**
  String get hdRoadLicenseExpiring;

  /// No description provided for @hdDriverLicenseExpiring.
  ///
  /// In en, this message translates to:
  /// **'Driver license expiring'**
  String get hdDriverLicenseExpiring;

  /// No description provided for @hdReportsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Utilization, fuel, routes & enrollment'**
  String get hdReportsPageSubtitle;

  /// No description provided for @hdVehicleReports.
  ///
  /// In en, this message translates to:
  /// **'Vehicle reports'**
  String get hdVehicleReports;

  /// No description provided for @hdUtilization.
  ///
  /// In en, this message translates to:
  /// **'Utilization'**
  String get hdUtilization;

  /// No description provided for @hdUtilizationValue.
  ///
  /// In en, this message translates to:
  /// **'Active {active} of {total}'**
  String hdUtilizationValue(String active, String total);

  /// No description provided for @hdMaintenanceRecords.
  ///
  /// In en, this message translates to:
  /// **'Maintenance records'**
  String get hdMaintenanceRecords;

  /// No description provided for @hdFuelCostTzs.
  ///
  /// In en, this message translates to:
  /// **'Fuel cost (TZS)'**
  String get hdFuelCostTzs;

  /// No description provided for @hdDriverReports.
  ///
  /// In en, this message translates to:
  /// **'Driver reports'**
  String get hdDriverReports;

  /// No description provided for @hdActiveDrivers.
  ///
  /// In en, this message translates to:
  /// **'Active drivers'**
  String get hdActiveDrivers;

  /// No description provided for @hdLicenseExpiry.
  ///
  /// In en, this message translates to:
  /// **'License expiry: {name} — {expiry}'**
  String hdLicenseExpiry(String name, String expiry);

  /// No description provided for @hdRouteReports.
  ///
  /// In en, this message translates to:
  /// **'Route reports'**
  String get hdRouteReports;

  /// No description provided for @hdOccupancyRate.
  ///
  /// In en, this message translates to:
  /// **'{rate}% occupancy'**
  String hdOccupancyRate(String rate);

  /// No description provided for @hdStudentTransportSection.
  ///
  /// In en, this message translates to:
  /// **'Student transport'**
  String get hdStudentTransportSection;

  /// No description provided for @hdTransportEnrollment.
  ///
  /// In en, this message translates to:
  /// **'{count} students enrolled · {routes} route assignments'**
  String hdTransportEnrollment(String count, String routes);

  /// No description provided for @hdCommunicationPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify drivers, parents & administration'**
  String get hdCommunicationPageSubtitle;

  /// No description provided for @hdRouteDelayAlert.
  ///
  /// In en, this message translates to:
  /// **'Route delay alert'**
  String get hdRouteDelayAlert;

  /// No description provided for @hdRouteDelayAlertSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMS to parents on Ubungo Route'**
  String get hdRouteDelayAlertSubtitle;

  /// No description provided for @hdBreakdownNotice.
  ///
  /// In en, this message translates to:
  /// **'Vehicle breakdown notice'**
  String get hdBreakdownNotice;

  /// No description provided for @hdBreakdownNoticeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Email to administration'**
  String get hdBreakdownNoticeSubtitle;

  /// No description provided for @hdDriverAssignmentNotice.
  ///
  /// In en, this message translates to:
  /// **'Driver assignment'**
  String get hdDriverAssignmentNotice;

  /// No description provided for @hdDriverAssignmentNoticeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App notification to drivers'**
  String get hdDriverAssignmentNoticeSubtitle;

  /// No description provided for @hdNoticeSentVia.
  ///
  /// In en, this message translates to:
  /// **'Notice sent via {channel}'**
  String hdNoticeSentVia(String channel);

  /// No description provided for @hdMaintenanceListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{date} · {mileage} km\n{details}\nTZS {cost} · {provider}'**
  String hdMaintenanceListSubtitle(String date, String mileage, String details,
      String cost, String provider);

  /// No description provided for @hdPassengerListItem.
  ///
  /// In en, this message translates to:
  /// **'• {name} — {pickup}'**
  String hdPassengerListItem(String name, String pickup);

  /// No description provided for @hbModulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Head matron / patron modules'**
  String get hbModulesTitle;

  /// No description provided for @hbHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hostel management, welfare, attendance & student care'**
  String get hbHubSubtitle;

  /// No description provided for @hbHubSubtitleShort.
  ///
  /// In en, this message translates to:
  /// **'Hostel welfare, attendance, leave & student care'**
  String get hbHubSubtitleShort;

  /// No description provided for @hbHeadRole.
  ///
  /// In en, this message translates to:
  /// **'Head Matron / Patron'**
  String get hbHeadRole;

  /// No description provided for @hbLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading hostel overview…'**
  String get hbLoadingOverview;

  /// No description provided for @hbDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hostel welfare & boarding operations'**
  String get hbDashboardSubtitle;

  /// No description provided for @hbDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Matron'**
  String get hbDefaultName;

  /// No description provided for @hbWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Manage hostel welfare, attendance, leave, discipline, and parent communication.'**
  String get hbWelcomeMessage;

  /// No description provided for @hbHostelSummary.
  ///
  /// In en, this message translates to:
  /// **'Hostel summary'**
  String get hbHostelSummary;

  /// No description provided for @hbKpiBoardingStudents.
  ///
  /// In en, this message translates to:
  /// **'Boarding students'**
  String get hbKpiBoardingStudents;

  /// No description provided for @hbKpiHostels.
  ///
  /// In en, this message translates to:
  /// **'Hostels'**
  String get hbKpiHostels;

  /// No description provided for @hbKpiOccupiedBeds.
  ///
  /// In en, this message translates to:
  /// **'Occupied beds'**
  String get hbKpiOccupiedBeds;

  /// No description provided for @hbKpiAvailableBeds.
  ///
  /// In en, this message translates to:
  /// **'Available beds'**
  String get hbKpiAvailableBeds;

  /// No description provided for @hbKpiUtilization.
  ///
  /// In en, this message translates to:
  /// **'Utilization'**
  String get hbKpiUtilization;

  /// No description provided for @hbWelfareDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Welfare & discipline'**
  String get hbWelfareDiscipline;

  /// No description provided for @hbKpiSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get hbKpiSick;

  /// No description provided for @hbKpiIsolation.
  ///
  /// In en, this message translates to:
  /// **'Isolation'**
  String get hbKpiIsolation;

  /// No description provided for @hbKpiCounseling.
  ///
  /// In en, this message translates to:
  /// **'Counseling'**
  String get hbKpiCounseling;

  /// No description provided for @hbKpiSpecialNeeds.
  ///
  /// In en, this message translates to:
  /// **'Special needs'**
  String get hbKpiSpecialNeeds;

  /// No description provided for @hbKpiDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get hbKpiDiscipline;

  /// No description provided for @hbKpiWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get hbKpiWarnings;

  /// No description provided for @hbBoardingAdmissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding admissions'**
  String get hbBoardingAdmissionsTitle;

  /// No description provided for @hbBoardingAdmissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Academically approved boarders awaiting dormitory'**
  String get hbBoardingAdmissionsSubtitle;

  /// No description provided for @hbWorkflowPendingAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Review pending boarding admissions'**
  String get hbWorkflowPendingAdmissions;

  /// No description provided for @hbWorkflowMorningRollCall.
  ///
  /// In en, this message translates to:
  /// **'Conduct morning roll call'**
  String get hbWorkflowMorningRollCall;

  /// No description provided for @hbWorkflowReviewLeave.
  ///
  /// In en, this message translates to:
  /// **'Review leave requests'**
  String get hbWorkflowReviewLeave;

  /// No description provided for @hbWorkflowMonitorHealth.
  ///
  /// In en, this message translates to:
  /// **'Monitor sick bay & welfare'**
  String get hbWorkflowMonitorHealth;

  /// No description provided for @hbWorkflowApproveVisitors.
  ///
  /// In en, this message translates to:
  /// **'Approve visitor requests'**
  String get hbWorkflowApproveVisitors;

  /// No description provided for @hbModHostelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hostel management'**
  String get hbModHostelsTitle;

  /// No description provided for @hbModHostelsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Blocks, floors, rooms & bed spaces'**
  String get hbModHostelsSubtitle;

  /// No description provided for @hbModAllocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Room allocation'**
  String get hbModAllocationsTitle;

  /// No description provided for @hbModAllocationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assign hostel, room & bed number'**
  String get hbModAllocationsSubtitle;

  /// No description provided for @hbModTransfersTitle.
  ///
  /// In en, this message translates to:
  /// **'Room transfers'**
  String get hbModTransfersTitle;

  /// No description provided for @hbModTransfersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer students & maintain history'**
  String get hbModTransfersSubtitle;

  /// No description provided for @hbModStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding students'**
  String get hbModStudentsTitle;

  /// No description provided for @hbModStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profiles, contacts & medical info'**
  String get hbModStudentsSubtitle;

  /// No description provided for @hbModCheckInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-in / check-out'**
  String get hbModCheckInTitle;

  /// No description provided for @hbModCheckInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Term arrival, departure & return'**
  String get hbModCheckInSubtitle;

  /// No description provided for @hbModAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Hostel attendance'**
  String get hbModAttendanceTitle;

  /// No description provided for @hbModAttendanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Morning, evening & night roll call'**
  String get hbModAttendanceSubtitle;

  /// No description provided for @hbModLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave management'**
  String get hbModLeaveTitle;

  /// No description provided for @hbModLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approve weekend, medical & emergency leave'**
  String get hbModLeaveSubtitle;

  /// No description provided for @hbModWelfareTitle.
  ///
  /// In en, this message translates to:
  /// **'Welfare records'**
  String get hbModWelfareTitle;

  /// No description provided for @hbModWelfareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Counseling, complaints & follow-ups'**
  String get hbModWelfareSubtitle;

  /// No description provided for @hbModHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Health monitoring'**
  String get hbModHealthTitle;

  /// No description provided for @hbModHealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sick bay, alerts & chronic conditions'**
  String get hbModHealthSubtitle;

  /// No description provided for @hbModDisciplineTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get hbModDisciplineTitle;

  /// No description provided for @hbModDisciplineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Incidents, warnings & follow-up'**
  String get hbModDisciplineSubtitle;

  /// No description provided for @hbModVisitorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitor management'**
  String get hbModVisitorsTitle;

  /// No description provided for @hbModVisitorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register & approve parent visits'**
  String get hbModVisitorsSubtitle;

  /// No description provided for @hbModMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Hostel maintenance'**
  String get hbModMaintenanceTitle;

  /// No description provided for @hbModMaintenanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report & track facility issues'**
  String get hbModMaintenanceSubtitle;

  /// No description provided for @hbModLostFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Lost & found'**
  String get hbModLostFoundTitle;

  /// No description provided for @hbModLostFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lost, found & returned items'**
  String get hbModLostFoundSubtitle;

  /// No description provided for @hbModCommunicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get hbModCommunicationTitle;

  /// No description provided for @hbModCommunicationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify parents, students & staff'**
  String get hbModCommunicationSubtitle;

  /// No description provided for @hbModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hostel reports'**
  String get hbModReportsTitle;

  /// No description provided for @hbModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Occupancy, attendance & welfare analytics'**
  String get hbModReportsSubtitle;

  /// No description provided for @hbModPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending admissions'**
  String get hbModPendingTitle;

  /// No description provided for @hbModPendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept boarding students & assign dormitory'**
  String get hbModPendingSubtitle;

  /// No description provided for @hbHostelsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hostel blocks, rooms, capacity & utilization'**
  String get hbHostelsPageSubtitle;

  /// No description provided for @hbCouldNotLoadHostels.
  ///
  /// In en, this message translates to:
  /// **'Could not load hostels'**
  String get hbCouldNotLoadHostels;

  /// No description provided for @brdHostelFallback.
  ///
  /// In en, this message translates to:
  /// **'Hostel'**
  String get brdHostelFallback;

  /// No description provided for @brdGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get brdGender;

  /// No description provided for @brdRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get brdRooms;

  /// No description provided for @brdCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get brdCapacity;

  /// No description provided for @brdCapacityBeds.
  ///
  /// In en, this message translates to:
  /// **'{count} beds'**
  String brdCapacityBeds(String count);

  /// No description provided for @brdOccupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get brdOccupied;

  /// No description provided for @brdAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get brdAvailable;

  /// No description provided for @brdUtilization.
  ///
  /// In en, this message translates to:
  /// **'Utilization'**
  String get brdUtilization;

  /// No description provided for @brdBlocks.
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get brdBlocks;

  /// No description provided for @brdNewAllocation.
  ///
  /// In en, this message translates to:
  /// **'New allocation'**
  String get brdNewAllocation;

  /// No description provided for @brdHostelLabel.
  ///
  /// In en, this message translates to:
  /// **'Hostel'**
  String get brdHostelLabel;

  /// No description provided for @brdRoomNumber.
  ///
  /// In en, this message translates to:
  /// **'Room number'**
  String get brdRoomNumber;

  /// No description provided for @brdBedNumber.
  ///
  /// In en, this message translates to:
  /// **'Bed number'**
  String get brdBedNumber;

  /// No description provided for @brdAssignBed.
  ///
  /// In en, this message translates to:
  /// **'Assign bed'**
  String get brdAssignBed;

  /// No description provided for @brdBedAssigned.
  ///
  /// In en, this message translates to:
  /// **'Bed assigned'**
  String get brdBedAssigned;

  /// No description provided for @brdCurrentAllocations.
  ///
  /// In en, this message translates to:
  /// **'Current allocations ({count})'**
  String brdCurrentAllocations(int count);

  /// No description provided for @brdAllocationDetail.
  ///
  /// In en, this message translates to:
  /// **'{hostel} · Room {room} · Bed {bed}'**
  String brdAllocationDetail(String hostel, String room, String bed);

  /// No description provided for @hbTransfersPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer history between rooms and hostels'**
  String get hbTransfersPageSubtitle;

  /// No description provided for @brdCouldNotLoadTransfers.
  ///
  /// In en, this message translates to:
  /// **'Could not load transfers'**
  String get brdCouldNotLoadTransfers;

  /// No description provided for @brdCountTransfers.
  ///
  /// In en, this message translates to:
  /// **'{count} transfer(s)'**
  String brdCountTransfers(int count);

  /// No description provided for @brdTransferDetail.
  ///
  /// In en, this message translates to:
  /// **'{fromRoom} → {toRoom} · {date}\n{reason}'**
  String brdTransferDetail(
      String fromRoom, String toRoom, String date, String reason);

  /// No description provided for @hbStudentsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profiles, parent contacts & medical information'**
  String get hbStudentsPageSubtitle;

  /// No description provided for @brdCouldNotLoadStudents.
  ///
  /// In en, this message translates to:
  /// **'Could not load students'**
  String get brdCouldNotLoadStudents;

  /// No description provided for @brdCountBoardingStudents.
  ///
  /// In en, this message translates to:
  /// **'{count} boarding student(s)'**
  String brdCountBoardingStudents(int count);

  /// No description provided for @brdStudentProfileLine.
  ///
  /// In en, this message translates to:
  /// **'{name} · {classLabel}'**
  String brdStudentProfileLine(String name, String classLabel);

  /// No description provided for @brdStudentProfileDetail.
  ///
  /// In en, this message translates to:
  /// **'{hostel} · {room} · Bed {bed}\nParent: {parent}\nMedical: {medical} · Allergies: {allergies}'**
  String brdStudentProfileDetail(String hostel, String room, String bed,
      String parent, String medical, String allergies);

  /// No description provided for @hbCheckInPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Term arrival, midterm break & end of term records'**
  String get hbCheckInPageSubtitle;

  /// No description provided for @brdCouldNotLoadRecords.
  ///
  /// In en, this message translates to:
  /// **'Could not load records'**
  String get brdCouldNotLoadRecords;

  /// No description provided for @brdCountRecords.
  ///
  /// In en, this message translates to:
  /// **'{count} record(s)'**
  String brdCountRecords(int count);

  /// No description provided for @brdCheckInDetail.
  ///
  /// In en, this message translates to:
  /// **'Arrival: {arrival} · Departure: {departure} · Return: {returnDate} · {status}'**
  String brdCheckInDetail(
      String arrival, String departure, String returnDate, String status);

  /// No description provided for @hbAttendancePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily roll call — morning, evening & night'**
  String get hbAttendancePageSubtitle;

  /// No description provided for @brdRecordAttendance.
  ///
  /// In en, this message translates to:
  /// **'Record attendance'**
  String get brdRecordAttendance;

  /// No description provided for @brdSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get brdSession;

  /// No description provided for @brdMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get brdMorning;

  /// No description provided for @brdEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get brdEvening;

  /// No description provided for @brdNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get brdNight;

  /// No description provided for @brdStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get brdStatus;

  /// No description provided for @brdPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get brdPresent;

  /// No description provided for @brdAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get brdAbsent;

  /// No description provided for @brdSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get brdSick;

  /// No description provided for @brdAuthorizedLeave.
  ///
  /// In en, this message translates to:
  /// **'Authorized leave'**
  String get brdAuthorizedLeave;

  /// No description provided for @brdLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get brdLeave;

  /// No description provided for @brdMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get brdMissing;

  /// No description provided for @brdAttendanceRecorded.
  ///
  /// In en, this message translates to:
  /// **'Attendance recorded'**
  String get brdAttendanceRecorded;

  /// No description provided for @brdTodayRollCall.
  ///
  /// In en, this message translates to:
  /// **'Today\'s roll call ({count})'**
  String brdTodayRollCall(int count);

  /// No description provided for @hbLeavePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approve or reject leave requests'**
  String get hbLeavePageSubtitle;

  /// No description provided for @brdCouldNotLoadLeave.
  ///
  /// In en, this message translates to:
  /// **'Could not load leave requests'**
  String get brdCouldNotLoadLeave;

  /// No description provided for @brdCountRequests.
  ///
  /// In en, this message translates to:
  /// **'{count} request(s)'**
  String brdCountRequests(int count);

  /// No description provided for @brdLeaveDetail.
  ///
  /// In en, this message translates to:
  /// **'{reason} · {destination}\n{departure} → {returnTime} · {status}'**
  String brdLeaveDetail(String reason, String destination, String departure,
      String returnTime, String status);

  /// No description provided for @hbWelfarePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Counseling, complaints & follow-up actions'**
  String get hbWelfarePageSubtitle;

  /// No description provided for @brdCouldNotLoadWelfare.
  ///
  /// In en, this message translates to:
  /// **'Could not load welfare records'**
  String get brdCouldNotLoadWelfare;

  /// No description provided for @brdWelfareDetail.
  ///
  /// In en, this message translates to:
  /// **'{description}\nFollow-up: {followUp} · {status}'**
  String brdWelfareDetail(String description, String followUp, String status);

  /// No description provided for @hbHealthPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sick bay, medical alerts & chronic conditions'**
  String get hbHealthPageSubtitle;

  /// No description provided for @brdCouldNotLoadSickBay.
  ///
  /// In en, this message translates to:
  /// **'Could not load sick bay records'**
  String get brdCouldNotLoadSickBay;

  /// No description provided for @brdHealthDetail.
  ///
  /// In en, this message translates to:
  /// **'{date} · {treatment} · {referral}{chronic}'**
  String brdHealthDetail(
      String date, String treatment, String referral, String chronic);

  /// No description provided for @brdChronicSuffix.
  ///
  /// In en, this message translates to:
  /// **' · Chronic'**
  String get brdChronicSuffix;

  /// No description provided for @hbDisciplinePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline management'**
  String get hbDisciplinePageTitle;

  /// No description provided for @hbDisciplinePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hostel incidents, warnings & follow-up'**
  String get hbDisciplinePageSubtitle;

  /// No description provided for @brdCouldNotLoadDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Could not load discipline records'**
  String get brdCouldNotLoadDiscipline;

  /// No description provided for @brdCountCases.
  ///
  /// In en, this message translates to:
  /// **'{count} case(s)'**
  String brdCountCases(int count);

  /// No description provided for @brdDisciplineDetail.
  ///
  /// In en, this message translates to:
  /// **'{date} · {description}\nAction: {action} · {status}'**
  String brdDisciplineDetail(
      String date, String description, String action, String status);

  /// No description provided for @hbVisitorsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register and approve parent visits'**
  String get hbVisitorsPageSubtitle;

  /// No description provided for @brdCouldNotLoadVisitors.
  ///
  /// In en, this message translates to:
  /// **'Could not load visitors'**
  String get brdCouldNotLoadVisitors;

  /// No description provided for @brdCountVisitors.
  ///
  /// In en, this message translates to:
  /// **'{count} visitor(s)'**
  String brdCountVisitors(int count);

  /// No description provided for @brdVisiting.
  ///
  /// In en, this message translates to:
  /// **'Visiting {student} · {date} · {status}'**
  String brdVisiting(String student, String date, String status);

  /// No description provided for @hbMaintenancePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Facility issues and repair tracking'**
  String get hbMaintenancePageSubtitle;

  /// No description provided for @brdCouldNotLoadMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Could not load maintenance'**
  String get brdCouldNotLoadMaintenance;

  /// No description provided for @brdMaintenanceDetail.
  ///
  /// In en, this message translates to:
  /// **'{date} · {status}\n{description}'**
  String brdMaintenanceDetail(String date, String status, String description);

  /// No description provided for @hbLostFoundPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lost, found and returned items'**
  String get hbLostFoundPageSubtitle;

  /// No description provided for @brdCouldNotLoadItems.
  ///
  /// In en, this message translates to:
  /// **'Could not load items'**
  String get brdCouldNotLoadItems;

  /// No description provided for @brdCountItems.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s)'**
  String brdCountItems(int count);

  /// No description provided for @hbCommunicationPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welfare updates, medical alerts & leave notifications'**
  String get hbCommunicationPageSubtitle;

  /// No description provided for @brdSendNotice.
  ///
  /// In en, this message translates to:
  /// **'Send notice'**
  String get brdSendNotice;

  /// No description provided for @brdRecipients.
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get brdRecipients;

  /// No description provided for @brdParents.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get brdParents;

  /// No description provided for @brdStudentsRecipient.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get brdStudentsRecipient;

  /// No description provided for @brdAdministration.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get brdAdministration;

  /// No description provided for @brdSchoolNurse.
  ///
  /// In en, this message translates to:
  /// **'School nurse'**
  String get brdSchoolNurse;

  /// No description provided for @brdChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get brdChannel;

  /// No description provided for @brdSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get brdSms;

  /// No description provided for @brdEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get brdEmail;

  /// No description provided for @brdMobileApp.
  ///
  /// In en, this message translates to:
  /// **'Mobile app'**
  String get brdMobileApp;

  /// No description provided for @brdSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get brdSubject;

  /// No description provided for @brdNoticeSent.
  ///
  /// In en, this message translates to:
  /// **'Notice sent'**
  String get brdNoticeSent;

  /// No description provided for @hbReportsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Occupancy, attendance, welfare & discipline analytics'**
  String get hbReportsPageSubtitle;

  /// No description provided for @brdCouldNotLoadReports.
  ///
  /// In en, this message translates to:
  /// **'Could not load reports'**
  String get brdCouldNotLoadReports;

  /// No description provided for @brdOccupancyReport.
  ///
  /// In en, this message translates to:
  /// **'Occupancy report'**
  String get brdOccupancyReport;

  /// No description provided for @brdOccupancyDetail.
  ///
  /// In en, this message translates to:
  /// **'{occupied}/{capacity} beds · {percent}%'**
  String brdOccupancyDetail(String occupied, String capacity, String percent);

  /// No description provided for @brdAttendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Attendance summary'**
  String get brdAttendanceSummary;

  /// No description provided for @brdDailyRecords.
  ///
  /// In en, this message translates to:
  /// **'Daily records'**
  String get brdDailyRecords;

  /// No description provided for @brdMissingAlerts.
  ///
  /// In en, this message translates to:
  /// **'Missing alerts'**
  String get brdMissingAlerts;

  /// No description provided for @hbLeaveOpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding leave operations'**
  String get hbLeaveOpsTitle;

  /// No description provided for @hbLeaveOpsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare students after headmaster approval'**
  String get hbLeaveOpsSubtitle;

  /// No description provided for @hbCouldNotLoadLeaves.
  ///
  /// In en, this message translates to:
  /// **'Could not load leaves'**
  String get hbCouldNotLoadLeaves;

  /// No description provided for @hbNoApprovedLeaves.
  ///
  /// In en, this message translates to:
  /// **'No approved boarding leaves'**
  String get hbNoApprovedLeaves;

  /// No description provided for @hbNoApprovedLeavesMessage.
  ///
  /// In en, this message translates to:
  /// **'Approved requests appear here for hostel checkout.'**
  String get hbNoApprovedLeavesMessage;

  /// No description provided for @hbApprovedLeavesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} approved leave(s)'**
  String hbApprovedLeavesCount(int count);

  /// No description provided for @hbApprovedLeaveDetail.
  ///
  /// In en, this message translates to:
  /// **'{reason}\nDepart {departure} · Return {returnDate}\nGate pass: {gatePass}'**
  String hbApprovedLeaveDetail(
      String reason, String departure, String returnDate, String gatePass);

  /// No description provided for @bgHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily hostel supervision & student welfare'**
  String get bgHubSubtitle;

  /// No description provided for @bgHubSubtitleShort.
  ///
  /// In en, this message translates to:
  /// **'Daily hostel supervision for your assigned section'**
  String get bgHubSubtitleShort;

  /// No description provided for @bgGuardianModulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Matron / patron modules'**
  String get bgGuardianModulesTitle;

  /// No description provided for @bgHeadRole.
  ///
  /// In en, this message translates to:
  /// **'Matron / Patron'**
  String get bgHeadRole;

  /// No description provided for @bgLoadingAssignment.
  ///
  /// In en, this message translates to:
  /// **'Loading hostel assignment…'**
  String get bgLoadingAssignment;

  /// No description provided for @bgNoAssignment.
  ///
  /// In en, this message translates to:
  /// **'No assignment'**
  String get bgNoAssignment;

  /// No description provided for @bgAssignedHostel.
  ///
  /// In en, this message translates to:
  /// **'Assigned hostel'**
  String get bgAssignedHostel;

  /// No description provided for @bgAssignedHostelFallback.
  ///
  /// In en, this message translates to:
  /// **'Assigned hostel'**
  String get bgAssignedHostelFallback;

  /// No description provided for @bgWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Supervise {hostel} — welfare, attendance, and student safety.'**
  String bgWelcomeMessage(String hostel);

  /// No description provided for @bgTodaySummary.
  ///
  /// In en, this message translates to:
  /// **'Today\'s summary'**
  String get bgTodaySummary;

  /// No description provided for @bgKpiStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get bgKpiStudents;

  /// No description provided for @bgKpiVacant.
  ///
  /// In en, this message translates to:
  /// **'Vacant'**
  String get bgKpiVacant;

  /// No description provided for @bgKpiPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get bgKpiPresent;

  /// No description provided for @bgKpiOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get bgKpiOnLeave;

  /// No description provided for @bgWorkflowWelfare.
  ///
  /// In en, this message translates to:
  /// **'Record welfare concern'**
  String get bgWorkflowWelfare;

  /// No description provided for @bgWorkflowInspection.
  ///
  /// In en, this message translates to:
  /// **'Room inspection'**
  String get bgWorkflowInspection;

  /// No description provided for @bgWorkflowMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Report maintenance issue'**
  String get bgWorkflowMaintenance;

  /// No description provided for @bgModPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending bed assignments'**
  String get bgModPendingTitle;

  /// No description provided for @bgModPendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assign room & bed after head matron placement'**
  String get bgModPendingSubtitle;

  /// No description provided for @bgModStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned students'**
  String get bgModStudentsTitle;

  /// No description provided for @bgModStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Students under your hostel care'**
  String get bgModStudentsSubtitle;

  /// No description provided for @bgModAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Roll call'**
  String get bgModAttendanceTitle;

  /// No description provided for @bgModAttendanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Morning, evening & night attendance'**
  String get bgModAttendanceSubtitle;

  /// No description provided for @bgModWelfareTitle.
  ///
  /// In en, this message translates to:
  /// **'Welfare monitoring'**
  String get bgModWelfareTitle;

  /// No description provided for @bgModWelfareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complaints, concerns & referrals'**
  String get bgModWelfareSubtitle;

  /// No description provided for @bgModHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Health monitoring'**
  String get bgModHealthTitle;

  /// No description provided for @bgModHealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sick students & medical escalation'**
  String get bgModHealthSubtitle;

  /// No description provided for @bgModDisciplineTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline cases'**
  String get bgModDisciplineTitle;

  /// No description provided for @bgModDisciplineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record incidents & warnings'**
  String get bgModDisciplineSubtitle;

  /// No description provided for @bgModInspectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Room inspection'**
  String get bgModInspectionTitle;

  /// No description provided for @bgModInspectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cleanliness, safety & bed checks'**
  String get bgModInspectionSubtitle;

  /// No description provided for @bgModLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave monitoring'**
  String get bgModLeaveTitle;

  /// No description provided for @bgModLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View leave status & verify return'**
  String get bgModLeaveSubtitle;

  /// No description provided for @bgModVisitorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitor monitoring'**
  String get bgModVisitorsTitle;

  /// No description provided for @bgModVisitorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record parent & guest visits'**
  String get bgModVisitorsSubtitle;

  /// No description provided for @bgModMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance requests'**
  String get bgModMaintenanceTitle;

  /// No description provided for @bgModMaintenanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report hostel facility issues'**
  String get bgModMaintenanceSubtitle;

  /// No description provided for @bgModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get bgModReportsTitle;

  /// No description provided for @bgModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance, welfare & inspection summaries'**
  String get bgModReportsSubtitle;

  /// No description provided for @bgStudentsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Students under your hostel section only'**
  String get bgStudentsPageSubtitle;

  /// No description provided for @brdCountStudents.
  ///
  /// In en, this message translates to:
  /// **'{count} student(s)'**
  String brdCountStudents(int count);

  /// No description provided for @brdGuardianStudentDetail.
  ///
  /// In en, this message translates to:
  /// **'{admission} · {classLabel}\nRoom {room} · Bed {bed}\nParent: {parent}'**
  String brdGuardianStudentDetail(String admission, String classLabel,
      String room, String bed, String parent);

  /// No description provided for @bgMissingAlertSent.
  ///
  /// In en, this message translates to:
  /// **'Missing alert sent to head matron'**
  String get bgMissingAlertSent;

  /// No description provided for @brdTodayCount.
  ///
  /// In en, this message translates to:
  /// **'Today ({count})'**
  String brdTodayCount(int count);

  /// No description provided for @bgWelfarePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complaints, concerns & counseling referrals'**
  String get bgWelfarePageSubtitle;

  /// No description provided for @brdNewNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get brdNewNote;

  /// No description provided for @brdType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get brdType;

  /// No description provided for @brdComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get brdComplaint;

  /// No description provided for @brdHomesickness.
  ///
  /// In en, this message translates to:
  /// **'Homesickness'**
  String get brdHomesickness;

  /// No description provided for @brdBullying.
  ///
  /// In en, this message translates to:
  /// **'Bullying'**
  String get brdBullying;

  /// No description provided for @brdCounselingReferral.
  ///
  /// In en, this message translates to:
  /// **'Counseling referral'**
  String get brdCounselingReferral;

  /// No description provided for @brdWelfareNoteSaved.
  ///
  /// In en, this message translates to:
  /// **'Welfare note saved'**
  String get brdWelfareNoteSaved;

  /// No description provided for @brdNotesCount.
  ///
  /// In en, this message translates to:
  /// **'Notes ({count})'**
  String brdNotesCount(int count);

  /// No description provided for @bgHealthPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sick student records & medical escalation'**
  String get bgHealthPageSubtitle;

  /// No description provided for @brdNewRecord.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get brdNewRecord;

  /// No description provided for @brdSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get brdSymptoms;

  /// No description provided for @brdActionTaken.
  ///
  /// In en, this message translates to:
  /// **'Action taken'**
  String get brdActionTaken;

  /// No description provided for @brdRestInHostel.
  ///
  /// In en, this message translates to:
  /// **'Rest in hostel'**
  String get brdRestInHostel;

  /// No description provided for @brdSentToSickBay.
  ///
  /// In en, this message translates to:
  /// **'Sent to sick bay'**
  String get brdSentToSickBay;

  /// No description provided for @brdSentToHospital.
  ///
  /// In en, this message translates to:
  /// **'Sent to hospital'**
  String get brdSentToHospital;

  /// No description provided for @brdEscalation.
  ///
  /// In en, this message translates to:
  /// **'Escalation'**
  String get brdEscalation;

  /// No description provided for @brdEscalationNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get brdEscalationNone;

  /// No description provided for @brdEscalationNurse.
  ///
  /// In en, this message translates to:
  /// **'School nurse'**
  String get brdEscalationNurse;

  /// No description provided for @brdEscalationHeadBoarding.
  ///
  /// In en, this message translates to:
  /// **'Head matron/patron'**
  String get brdEscalationHeadBoarding;

  /// No description provided for @brdHealthRecordSaved.
  ///
  /// In en, this message translates to:
  /// **'Health record saved'**
  String get brdHealthRecordSaved;

  /// No description provided for @bgDisciplinePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record incidents — major actions need head approval'**
  String get bgDisciplinePageSubtitle;

  /// No description provided for @brdNewCase.
  ///
  /// In en, this message translates to:
  /// **'New case'**
  String get brdNewCase;

  /// No description provided for @brdIncidentType.
  ///
  /// In en, this message translates to:
  /// **'Incident type'**
  String get brdIncidentType;

  /// No description provided for @brdLateReturn.
  ///
  /// In en, this message translates to:
  /// **'Late return'**
  String get brdLateReturn;

  /// No description provided for @brdNoiseViolation.
  ///
  /// In en, this message translates to:
  /// **'Noise violation'**
  String get brdNoiseViolation;

  /// No description provided for @brdFighting.
  ///
  /// In en, this message translates to:
  /// **'Fighting'**
  String get brdFighting;

  /// No description provided for @brdRuleViolation.
  ///
  /// In en, this message translates to:
  /// **'Rule violation'**
  String get brdRuleViolation;

  /// No description provided for @brdAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get brdAction;

  /// No description provided for @brdVerbalWarning.
  ///
  /// In en, this message translates to:
  /// **'Verbal warning'**
  String get brdVerbalWarning;

  /// No description provided for @brdWrittenWarningRec.
  ///
  /// In en, this message translates to:
  /// **'Written warning recommendation'**
  String get brdWrittenWarningRec;

  /// No description provided for @brdReferHeadMatron.
  ///
  /// In en, this message translates to:
  /// **'Refer to head matron/patron'**
  String get brdReferHeadMatron;

  /// No description provided for @brdDisciplineCaseRecorded.
  ///
  /// In en, this message translates to:
  /// **'Discipline case recorded'**
  String get brdDisciplineCaseRecorded;

  /// No description provided for @bgInspectionPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cleanliness, safety & bed arrangement'**
  String get bgInspectionPageSubtitle;

  /// No description provided for @brdNewInspection.
  ///
  /// In en, this message translates to:
  /// **'New inspection'**
  String get brdNewInspection;

  /// No description provided for @brdCleanliness.
  ///
  /// In en, this message translates to:
  /// **'Cleanliness'**
  String get brdCleanliness;

  /// No description provided for @brdGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get brdGood;

  /// No description provided for @brdFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get brdFair;

  /// No description provided for @brdPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get brdPoor;

  /// No description provided for @brdFindings.
  ///
  /// In en, this message translates to:
  /// **'Findings'**
  String get brdFindings;

  /// No description provided for @brdRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get brdRecommendations;

  /// No description provided for @brdInspectionSaved.
  ///
  /// In en, this message translates to:
  /// **'Inspection saved'**
  String get brdInspectionSaved;

  /// No description provided for @brdInspectionsCount.
  ///
  /// In en, this message translates to:
  /// **'Inspections ({count})'**
  String brdInspectionsCount(int count);

  /// No description provided for @brdRoomInspectionLine.
  ///
  /// In en, this message translates to:
  /// **'Room {room} · {date}'**
  String brdRoomInspectionLine(String room, String date);

  /// No description provided for @bgLeavePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View leave status — approval by head matron/patron'**
  String get bgLeavePageSubtitle;

  /// No description provided for @brdLeaveRecordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} leave record(s)'**
  String brdLeaveRecordsCount(int count);

  /// No description provided for @brdDepart.
  ///
  /// In en, this message translates to:
  /// **'Depart'**
  String get brdDepart;

  /// No description provided for @brdReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get brdReturn;

  /// No description provided for @bgVerified.
  ///
  /// In en, this message translates to:
  /// **'{type} verified'**
  String bgVerified(String type);

  /// No description provided for @bgVisitorsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record parent visits & authorized guests'**
  String get bgVisitorsPageSubtitle;

  /// No description provided for @brdRegisterVisitor.
  ///
  /// In en, this message translates to:
  /// **'Register visitor'**
  String get brdRegisterVisitor;

  /// No description provided for @brdVisitorName.
  ///
  /// In en, this message translates to:
  /// **'Visitor name'**
  String get brdVisitorName;

  /// No description provided for @brdRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get brdRelationship;

  /// No description provided for @brdVisitorRecorded.
  ///
  /// In en, this message translates to:
  /// **'Visitor recorded — pending approval'**
  String get brdVisitorRecorded;

  /// No description provided for @brdVisitorsCount.
  ///
  /// In en, this message translates to:
  /// **'Visitors ({count})'**
  String brdVisitorsCount(int count);

  /// No description provided for @bgMaintenancePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report broken beds, water, electrical & security issues'**
  String get bgMaintenancePageSubtitle;

  /// No description provided for @brdNewRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get brdNewRequest;

  /// No description provided for @brdIssuePlumbing.
  ///
  /// In en, this message translates to:
  /// **'Water/plumbing'**
  String get brdIssuePlumbing;

  /// No description provided for @brdIssueElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get brdIssueElectrical;

  /// No description provided for @brdIssueFurniture.
  ///
  /// In en, this message translates to:
  /// **'Broken bed/furniture'**
  String get brdIssueFurniture;

  /// No description provided for @brdIssueSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security concern'**
  String get brdIssueSecurity;

  /// No description provided for @brdMaintenanceSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Maintenance request submitted'**
  String get brdMaintenanceSubmitted;

  /// No description provided for @brdRequestsCount.
  ///
  /// In en, this message translates to:
  /// **'Requests ({count})'**
  String brdRequestsCount(int count);

  /// No description provided for @bgReportsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance, welfare, discipline & inspection summaries'**
  String get bgReportsPageSubtitle;

  /// No description provided for @brdSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get brdSummary;

  /// No description provided for @brdDailyAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'Daily attendance records'**
  String get brdDailyAttendanceRecords;

  /// No description provided for @brdMissingStudentAlerts.
  ///
  /// In en, this message translates to:
  /// **'Missing student alerts'**
  String get brdMissingStudentAlerts;

  /// No description provided for @brdWelfareNotes.
  ///
  /// In en, this message translates to:
  /// **'Welfare notes'**
  String get brdWelfareNotes;

  /// No description provided for @secVisitorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get secVisitorsTitle;

  /// No description provided for @secVisitorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check-in, ID verification, and exit logging'**
  String get secVisitorsSubtitle;

  /// No description provided for @secCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get secCheckIn;

  /// No description provided for @secNoVisitorsToday.
  ///
  /// In en, this message translates to:
  /// **'No visitors today'**
  String get secNoVisitorsToday;

  /// No description provided for @secNoVisitorsTodayMessage.
  ///
  /// In en, this message translates to:
  /// **'Register visitors at the gate before they enter campus.'**
  String get secNoVisitorsTodayMessage;

  /// No description provided for @secVisitorFallback.
  ///
  /// In en, this message translates to:
  /// **'Visitor'**
  String get secVisitorFallback;

  /// No description provided for @secInLabel.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get secInLabel;

  /// No description provided for @secDash.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get secDash;

  /// No description provided for @secMarkExit.
  ///
  /// In en, this message translates to:
  /// **'Mark exit'**
  String get secMarkExit;

  /// No description provided for @secVisitorCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Visitor check-in'**
  String get secVisitorCheckIn;

  /// No description provided for @secFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get secFullName;

  /// No description provided for @secIdOrPhone.
  ///
  /// In en, this message translates to:
  /// **'ID / phone'**
  String get secIdOrPhone;

  /// No description provided for @secPurposeOfVisit.
  ///
  /// In en, this message translates to:
  /// **'Purpose of visit'**
  String get secPurposeOfVisit;

  /// No description provided for @secVisitorMarkedExited.
  ///
  /// In en, this message translates to:
  /// **'Visitor marked as exited'**
  String get secVisitorMarkedExited;

  /// No description provided for @secStudentExitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Student exits'**
  String get secStudentExitsTitle;

  /// No description provided for @secStudentExitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Early leave, return passes, and gate clearance'**
  String get secStudentExitsSubtitle;

  /// No description provided for @secRecordExit.
  ///
  /// In en, this message translates to:
  /// **'Record exit'**
  String get secRecordExit;

  /// No description provided for @secNoStudentExits.
  ///
  /// In en, this message translates to:
  /// **'No student exits'**
  String get secNoStudentExits;

  /// No description provided for @secNoStudentExitsMessage.
  ///
  /// In en, this message translates to:
  /// **'Record when a student leaves campus during school hours.'**
  String get secNoStudentExitsMessage;

  /// No description provided for @secOutLabel.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get secOutLabel;

  /// No description provided for @secReturnedAction.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get secReturnedAction;

  /// No description provided for @secStudentExitDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Student exit'**
  String get secStudentExitDialogTitle;

  /// No description provided for @secStudentName.
  ///
  /// In en, this message translates to:
  /// **'Student name'**
  String get secStudentName;

  /// No description provided for @secRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get secRecord;

  /// No description provided for @secDutyRosterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s shift assignments and checkpoints'**
  String get secDutyRosterSubtitle;

  /// No description provided for @secVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get secVehiclesTitle;

  /// No description provided for @secVehiclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Campus vehicle entry and exit log'**
  String get secVehiclesSubtitle;

  /// No description provided for @secLogEntry.
  ///
  /// In en, this message translates to:
  /// **'Log entry'**
  String get secLogEntry;

  /// No description provided for @secExitAction.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get secExitAction;

  /// No description provided for @secVehicleEntry.
  ///
  /// In en, this message translates to:
  /// **'Vehicle entry'**
  String get secVehicleEntry;

  /// No description provided for @secPlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get secPlateNumber;

  /// No description provided for @secDriverName.
  ///
  /// In en, this message translates to:
  /// **'Driver name'**
  String get secDriverName;

  /// No description provided for @secPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get secPurpose;

  /// No description provided for @secVehicleLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Vehicle logged in'**
  String get secVehicleLoggedIn;

  /// No description provided for @secVehicleMarkedExited.
  ///
  /// In en, this message translates to:
  /// **'Vehicle marked as exited'**
  String get secVehicleMarkedExited;

  /// No description provided for @secPatrolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Patrols'**
  String get secPatrolsTitle;

  /// No description provided for @secPatrolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint rounds and patrol log'**
  String get secPatrolsSubtitle;

  /// No description provided for @secPatrolRecord.
  ///
  /// In en, this message translates to:
  /// **'Patrol record'**
  String get secPatrolRecord;

  /// No description provided for @secRouteOrArea.
  ///
  /// In en, this message translates to:
  /// **'Route / area'**
  String get secRouteOrArea;

  /// No description provided for @secCheckpoint.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint'**
  String get secCheckpoint;

  /// No description provided for @secIncidentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incidents'**
  String get secIncidentsTitle;

  /// No description provided for @secIncidentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Security incidents on campus'**
  String get secIncidentsSubtitle;

  /// No description provided for @secLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get secLocation;

  /// No description provided for @secDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get secDescription;

  /// No description provided for @secSeverityHint.
  ///
  /// In en, this message translates to:
  /// **'Severity (LOW / MEDIUM / HIGH)'**
  String get secSeverityHint;

  /// No description provided for @secIncidentReport.
  ///
  /// In en, this message translates to:
  /// **'Incident report'**
  String get secIncidentReport;

  /// No description provided for @secRespond.
  ///
  /// In en, this message translates to:
  /// **'Respond'**
  String get secRespond;

  /// No description provided for @secEmergencyResponse.
  ///
  /// In en, this message translates to:
  /// **'Emergency response'**
  String get secEmergencyResponse;

  /// No description provided for @secResponseAction.
  ///
  /// In en, this message translates to:
  /// **'Response action'**
  String get secResponseAction;

  /// No description provided for @secMarkResponded.
  ///
  /// In en, this message translates to:
  /// **'Mark responded'**
  String get secMarkResponded;

  /// No description provided for @secResponseLogged.
  ///
  /// In en, this message translates to:
  /// **'Response logged'**
  String get secResponseLogged;

  /// No description provided for @secMissingStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing students'**
  String get secMissingStudentsTitle;

  /// No description provided for @secMissingStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Students unaccounted for on campus'**
  String get secMissingStudentsSubtitle;

  /// No description provided for @secLastSeenLabel.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get secLastSeenLabel;

  /// No description provided for @secLogItem.
  ///
  /// In en, this message translates to:
  /// **'Log item'**
  String get secLogItem;

  /// No description provided for @secLostFoundItem.
  ///
  /// In en, this message translates to:
  /// **'Lost & found item'**
  String get secLostFoundItem;

  /// No description provided for @secItemDescription.
  ///
  /// In en, this message translates to:
  /// **'Item description'**
  String get secItemDescription;

  /// No description provided for @secLocationFoundLost.
  ///
  /// In en, this message translates to:
  /// **'Location found / lost'**
  String get secLocationFoundLost;

  /// No description provided for @secLostFoundTypeHint.
  ///
  /// In en, this message translates to:
  /// **'LOST / FOUND'**
  String get secLostFoundTypeHint;

  /// No description provided for @secItemLogged.
  ///
  /// In en, this message translates to:
  /// **'Item logged'**
  String get secItemLogged;

  /// No description provided for @secItemMarkedReturned.
  ///
  /// In en, this message translates to:
  /// **'Item marked as returned'**
  String get secItemMarkedReturned;

  /// No description provided for @secEquipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get secEquipmentTitle;

  /// No description provided for @secEquipmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Security equipment status and issues'**
  String get secEquipmentSubtitle;

  /// No description provided for @secReportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report issue'**
  String get secReportIssue;

  /// No description provided for @secEquipmentIssue.
  ///
  /// In en, this message translates to:
  /// **'Equipment issue'**
  String get secEquipmentIssue;

  /// No description provided for @secEquipmentName.
  ///
  /// In en, this message translates to:
  /// **'Equipment name'**
  String get secEquipmentName;

  /// No description provided for @secIssueDescription.
  ///
  /// In en, this message translates to:
  /// **'Issue description'**
  String get secIssueDescription;

  /// No description provided for @secIssueReported.
  ///
  /// In en, this message translates to:
  /// **'Issue reported'**
  String get secIssueReported;

  /// No description provided for @secSecurityAlert.
  ///
  /// In en, this message translates to:
  /// **'Security alert'**
  String get secSecurityAlert;

  /// No description provided for @secPriorityHint.
  ///
  /// In en, this message translates to:
  /// **'Priority (LOW / NORMAL / HIGH)'**
  String get secPriorityHint;

  /// No description provided for @secAlertSent.
  ///
  /// In en, this message translates to:
  /// **'Alert sent'**
  String get secAlertSent;

  /// No description provided for @secReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get secReportsTitle;

  /// No description provided for @secReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gate activity and security summary'**
  String get secReportsSubtitle;

  /// No description provided for @secStatusExited.
  ///
  /// In en, this message translates to:
  /// **'Exited'**
  String get secStatusExited;

  /// No description provided for @secStatusReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get secStatusReturned;

  /// No description provided for @secStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get secStatusResolved;

  /// No description provided for @secStatusResponded.
  ///
  /// In en, this message translates to:
  /// **'Responded'**
  String get secStatusResponded;

  /// No description provided for @secStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get secStatusOpen;

  /// No description provided for @secStatusMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get secStatusMissing;

  /// No description provided for @secStatusOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get secStatusOk;

  /// No description provided for @secHeadHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Campus security operations & incident management'**
  String get secHeadHubSubtitle;

  /// No description provided for @secLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading security overview…'**
  String get secLoadingOverview;

  /// No description provided for @secHeadDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Campus security, access control & incident response'**
  String get secHeadDashboardSubtitle;

  /// No description provided for @secHeadWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Supervise guards, manage access, respond to incidents, and keep the campus secure.'**
  String get secHeadWelcomeMessage;

  /// No description provided for @secSecurityOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Security overview'**
  String get secSecurityOverviewTitle;

  /// No description provided for @secKpiTotalGuards.
  ///
  /// In en, this message translates to:
  /// **'Total guards'**
  String get secKpiTotalGuards;

  /// No description provided for @secKpiOnDuty.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get secKpiOnDuty;

  /// No description provided for @secKpiActiveIncidents.
  ///
  /// In en, this message translates to:
  /// **'Active incidents'**
  String get secKpiActiveIncidents;

  /// No description provided for @secKpiVisitorsOnCampus.
  ///
  /// In en, this message translates to:
  /// **'Visitors on campus'**
  String get secKpiVisitorsOnCampus;

  /// No description provided for @secKpiVehiclesOnCampus.
  ///
  /// In en, this message translates to:
  /// **'Vehicles on campus'**
  String get secKpiVehiclesOnCampus;

  /// No description provided for @secIncidentSummary.
  ///
  /// In en, this message translates to:
  /// **'Incident summary'**
  String get secIncidentSummary;

  /// No description provided for @secOpenCases.
  ///
  /// In en, this message translates to:
  /// **'Open cases'**
  String get secOpenCases;

  /// No description provided for @secInvestigating.
  ///
  /// In en, this message translates to:
  /// **'Investigating'**
  String get secInvestigating;

  /// No description provided for @secResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get secResolved;

  /// No description provided for @secWorkflowGuards.
  ///
  /// In en, this message translates to:
  /// **'Review guards on duty'**
  String get secWorkflowGuards;

  /// No description provided for @secWorkflowVisitors.
  ///
  /// In en, this message translates to:
  /// **'Approve pending visitors'**
  String get secWorkflowVisitors;

  /// No description provided for @secWorkflowIncidents.
  ///
  /// In en, this message translates to:
  /// **'Check active incidents'**
  String get secWorkflowIncidents;

  /// No description provided for @secWorkflowPatrols.
  ///
  /// In en, this message translates to:
  /// **'Review patrol reports'**
  String get secWorkflowPatrols;

  /// No description provided for @secModPersonnelTitle.
  ///
  /// In en, this message translates to:
  /// **'Security personnel'**
  String get secModPersonnelTitle;

  /// No description provided for @secModPersonnelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guards, supervisors & duty assignments'**
  String get secModPersonnelSubtitle;

  /// No description provided for @secModRostersTitle.
  ///
  /// In en, this message translates to:
  /// **'Duty rosters'**
  String get secModRostersTitle;

  /// No description provided for @secModRostersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shift schedules & patrol assignments'**
  String get secModRostersSubtitle;

  /// No description provided for @secModGatePassesTitle.
  ///
  /// In en, this message translates to:
  /// **'Gate passes'**
  String get secModGatePassesTitle;

  /// No description provided for @secModGatePassesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approved leave exits & student returns'**
  String get secModGatePassesSubtitle;

  /// No description provided for @secModAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Access control'**
  String get secModAccessTitle;

  /// No description provided for @secModAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gate logs & unauthorized entry attempts'**
  String get secModAccessSubtitle;

  /// No description provided for @secModVisitorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitor management'**
  String get secModVisitorsTitle;

  /// No description provided for @secModVisitorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register, approve & track visitors'**
  String get secModVisitorsSubtitle;

  /// No description provided for @secModVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle logs'**
  String get secModVehiclesTitle;

  /// No description provided for @secModVehiclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'School buses, staff & visitor vehicles'**
  String get secModVehiclesSubtitle;

  /// No description provided for @secModIncidentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Security incidents'**
  String get secModIncidentsTitle;

  /// No description provided for @secModIncidentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report & track campus incidents'**
  String get secModIncidentsSubtitle;

  /// No description provided for @secModInvestigationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Investigations'**
  String get secModInvestigationsTitle;

  /// No description provided for @secModInvestigationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Case notes & investigation progress'**
  String get secModInvestigationsSubtitle;

  /// No description provided for @secModStudentSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Student safety'**
  String get secModStudentSafetyTitle;

  /// No description provided for @secModStudentSafetySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Missing students & safety alerts'**
  String get secModStudentSafetySubtitle;

  /// No description provided for @secModEmergenciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergencies'**
  String get secModEmergenciesTitle;

  /// No description provided for @secModEmergenciesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Active emergency response records'**
  String get secModEmergenciesSubtitle;

  /// No description provided for @secModDrillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency drills'**
  String get secModDrillsTitle;

  /// No description provided for @secModDrillsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fire, lockdown & evacuation drills'**
  String get secModDrillsSubtitle;

  /// No description provided for @secModCctvTitle.
  ///
  /// In en, this message translates to:
  /// **'CCTV monitoring'**
  String get secModCctvTitle;

  /// No description provided for @secModCctvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Camera status & recording health'**
  String get secModCctvSubtitle;

  /// No description provided for @secModPatrolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Patrol records'**
  String get secModPatrolsTitle;

  /// No description provided for @secModPatrolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Perimeter & campus patrol logs'**
  String get secModPatrolsSubtitle;

  /// No description provided for @secModLostFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Lost & found'**
  String get secModLostFoundTitle;

  /// No description provided for @secModLostFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lost and recovered items on campus'**
  String get secModLostFoundSubtitle;

  /// No description provided for @secModEquipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Security equipment'**
  String get secModEquipmentTitle;

  /// No description provided for @secModEquipmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Radios, detectors & access systems'**
  String get secModEquipmentSubtitle;

  /// No description provided for @secModCommsTitle.
  ///
  /// In en, this message translates to:
  /// **'Communications'**
  String get secModCommsTitle;

  /// No description provided for @secModCommsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts & instructions to guards'**
  String get secModCommsSubtitle;

  /// No description provided for @secModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Security reports'**
  String get secModReportsTitle;

  /// No description provided for @secModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily, incident & patrol analytics'**
  String get secModReportsSubtitle;

  /// No description provided for @secGuardHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily security operations on your assigned post'**
  String get secGuardHubSubtitle;

  /// No description provided for @secGuardLoadingDuties.
  ///
  /// In en, this message translates to:
  /// **'Loading today\'s duties…'**
  String get secGuardLoadingDuties;

  /// No description provided for @secGuardDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Guard'**
  String get secGuardDefaultName;

  /// No description provided for @secGuardTodayShift.
  ///
  /// In en, this message translates to:
  /// **'Today\'s shift'**
  String get secGuardTodayShift;

  /// No description provided for @secGuardWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Monitor your post, register visitors, verify student exits, and report incidents.'**
  String get secGuardWelcomeMessage;

  /// No description provided for @secGuardTodayDuties.
  ///
  /// In en, this message translates to:
  /// **'Today\'s duties'**
  String get secGuardTodayDuties;

  /// No description provided for @secGuardAssignedPost.
  ///
  /// In en, this message translates to:
  /// **'Assigned post'**
  String get secGuardAssignedPost;

  /// No description provided for @secGuardShiftTime.
  ///
  /// In en, this message translates to:
  /// **'Shift time'**
  String get secGuardShiftTime;

  /// No description provided for @secGuardPatrolSchedule.
  ///
  /// In en, this message translates to:
  /// **'Patrol schedule'**
  String get secGuardPatrolSchedule;

  /// No description provided for @secGuardSpecialInstructions.
  ///
  /// In en, this message translates to:
  /// **'Special instructions'**
  String get secGuardSpecialInstructions;

  /// No description provided for @secGuardVisitorsToday.
  ///
  /// In en, this message translates to:
  /// **'Visitors today'**
  String get secGuardVisitorsToday;

  /// No description provided for @secGuardVehiclesCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Vehicles checked in'**
  String get secGuardVehiclesCheckedIn;

  /// No description provided for @secGuardStudentExits.
  ///
  /// In en, this message translates to:
  /// **'Student exits'**
  String get secGuardStudentExits;

  /// No description provided for @secGuardShiftWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Shift workflow'**
  String get secGuardShiftWorkflow;

  /// No description provided for @secGuardWorkflowVisitor.
  ///
  /// In en, this message translates to:
  /// **'Register a visitor'**
  String get secGuardWorkflowVisitor;

  /// No description provided for @secGuardWorkflowStudentExit.
  ///
  /// In en, this message translates to:
  /// **'Verify student exit'**
  String get secGuardWorkflowStudentExit;

  /// No description provided for @secGuardWorkflowPatrol.
  ///
  /// In en, this message translates to:
  /// **'Submit patrol report'**
  String get secGuardWorkflowPatrol;

  /// No description provided for @secGuardWorkflowEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency alert'**
  String get secGuardWorkflowEmergency;

  /// No description provided for @secGuardModDutyTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s duties'**
  String get secGuardModDutyTitle;

  /// No description provided for @secGuardModDutySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned post, shift & patrol schedule'**
  String get secGuardModDutySubtitle;

  /// No description provided for @secGuardModVisitorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitor management'**
  String get secGuardModVisitorsTitle;

  /// No description provided for @secGuardModVisitorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register visitors & record exits'**
  String get secGuardModVisitorsSubtitle;

  /// No description provided for @secGuardModStudentExitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Student exit control'**
  String get secGuardModStudentExitsTitle;

  /// No description provided for @secGuardModStudentExitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verify gate passes & record exit/return'**
  String get secGuardModStudentExitsSubtitle;

  /// No description provided for @secGuardModVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle logs'**
  String get secGuardModVehiclesTitle;

  /// No description provided for @secGuardModVehiclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record vehicle entry & exit'**
  String get secGuardModVehiclesSubtitle;

  /// No description provided for @secGuardModPatrolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Patrol reporting'**
  String get secGuardModPatrolsTitle;

  /// No description provided for @secGuardModPatrolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit patrol checklist & findings'**
  String get secGuardModPatrolsSubtitle;

  /// No description provided for @secGuardModIncidentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incident reporting'**
  String get secGuardModIncidentsTitle;

  /// No description provided for @secGuardModIncidentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theft, fighting, trespassing & hazards'**
  String get secGuardModIncidentsSubtitle;

  /// No description provided for @secGuardModEmergenciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency response'**
  String get secGuardModEmergenciesTitle;

  /// No description provided for @secGuardModEmergenciesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Respond & notify Head of Security'**
  String get secGuardModEmergenciesSubtitle;

  /// No description provided for @secGuardModMissingStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing student alerts'**
  String get secGuardModMissingStudentsTitle;

  /// No description provided for @secGuardModMissingStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assist with searches & reporting'**
  String get secGuardModMissingStudentsSubtitle;

  /// No description provided for @secGuardModLostFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Lost & found'**
  String get secGuardModLostFoundTitle;

  /// No description provided for @secGuardModLostFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record found and returned items'**
  String get secGuardModLostFoundSubtitle;

  /// No description provided for @secGuardModEquipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'My equipment'**
  String get secGuardModEquipmentTitle;

  /// No description provided for @secGuardModEquipmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Radios, keys & report issues'**
  String get secGuardModEquipmentSubtitle;

  /// No description provided for @secGuardModCommsTitle.
  ///
  /// In en, this message translates to:
  /// **'Communications'**
  String get secGuardModCommsTitle;

  /// No description provided for @secGuardModCommsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts & messages to Head of Security'**
  String get secGuardModCommsSubtitle;

  /// No description provided for @secGuardModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get secGuardModReportsTitle;

  /// No description provided for @secGuardModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shifts, patrols & daily logs'**
  String get secGuardModReportsSubtitle;

  /// No description provided for @ssHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Front office administration & records'**
  String get ssHubSubtitle;

  /// No description provided for @ssLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading office overview…'**
  String get ssLoadingOverview;

  /// No description provided for @ssDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Front office administration'**
  String get ssDashboardSubtitle;

  /// No description provided for @ssDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Secretary'**
  String get ssDefaultName;

  /// No description provided for @ssWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Manage admissions, correspondence, visitors, and official records from your office dashboard.'**
  String get ssWelcomeMessage;

  /// No description provided for @ssOfficeOverview.
  ///
  /// In en, this message translates to:
  /// **'Office overview'**
  String get ssOfficeOverview;

  /// No description provided for @ssKpiNewAdmissions.
  ///
  /// In en, this message translates to:
  /// **'New admission requests'**
  String get ssKpiNewAdmissions;

  /// No description provided for @ssKpiVisitorsToday.
  ///
  /// In en, this message translates to:
  /// **'Visitors today'**
  String get ssKpiVisitorsToday;

  /// No description provided for @ssKpiDocumentsPending.
  ///
  /// In en, this message translates to:
  /// **'Documents pending'**
  String get ssKpiDocumentsPending;

  /// No description provided for @ssKpiMeetingsScheduled.
  ///
  /// In en, this message translates to:
  /// **'Meetings scheduled'**
  String get ssKpiMeetingsScheduled;

  /// No description provided for @ssKpiLettersAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Letters awaiting approval'**
  String get ssKpiLettersAwaitingApproval;

  /// No description provided for @ssCommsCenterSection.
  ///
  /// In en, this message translates to:
  /// **'Communication center'**
  String get ssCommsCenterSection;

  /// No description provided for @ssKpiIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming messages'**
  String get ssKpiIncoming;

  /// No description provided for @ssKpiOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing messages'**
  String get ssKpiOutgoing;

  /// No description provided for @ssKpiParentInquiries.
  ///
  /// In en, this message translates to:
  /// **'Parent inquiries'**
  String get ssKpiParentInquiries;

  /// No description provided for @ssKpiUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread messages'**
  String get ssKpiUnread;

  /// No description provided for @ssQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get ssQuickActions;

  /// No description provided for @ssQuickReviewAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Review admissions'**
  String get ssQuickReviewAdmissions;

  /// No description provided for @ssQuickRecordCorrespondence.
  ///
  /// In en, this message translates to:
  /// **'Record correspondence'**
  String get ssQuickRecordCorrespondence;

  /// No description provided for @ssQuickRegisterVisitor.
  ///
  /// In en, this message translates to:
  /// **'Register visitor'**
  String get ssQuickRegisterVisitor;

  /// No description provided for @ssQuickIssueCertificate.
  ///
  /// In en, this message translates to:
  /// **'Issue certificate'**
  String get ssQuickIssueCertificate;

  /// No description provided for @ssModStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Student records'**
  String get ssModStudentsTitle;

  /// No description provided for @ssModStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View profiles & update parent contacts'**
  String get ssModStudentsSubtitle;

  /// No description provided for @ssModStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff records'**
  String get ssModStaffTitle;

  /// No description provided for @ssModStaffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Employment files & contact details'**
  String get ssModStaffSubtitle;

  /// No description provided for @ssModCorrespondenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Correspondence'**
  String get ssModCorrespondenceTitle;

  /// No description provided for @ssModCorrespondenceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Incoming & outgoing letters'**
  String get ssModCorrespondenceSubtitle;

  /// No description provided for @ssModMeetingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get ssModMeetingsTitle;

  /// No description provided for @ssModMeetingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule meetings & manage agendas'**
  String get ssModMeetingsSubtitle;

  /// No description provided for @ssModVisitorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get ssModVisitorsTitle;

  /// No description provided for @ssModVisitorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register office visitors & record exits'**
  String get ssModVisitorsSubtitle;

  /// No description provided for @ssModDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get ssModDocumentsTitle;

  /// No description provided for @ssModDocumentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload & verify administrative files'**
  String get ssModDocumentsSubtitle;

  /// No description provided for @ssModCertificatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get ssModCertificatesTitle;

  /// No description provided for @ssModCertificatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Draft letters & submit for approval'**
  String get ssModCertificatesSubtitle;

  /// No description provided for @ssModCommunicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Communications'**
  String get ssModCommunicationsTitle;

  /// No description provided for @ssModCommunicationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Messages, inquiries & announcements'**
  String get ssModCommunicationsSubtitle;

  /// No description provided for @ssModAdmissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Admissions'**
  String get ssModAdmissionsTitle;

  /// No description provided for @ssModAdmissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review applications & document status'**
  String get ssModAdmissionsSubtitle;

  /// No description provided for @ssModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Office reports'**
  String get ssModReportsTitle;

  /// No description provided for @ssModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visitors, correspondence & records'**
  String get ssModReportsSubtitle;

  /// No description provided for @ssStudentsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contact directory for enrolled students'**
  String get ssStudentsPageSubtitle;

  /// No description provided for @ssUpdateContact.
  ///
  /// In en, this message translates to:
  /// **'Update contact'**
  String get ssUpdateContact;

  /// No description provided for @ssUpdateStudentContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Update student contact'**
  String get ssUpdateStudentContactTitle;

  /// No description provided for @ssPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get ssPhoneLabel;

  /// No description provided for @ssContactUpdated.
  ///
  /// In en, this message translates to:
  /// **'Contact updated'**
  String get ssContactUpdated;

  /// No description provided for @ssStaffPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Staff directory and contacts'**
  String get ssStaffPageSubtitle;

  /// No description provided for @ssCorrespondencePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Incoming and outgoing letters'**
  String get ssCorrespondencePageSubtitle;

  /// No description provided for @ssLogLetter.
  ///
  /// In en, this message translates to:
  /// **'Log letter'**
  String get ssLogLetter;

  /// No description provided for @ssCorrespondenceDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Correspondence'**
  String get ssCorrespondenceDialogTitle;

  /// No description provided for @ssDirectionInOut.
  ///
  /// In en, this message translates to:
  /// **'IN / OUT'**
  String get ssDirectionInOut;

  /// No description provided for @ssReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get ssReferenceLabel;

  /// No description provided for @ssCorrespondenceLogged.
  ///
  /// In en, this message translates to:
  /// **'Correspondence logged'**
  String get ssCorrespondenceLogged;

  /// No description provided for @ssMeetingsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule and track meetings'**
  String get ssMeetingsPageSubtitle;

  /// No description provided for @ssSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get ssSchedule;

  /// No description provided for @ssScheduleMeetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule meeting'**
  String get ssScheduleMeetingTitle;

  /// No description provided for @ssDateTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get ssDateTimeLabel;

  /// No description provided for @ssMeetingScheduled.
  ///
  /// In en, this message translates to:
  /// **'Meeting scheduled'**
  String get ssMeetingScheduled;

  /// No description provided for @ssVisitorsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Front office visitor register'**
  String get ssVisitorsPageSubtitle;

  /// No description provided for @ssRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get ssRegister;

  /// No description provided for @ssVisitorDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitor'**
  String get ssVisitorDialogTitle;

  /// No description provided for @ssVisitingLabel.
  ///
  /// In en, this message translates to:
  /// **'Visiting'**
  String get ssVisitingLabel;

  /// No description provided for @ssVisitorRegistered.
  ///
  /// In en, this message translates to:
  /// **'Visitor registered'**
  String get ssVisitorRegistered;

  /// No description provided for @ssDocumentsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Official document registry'**
  String get ssDocumentsPageSubtitle;

  /// No description provided for @ssUploadRecord.
  ///
  /// In en, this message translates to:
  /// **'Upload record'**
  String get ssUploadRecord;

  /// No description provided for @ssDocumentRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Document record'**
  String get ssDocumentRecordTitle;

  /// No description provided for @ssCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get ssCategoryLabel;

  /// No description provided for @ssReferenceUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference / URL'**
  String get ssReferenceUrlLabel;

  /// No description provided for @ssDocumentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Document recorded'**
  String get ssDocumentRecorded;

  /// No description provided for @ssCertificatesPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Issue and track certificates'**
  String get ssCertificatesPageSubtitle;

  /// No description provided for @ssCertificateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get ssCertificateDialogTitle;

  /// No description provided for @ssTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get ssTypeLabel;

  /// No description provided for @ssCertificateCreated.
  ///
  /// In en, this message translates to:
  /// **'Certificate created'**
  String get ssCertificateCreated;

  /// No description provided for @ssSubmittedForApproval.
  ///
  /// In en, this message translates to:
  /// **'Submitted for approval'**
  String get ssSubmittedForApproval;

  /// No description provided for @ssCommunicationsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Broadcasts and notices'**
  String get ssCommunicationsPageSubtitle;

  /// No description provided for @ssCommunicationDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get ssCommunicationDialogTitle;

  /// No description provided for @ssMessageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get ssMessageSent;

  /// No description provided for @ssAdmissionsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer and admission paperwork'**
  String get ssAdmissionsPageSubtitle;

  /// No description provided for @ssUpdateRecord.
  ///
  /// In en, this message translates to:
  /// **'Update record'**
  String get ssUpdateRecord;

  /// No description provided for @ssAdmissionUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Admission update'**
  String get ssAdmissionUpdateTitle;

  /// No description provided for @ssApplicantLabel.
  ///
  /// In en, this message translates to:
  /// **'Student / applicant'**
  String get ssApplicantLabel;

  /// No description provided for @ssAdmissionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Admission updated'**
  String get ssAdmissionUpdated;

  /// No description provided for @ssReportsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Secretariat activity summary'**
  String get ssReportsPageSubtitle;

  /// No description provided for @sdocModProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Student health profiles'**
  String get sdocModProfilesTitle;

  /// No description provided for @sdocModProfilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Medical history, allergies & chronic conditions'**
  String get sdocModProfilesSubtitle;

  /// No description provided for @sdocModVisitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits'**
  String get sdocModVisitsTitle;

  /// No description provided for @sdocModVisitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review, diagnose & prescribe treatment'**
  String get sdocModVisitsSubtitle;

  /// No description provided for @sdocModSickBayTitle.
  ///
  /// In en, this message translates to:
  /// **'Sick bay'**
  String get sdocModSickBayTitle;

  /// No description provided for @sdocModSickBaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Observation, treatment & discharge'**
  String get sdocModSickBaySubtitle;

  /// No description provided for @sdocModReferralsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hospital referrals'**
  String get sdocModReferralsTitle;

  /// No description provided for @sdocModReferralsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review & approve nurse referrals'**
  String get sdocModReferralsSubtitle;

  /// No description provided for @sdocModLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical leave'**
  String get sdocModLeaveTitle;

  /// No description provided for @sdocModLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approve leave recommendations'**
  String get sdocModLeaveSubtitle;

  /// No description provided for @sdocModMedicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get sdocModMedicationTitle;

  /// No description provided for @sdocModMedicationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory & administration records'**
  String get sdocModMedicationSubtitle;

  /// No description provided for @sdocModEmergenciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency cases'**
  String get sdocModEmergenciesTitle;

  /// No description provided for @sdocModEmergenciesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accidents, injuries & severe illness'**
  String get sdocModEmergenciesSubtitle;

  /// No description provided for @sdocModScreeningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Health screenings'**
  String get sdocModScreeningsTitle;

  /// No description provided for @sdocModScreeningsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vision, hearing, BMI & dental checks'**
  String get sdocModScreeningsSubtitle;

  /// No description provided for @sdocModChronicTitle.
  ///
  /// In en, this message translates to:
  /// **'Chronic conditions'**
  String get sdocModChronicTitle;

  /// No description provided for @sdocModChronicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Asthma, diabetes, epilepsy monitoring'**
  String get sdocModChronicSubtitle;

  /// No description provided for @sdocModSportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sports clearance'**
  String get sdocModSportsTitle;

  /// No description provided for @sdocModSportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approve fitness for activities'**
  String get sdocModSportsSubtitle;

  /// No description provided for @sdocModCommsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent communication'**
  String get sdocModCommsTitle;

  /// No description provided for @sdocModCommsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Medical alerts & referral notices'**
  String get sdocModCommsSubtitle;

  /// No description provided for @sdocModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Health reports'**
  String get sdocModReportsTitle;

  /// No description provided for @sdocModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic, referrals & annual statistics'**
  String get sdocModReportsSubtitle;

  /// No description provided for @snurModVisitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits'**
  String get snurModVisitsTitle;

  /// No description provided for @snurModVisitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register visits, vitals & first aid'**
  String get snurModVisitsSubtitle;

  /// No description provided for @snurModSickBayTitle.
  ///
  /// In en, this message translates to:
  /// **'Sick bay'**
  String get snurModSickBayTitle;

  /// No description provided for @snurModSickBaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Admit & monitor sick students'**
  String get snurModSickBaySubtitle;

  /// No description provided for @snurModMedicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get snurModMedicationTitle;

  /// No description provided for @snurModMedicationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Administer approved medication'**
  String get snurModMedicationSubtitle;

  /// No description provided for @snurModProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Student profiles'**
  String get snurModProfilesTitle;

  /// No description provided for @snurModProfilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View health records & allergies'**
  String get snurModProfilesSubtitle;

  /// No description provided for @snurModReferralsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hospital referrals'**
  String get snurModReferralsTitle;

  /// No description provided for @snurModReferralsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create draft referrals for doctor'**
  String get snurModReferralsSubtitle;

  /// No description provided for @snurModLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical leave'**
  String get snurModLeaveTitle;

  /// No description provided for @snurModLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recommend leave — doctor approves'**
  String get snurModLeaveSubtitle;

  /// No description provided for @snurModChronicTitle.
  ///
  /// In en, this message translates to:
  /// **'Chronic monitoring'**
  String get snurModChronicTitle;

  /// No description provided for @snurModChronicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track ongoing health conditions'**
  String get snurModChronicSubtitle;

  /// No description provided for @snurModEmergenciesTitle.
  ///
  /// In en, this message translates to:
  /// **'First aid & emergencies'**
  String get snurModEmergenciesTitle;

  /// No description provided for @snurModEmergenciesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record accidents & urgent cases'**
  String get snurModEmergenciesSubtitle;

  /// No description provided for @snurModCommsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent communication'**
  String get snurModCommsTitle;

  /// No description provided for @snurModCommsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify parents on minor matters'**
  String get snurModCommsSubtitle;

  /// No description provided for @snurModDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily medical log'**
  String get snurModDailyTitle;

  /// No description provided for @snurModDailySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits, sick bay & medication'**
  String get snurModDailySubtitle;

  /// No description provided for @sdocHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clinical oversight, referrals & health compliance'**
  String get sdocHubSubtitle;

  /// No description provided for @sdocLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading health overview…'**
  String get sdocLoadingOverview;

  /// No description provided for @sdocDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clinical oversight, referrals & health compliance'**
  String get sdocDashboardSubtitle;

  /// No description provided for @sdocDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get sdocDefaultName;

  /// No description provided for @sdocWelcomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Dr. {name}'**
  String sdocWelcomeGreeting(String name);

  /// No description provided for @sdocWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Review clinic cases, approve referrals and medical leave, and oversee student health across the school.'**
  String get sdocWelcomeMessage;

  /// No description provided for @sdocHealthStatistics.
  ///
  /// In en, this message translates to:
  /// **'Health statistics'**
  String get sdocHealthStatistics;

  /// No description provided for @sdocKpiClinicVisitsToday.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits today'**
  String get sdocKpiClinicVisitsToday;

  /// No description provided for @sdocKpiEmergencyCases.
  ///
  /// In en, this message translates to:
  /// **'Emergency cases'**
  String get sdocKpiEmergencyCases;

  /// No description provided for @sdocKpiUnderObservation.
  ///
  /// In en, this message translates to:
  /// **'Under observation'**
  String get sdocKpiUnderObservation;

  /// No description provided for @sdocKpiPendingReferrals.
  ///
  /// In en, this message translates to:
  /// **'Pending referrals'**
  String get sdocKpiPendingReferrals;

  /// No description provided for @sdocKpiMedicalLeave.
  ///
  /// In en, this message translates to:
  /// **'Medical leave'**
  String get sdocKpiMedicalLeave;

  /// No description provided for @sdocQuickReviewCases.
  ///
  /// In en, this message translates to:
  /// **'Review pending clinic cases'**
  String get sdocQuickReviewCases;

  /// No description provided for @sdocQuickApproveReferrals.
  ///
  /// In en, this message translates to:
  /// **'Approve hospital referrals'**
  String get sdocQuickApproveReferrals;

  /// No description provided for @sdocQuickApproveLeave.
  ///
  /// In en, this message translates to:
  /// **'Approve medical leave requests'**
  String get sdocQuickApproveLeave;

  /// No description provided for @sdocQuickCheckEmergencies.
  ///
  /// In en, this message translates to:
  /// **'Check emergency cases'**
  String get sdocQuickCheckEmergencies;

  /// No description provided for @snurHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'First aid, sick bay & daily clinic operations'**
  String get snurHubSubtitle;

  /// No description provided for @snurLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading clinic overview…'**
  String get snurLoadingOverview;

  /// No description provided for @snurDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'First aid, sick bay & daily clinic operations'**
  String get snurDashboardSubtitle;

  /// No description provided for @snurDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Nurse'**
  String get snurDefaultName;

  /// No description provided for @snurWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Register clinic visits, manage sick bay admissions, administer medication, and escalate cases to the school doctor when needed.'**
  String get snurWelcomeMessage;

  /// No description provided for @snurDailyOperations.
  ///
  /// In en, this message translates to:
  /// **'Daily operations'**
  String get snurDailyOperations;

  /// No description provided for @snurKpiInClinic.
  ///
  /// In en, this message translates to:
  /// **'In clinic'**
  String get snurKpiInClinic;

  /// No description provided for @snurKpiInSickBay.
  ///
  /// In en, this message translates to:
  /// **'In sick bay'**
  String get snurKpiInSickBay;

  /// No description provided for @snurKpiFirstAidCases.
  ///
  /// In en, this message translates to:
  /// **'First aid cases'**
  String get snurKpiFirstAidCases;

  /// No description provided for @snurKpiMedicationDue.
  ///
  /// In en, this message translates to:
  /// **'Medication due'**
  String get snurKpiMedicationDue;

  /// No description provided for @snurKpiDoctorReview.
  ///
  /// In en, this message translates to:
  /// **'Doctor review'**
  String get snurKpiDoctorReview;

  /// No description provided for @snurQuickRegisterVisit.
  ///
  /// In en, this message translates to:
  /// **'Register a clinic visit'**
  String get snurQuickRegisterVisit;

  /// No description provided for @snurQuickAdmitSickBay.
  ///
  /// In en, this message translates to:
  /// **'Admit student to sick bay'**
  String get snurQuickAdmitSickBay;

  /// No description provided for @snurQuickAdministerMedication.
  ///
  /// In en, this message translates to:
  /// **'Administer medication'**
  String get snurQuickAdministerMedication;

  /// No description provided for @snurQuickDailyLog.
  ///
  /// In en, this message translates to:
  /// **'View daily medical log'**
  String get snurQuickDailyLog;

  /// No description provided for @hthHubTitle.
  ///
  /// In en, this message translates to:
  /// **'School Health'**
  String get hthHubTitle;

  /// No description provided for @hthDoctorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Medical department — doctor supervision & approvals'**
  String get hthDoctorSubtitle;

  /// No description provided for @hthDoctorModulesTitle.
  ///
  /// In en, this message translates to:
  /// **'School doctor modules'**
  String get hthDoctorModulesTitle;

  /// No description provided for @hthNurseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily clinic operations & first aid'**
  String get hthNurseSubtitle;

  /// No description provided for @hthNurseModulesTitle.
  ///
  /// In en, this message translates to:
  /// **'School nurse modules'**
  String get hthNurseModulesTitle;

  /// No description provided for @sdocCouldNotLoadProfiles.
  ///
  /// In en, this message translates to:
  /// **'Could not load profiles'**
  String get sdocCouldNotLoadProfiles;

  /// No description provided for @sdocProfilesCount.
  ///
  /// In en, this message translates to:
  /// **'Profiles ({count})'**
  String sdocProfilesCount(int count);

  /// No description provided for @sdocProfileDetail.
  ///
  /// In en, this message translates to:
  /// **'Blood group: {bloodGroup} · Allergies: {allergies}\nChronic: {chronic}'**
  String sdocProfileDetail(String bloodGroup, String allergies, String chronic);

  /// No description provided for @sdocNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get sdocNone;

  /// No description provided for @sdocReviewVisit.
  ///
  /// In en, this message translates to:
  /// **'Review visit'**
  String get sdocReviewVisit;

  /// No description provided for @sdocDiagnosisLabel.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get sdocDiagnosisLabel;

  /// No description provided for @sdocPrescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get sdocPrescriptionLabel;

  /// No description provided for @sdocTreatmentPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Treatment plan'**
  String get sdocTreatmentPlanLabel;

  /// No description provided for @sdocApproveCloseVisit.
  ///
  /// In en, this message translates to:
  /// **'Approve & close visit'**
  String get sdocApproveCloseVisit;

  /// No description provided for @sdocVisitReviewedSnack.
  ///
  /// In en, this message translates to:
  /// **'Visit reviewed and closed'**
  String get sdocVisitReviewedSnack;

  /// No description provided for @sdocCouldNotLoadVisits.
  ///
  /// In en, this message translates to:
  /// **'Could not load visits'**
  String get sdocCouldNotLoadVisits;

  /// No description provided for @sdocVisitsCount.
  ///
  /// In en, this message translates to:
  /// **'Visits ({count})'**
  String sdocVisitsCount(int count);

  /// No description provided for @sdocVisitListDetail.
  ///
  /// In en, this message translates to:
  /// **'{date} · {severity} · {status}\nSymptoms: {symptoms}'**
  String sdocVisitListDetail(
      String date, String severity, String status, String symptoms);

  /// No description provided for @sdocUpdateRecord.
  ///
  /// In en, this message translates to:
  /// **'Update record'**
  String get sdocUpdateRecord;

  /// No description provided for @sdocUnderObservation.
  ///
  /// In en, this message translates to:
  /// **'Under observation'**
  String get sdocUnderObservation;

  /// No description provided for @sdocDischarged.
  ///
  /// In en, this message translates to:
  /// **'Discharged'**
  String get sdocDischarged;

  /// No description provided for @sdocTreatmentGiven.
  ///
  /// In en, this message translates to:
  /// **'Treatment given'**
  String get sdocTreatmentGiven;

  /// No description provided for @sdocDischargeTime.
  ///
  /// In en, this message translates to:
  /// **'Discharge time'**
  String get sdocDischargeTime;

  /// No description provided for @sdocSaveUpdate.
  ///
  /// In en, this message translates to:
  /// **'Save update'**
  String get sdocSaveUpdate;

  /// No description provided for @sdocSickBayUpdatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Sick bay record updated'**
  String get sdocSickBayUpdatedSnack;

  /// No description provided for @sdocCouldNotLoadSickBay.
  ///
  /// In en, this message translates to:
  /// **'Could not load sick bay'**
  String get sdocCouldNotLoadSickBay;

  /// No description provided for @sdocSickBayCount.
  ///
  /// In en, this message translates to:
  /// **'Sick bay ({count})'**
  String sdocSickBayCount(int count);

  /// No description provided for @sdocSickBayBedLine.
  ///
  /// In en, this message translates to:
  /// **'{name} · Bed {bed}'**
  String sdocSickBayBedLine(String name, String bed);

  /// No description provided for @sdocSickBayListDetail.
  ///
  /// In en, this message translates to:
  /// **'{status} · Admitted {admitted}\n{symptoms}'**
  String sdocSickBayListDetail(String status, String admitted, String symptoms);

  /// No description provided for @sdocCouldNotLoadReferrals.
  ///
  /// In en, this message translates to:
  /// **'Could not load referrals'**
  String get sdocCouldNotLoadReferrals;

  /// No description provided for @sdocReferralsCount.
  ///
  /// In en, this message translates to:
  /// **'Referrals ({count})'**
  String sdocReferralsCount(int count);

  /// No description provided for @sdocReferralApprovedSnack.
  ///
  /// In en, this message translates to:
  /// **'Referral approved'**
  String get sdocReferralApprovedSnack;

  /// No description provided for @sdocMedicalLeaveReview.
  ///
  /// In en, this message translates to:
  /// **'Medical leave review'**
  String get sdocMedicalLeaveReview;

  /// No description provided for @sdocClinicalFindings.
  ///
  /// In en, this message translates to:
  /// **'Clinical findings'**
  String get sdocClinicalFindings;

  /// No description provided for @sdocRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Recommendation'**
  String get sdocRecommendation;

  /// No description provided for @sdocRecommendApproval.
  ///
  /// In en, this message translates to:
  /// **'Recommend approval'**
  String get sdocRecommendApproval;

  /// No description provided for @sdocReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get sdocReject;

  /// No description provided for @sdocEscalateHeadmaster.
  ///
  /// In en, this message translates to:
  /// **'Escalate to headmaster'**
  String get sdocEscalateHeadmaster;

  /// No description provided for @sdocMedicalReviewSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Medical review submitted'**
  String get sdocMedicalReviewSubmitted;

  /// No description provided for @sdocCouldNotLoadLeave.
  ///
  /// In en, this message translates to:
  /// **'Could not load leave requests'**
  String get sdocCouldNotLoadLeave;

  /// No description provided for @sdocLeavePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review documents and record clinical recommendation'**
  String get sdocLeavePageSubtitle;

  /// No description provided for @sdocPendingReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'Pending reviews ({count})'**
  String sdocPendingReviewsCount(int count);

  /// No description provided for @sdocCouldNotLoadInventory.
  ///
  /// In en, this message translates to:
  /// **'Could not load inventory'**
  String get sdocCouldNotLoadInventory;

  /// No description provided for @sdocInventoryCount.
  ///
  /// In en, this message translates to:
  /// **'Inventory ({count})'**
  String sdocInventoryCount(int count);

  /// No description provided for @sdocBatchExpiry.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch} · Exp {expiry}'**
  String sdocBatchExpiry(String batch, String expiry);

  /// No description provided for @sdocAdministrationLogCount.
  ///
  /// In en, this message translates to:
  /// **'Administration log ({count})'**
  String sdocAdministrationLogCount(int count);

  /// No description provided for @sdocCouldNotLoadEmergencies.
  ///
  /// In en, this message translates to:
  /// **'Could not load emergencies'**
  String get sdocCouldNotLoadEmergencies;

  /// No description provided for @sdocCasesCount.
  ///
  /// In en, this message translates to:
  /// **'Cases ({count})'**
  String sdocCasesCount(int count);

  /// No description provided for @sdocEmergencyListDetail.
  ///
  /// In en, this message translates to:
  /// **'{time} · {location} · {status}\nAction: {action} · Parent notified: {notified}'**
  String sdocEmergencyListDetail(String time, String location, String status,
      String action, String notified);

  /// No description provided for @sdocRecordScreening.
  ///
  /// In en, this message translates to:
  /// **'Record screening'**
  String get sdocRecordScreening;

  /// No description provided for @sdocScreeningType.
  ///
  /// In en, this message translates to:
  /// **'Screening type'**
  String get sdocScreeningType;

  /// No description provided for @sdocVision.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get sdocVision;

  /// No description provided for @sdocHearing.
  ///
  /// In en, this message translates to:
  /// **'Hearing'**
  String get sdocHearing;

  /// No description provided for @sdocBmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get sdocBmi;

  /// No description provided for @sdocDental.
  ///
  /// In en, this message translates to:
  /// **'Dental'**
  String get sdocDental;

  /// No description provided for @sdocClassLabel.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get sdocClassLabel;

  /// No description provided for @sdocScreeningDate.
  ///
  /// In en, this message translates to:
  /// **'Screening date'**
  String get sdocScreeningDate;

  /// No description provided for @sdocResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get sdocResult;

  /// No description provided for @sdocSaveScreening.
  ///
  /// In en, this message translates to:
  /// **'Save screening'**
  String get sdocSaveScreening;

  /// No description provided for @sdocScreeningRecorded.
  ///
  /// In en, this message translates to:
  /// **'Screening recorded'**
  String get sdocScreeningRecorded;

  /// No description provided for @sdocScreeningsCount.
  ///
  /// In en, this message translates to:
  /// **'Screenings ({count})'**
  String sdocScreeningsCount(int count);

  /// No description provided for @sdocCouldNotLoadConditions.
  ///
  /// In en, this message translates to:
  /// **'Could not load conditions'**
  String get sdocCouldNotLoadConditions;

  /// No description provided for @sdocActiveConditionsCount.
  ///
  /// In en, this message translates to:
  /// **'Active conditions ({count})'**
  String sdocActiveConditionsCount(int count);

  /// No description provided for @sdocChronicListDetail.
  ///
  /// In en, this message translates to:
  /// **'{status}\nPlan: {plan}\nEmergency: {emergency}'**
  String sdocChronicListDetail(String status, String plan, String emergency);

  /// No description provided for @sdocCouldNotLoadClearances.
  ///
  /// In en, this message translates to:
  /// **'Could not load clearances'**
  String get sdocCouldNotLoadClearances;

  /// No description provided for @sdocRequestsCount.
  ///
  /// In en, this message translates to:
  /// **'Requests ({count})'**
  String sdocRequestsCount(int count);

  /// No description provided for @sdocClearanceApprovedSnack.
  ///
  /// In en, this message translates to:
  /// **'Sports clearance approved'**
  String get sdocClearanceApprovedSnack;

  /// No description provided for @sdocSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get sdocSendMessage;

  /// No description provided for @sdocMedicalAlert.
  ///
  /// In en, this message translates to:
  /// **'Medical alert'**
  String get sdocMedicalAlert;

  /// No description provided for @sdocReferralNotice.
  ///
  /// In en, this message translates to:
  /// **'Referral notice'**
  String get sdocReferralNotice;

  /// No description provided for @sdocLeaveNotice.
  ///
  /// In en, this message translates to:
  /// **'Leave notice'**
  String get sdocLeaveNotice;

  /// No description provided for @sdocChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get sdocChannel;

  /// No description provided for @sdocSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get sdocSms;

  /// No description provided for @sdocMessageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get sdocMessageSent;

  /// No description provided for @sdocCommunicationLogCount.
  ///
  /// In en, this message translates to:
  /// **'Communication log ({count})'**
  String sdocCommunicationLogCount(int count);

  /// No description provided for @sdocCouldNotLoadReports.
  ///
  /// In en, this message translates to:
  /// **'Could not load reports'**
  String get sdocCouldNotLoadReports;

  /// No description provided for @sdocSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get sdocSummary;

  /// No description provided for @sdocReportsSummary.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits: {visits} · Sick bay: {sickBay} · Referrals: {referrals} · Emergencies: {emergencies} · Profiles: {profiles} · Chronic: {chronic}'**
  String sdocReportsSummary(String visits, String sickBay, String referrals,
      String emergencies, String profiles, String chronic);

  /// No description provided for @sdocAvailableReports.
  ///
  /// In en, this message translates to:
  /// **'Available reports'**
  String get sdocAvailableReports;

  /// No description provided for @sdocDailyClinicReport.
  ///
  /// In en, this message translates to:
  /// **'Daily clinic report'**
  String get sdocDailyClinicReport;

  /// No description provided for @sdocSickBayOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Sick bay occupancy'**
  String get sdocSickBayOccupancy;

  /// No description provided for @sdocMonthlyReferrals.
  ///
  /// In en, this message translates to:
  /// **'Monthly referrals'**
  String get sdocMonthlyReferrals;

  /// No description provided for @sdocEmergencyCasesReport.
  ///
  /// In en, this message translates to:
  /// **'Emergency cases'**
  String get sdocEmergencyCasesReport;

  /// No description provided for @sdocScreeningsVaccination.
  ///
  /// In en, this message translates to:
  /// **'Health screenings & vaccination coverage'**
  String get sdocScreeningsVaccination;

  /// No description provided for @sdocChronicDiseaseAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Chronic disease analysis'**
  String get sdocChronicDiseaseAnalysis;

  /// No description provided for @snurVisitsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register and close student clinic visits'**
  String get snurVisitsPageSubtitle;

  /// No description provided for @snurRegisterVisit.
  ///
  /// In en, this message translates to:
  /// **'Register visit'**
  String get snurRegisterVisit;

  /// No description provided for @snurClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get snurClose;

  /// No description provided for @snurClinicVisitDialog.
  ///
  /// In en, this message translates to:
  /// **'Clinic visit'**
  String get snurClinicVisitDialog;

  /// No description provided for @snurComplaintSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Complaint / symptoms'**
  String get snurComplaintSymptoms;

  /// No description provided for @snurVisitRegistered.
  ///
  /// In en, this message translates to:
  /// **'Visit registered'**
  String get snurVisitRegistered;

  /// No description provided for @snurVisitClosed.
  ///
  /// In en, this message translates to:
  /// **'Visit closed'**
  String get snurVisitClosed;

  /// No description provided for @snurSickBayPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Students admitted for observation'**
  String get snurSickBayPageSubtitle;

  /// No description provided for @snurAdmitPatient.
  ///
  /// In en, this message translates to:
  /// **'Admit patient'**
  String get snurAdmitPatient;

  /// No description provided for @snurSickBayAdmission.
  ///
  /// In en, this message translates to:
  /// **'Sick bay admission'**
  String get snurSickBayAdmission;

  /// No description provided for @snurCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get snurCondition;

  /// No description provided for @snurPatientAdmitted.
  ///
  /// In en, this message translates to:
  /// **'Patient admitted'**
  String get snurPatientAdmitted;

  /// No description provided for @snurMedicationPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Administration log'**
  String get snurMedicationPageSubtitle;

  /// No description provided for @snurAdminister.
  ///
  /// In en, this message translates to:
  /// **'Administer'**
  String get snurAdminister;

  /// No description provided for @snurAdministerMedication.
  ///
  /// In en, this message translates to:
  /// **'Administer medication'**
  String get snurAdministerMedication;

  /// No description provided for @snurMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get snurMedication;

  /// No description provided for @snurDosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get snurDosage;

  /// No description provided for @snurMedicationLogged.
  ///
  /// In en, this message translates to:
  /// **'Medication logged'**
  String get snurMedicationLogged;

  /// No description provided for @snurHealthProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Health profiles'**
  String get snurHealthProfilesTitle;

  /// No description provided for @snurHealthProfilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Student medical records overview'**
  String get snurHealthProfilesSubtitle;

  /// No description provided for @snurReferralsTitle.
  ///
  /// In en, this message translates to:
  /// **'Referrals'**
  String get snurReferralsTitle;

  /// No description provided for @snurReferralsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'External hospital or specialist referrals'**
  String get snurReferralsPageSubtitle;

  /// No description provided for @snurDraftReferral.
  ///
  /// In en, this message translates to:
  /// **'Draft referral'**
  String get snurDraftReferral;

  /// No description provided for @snurMedicalReferral.
  ///
  /// In en, this message translates to:
  /// **'Medical referral'**
  String get snurMedicalReferral;

  /// No description provided for @snurHospitalClinic.
  ///
  /// In en, this message translates to:
  /// **'Hospital / clinic'**
  String get snurHospitalClinic;

  /// No description provided for @snurReferralDrafted.
  ///
  /// In en, this message translates to:
  /// **'Referral drafted'**
  String get snurReferralDrafted;

  /// No description provided for @snurMedicalLeavePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sick leave recommendations'**
  String get snurMedicalLeavePageSubtitle;

  /// No description provided for @snurDraftLeave.
  ///
  /// In en, this message translates to:
  /// **'Draft leave'**
  String get snurDraftLeave;

  /// No description provided for @snurDaysRecommended.
  ///
  /// In en, this message translates to:
  /// **'Days recommended'**
  String get snurDaysRecommended;

  /// No description provided for @snurLeaveDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Leave draft saved'**
  String get snurLeaveDraftSaved;

  /// No description provided for @snurChronicPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Chronic conditions'**
  String get snurChronicPageTitle;

  /// No description provided for @snurChronicPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Long-term health conditions on file'**
  String get snurChronicPageSubtitle;

  /// No description provided for @snurEmergenciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergencies'**
  String get snurEmergenciesTitle;

  /// No description provided for @snurEmergenciesPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Critical health incidents'**
  String get snurEmergenciesPageSubtitle;

  /// No description provided for @snurRecordEmergency.
  ///
  /// In en, this message translates to:
  /// **'Record emergency'**
  String get snurRecordEmergency;

  /// No description provided for @snurHealthEmergency.
  ///
  /// In en, this message translates to:
  /// **'Health emergency'**
  String get snurHealthEmergency;

  /// No description provided for @snurDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get snurDescription;

  /// No description provided for @snurEmergencyRecorded.
  ///
  /// In en, this message translates to:
  /// **'Emergency recorded'**
  String get snurEmergencyRecorded;

  /// No description provided for @snurCommunicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Communications'**
  String get snurCommunicationsTitle;

  /// No description provided for @snurCommunicationsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Parent health notifications'**
  String get snurCommunicationsPageSubtitle;

  /// No description provided for @snurNotifyParent.
  ///
  /// In en, this message translates to:
  /// **'Notify parent'**
  String get snurNotifyParent;

  /// No description provided for @snurNotificationSent.
  ///
  /// In en, this message translates to:
  /// **'Notification sent'**
  String get snurNotificationSent;

  /// No description provided for @snurKpiVisitsToday.
  ///
  /// In en, this message translates to:
  /// **'Visits today'**
  String get snurKpiVisitsToday;

  /// No description provided for @snurKpiSickBayCount.
  ///
  /// In en, this message translates to:
  /// **'Sick bay'**
  String get snurKpiSickBayCount;

  /// No description provided for @snurKpiEmergenciesCount.
  ///
  /// In en, this message translates to:
  /// **'Emergencies'**
  String get snurKpiEmergenciesCount;

  /// No description provided for @snurKpiMedicationDoses.
  ///
  /// In en, this message translates to:
  /// **'Medication doses'**
  String get snurKpiMedicationDoses;

  /// No description provided for @rwkEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Records will appear here once created.'**
  String get rwkEmptyHint;

  /// No description provided for @tasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksTitle;

  /// No description provided for @couldNotLoadSummary.
  ///
  /// In en, this message translates to:
  /// **'Could not load summary'**
  String get couldNotLoadSummary;

  /// No description provided for @couldNotLoadTab.
  ///
  /// In en, this message translates to:
  /// **'Could not load {tab}'**
  String couldNotLoadTab(String tab);

  /// No description provided for @noTabYet.
  ///
  /// In en, this message translates to:
  /// **'No {tab} yet'**
  String noTabYet(String tab);

  /// No description provided for @noTabFound.
  ///
  /// In en, this message translates to:
  /// **'No {tab} found'**
  String noTabFound(String tab);

  /// No description provided for @recordsWillAppearOnceCreated.
  ///
  /// In en, this message translates to:
  /// **'Records will appear once created.'**
  String get recordsWillAppearOnceCreated;

  /// No description provided for @noRecordsMatchAccess.
  ///
  /// In en, this message translates to:
  /// **'No records match your access level.'**
  String get noRecordsMatchAccess;

  /// No description provided for @openFromModuleMenu.
  ///
  /// In en, this message translates to:
  /// **'Open from the module menu.'**
  String get openFromModuleMenu;

  /// No description provided for @goBackLabel.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBackLabel;

  /// No description provided for @rwkEmptyActionHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Use the action button to add one.'**
  String get rwkEmptyActionHint;

  /// No description provided for @setSecSchoolTitle.
  ///
  /// In en, this message translates to:
  /// **'School settings'**
  String get setSecSchoolTitle;

  /// No description provided for @setSecAcademicTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic settings'**
  String get setSecAcademicTitle;

  /// No description provided for @setSecFinanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance settings'**
  String get setSecFinanceTitle;

  /// No description provided for @setSecAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance settings'**
  String get setSecAttendanceTitle;

  /// No description provided for @setSecBoardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding settings'**
  String get setSecBoardingTitle;

  /// No description provided for @setSecTransportTitle.
  ///
  /// In en, this message translates to:
  /// **'Transport settings'**
  String get setSecTransportTitle;

  /// No description provided for @setSecHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Health settings'**
  String get setSecHealthTitle;

  /// No description provided for @setSecCommunicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Communication settings'**
  String get setSecCommunicationTitle;

  /// No description provided for @setSecSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security settings'**
  String get setSecSecurityTitle;

  /// No description provided for @setSecSystemTitle.
  ///
  /// In en, this message translates to:
  /// **'System settings'**
  String get setSecSystemTitle;

  /// No description provided for @setSecBrandingTitle.
  ///
  /// In en, this message translates to:
  /// **'Branding settings'**
  String get setSecBrandingTitle;

  /// No description provided for @setSecInstitutionTitle.
  ///
  /// In en, this message translates to:
  /// **'Institution settings'**
  String get setSecInstitutionTitle;

  /// No description provided for @setLinkAdminConsoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin console'**
  String get setLinkAdminConsoleTitle;

  /// No description provided for @setLinkAdminConsoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Identity, institution scope, staff access'**
  String get setLinkAdminConsoleSubtitle;

  /// No description provided for @setLinkStaffAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts'**
  String get setLinkStaffAccountsTitle;

  /// No description provided for @setLinkStaffAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Roles, MFA posture, access reviews'**
  String get setLinkStaffAccountsSubtitle;

  /// No description provided for @setLinkDataImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Data import center'**
  String get setLinkDataImportTitle;

  /// No description provided for @setLinkDataImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Students, staff, parents, fees CSV/Excel'**
  String get setLinkDataImportSubtitle;

  /// No description provided for @setLinkOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Onboarding wizard'**
  String get setLinkOnboardingTitle;

  /// No description provided for @setLinkOnboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pilot school go-live checklist'**
  String get setLinkOnboardingSubtitle;

  /// No description provided for @setLinkAcademicStructureTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic structure'**
  String get setLinkAcademicStructureTitle;

  /// No description provided for @setLinkAcademicStructureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Classes, subjects, academic year'**
  String get setLinkAcademicStructureSubtitle;

  /// No description provided for @setLinkTimetableEngineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timetable engine'**
  String get setLinkTimetableEngineTitle;

  /// No description provided for @setLinkTimetableEngineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Schedules and period rules'**
  String get setLinkTimetableEngineSubtitle;

  /// No description provided for @setLinkExaminationSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Examination setup'**
  String get setLinkExaminationSetupTitle;

  /// No description provided for @setLinkExaminationSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exams, grading, results'**
  String get setLinkExaminationSetupSubtitle;

  /// No description provided for @setLinkFeeStructuresTitle.
  ///
  /// In en, this message translates to:
  /// **'Fee structures'**
  String get setLinkFeeStructuresTitle;

  /// No description provided for @setLinkFeeStructuresSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices, balances, collections'**
  String get setLinkFeeStructuresSubtitle;

  /// No description provided for @setLinkPaymentGatewayTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment gateway'**
  String get setLinkPaymentGatewayTitle;

  /// No description provided for @setLinkPaymentGatewaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'M-Pesa and receipt policies'**
  String get setLinkPaymentGatewaySubtitle;

  /// No description provided for @setLinkAttendanceRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance register'**
  String get setLinkAttendanceRegisterTitle;

  /// No description provided for @setLinkAttendanceRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily roll call configuration'**
  String get setLinkAttendanceRegisterSubtitle;

  /// No description provided for @setLinkBoardingOpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding operations'**
  String get setLinkBoardingOpsTitle;

  /// No description provided for @setLinkBoardingOpsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dorms, occupancy, movement'**
  String get setLinkBoardingOpsSubtitle;

  /// No description provided for @setLinkFleetRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet & routes'**
  String get setLinkFleetRoutesTitle;

  /// No description provided for @setLinkFleetRoutesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles, drivers, assignments'**
  String get setLinkFleetRoutesSubtitle;

  /// No description provided for @setLinkClinicOpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic operations'**
  String get setLinkClinicOpsTitle;

  /// No description provided for @setLinkClinicOpsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visits, medication workflows'**
  String get setLinkClinicOpsSubtitle;

  /// No description provided for @setLinkCommunicationCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Communication center'**
  String get setLinkCommunicationCenterTitle;

  /// No description provided for @setLinkCommunicationCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements, messaging, templates'**
  String get setLinkCommunicationCenterSubtitle;

  /// No description provided for @setLinkWorkflowPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Workflow policy'**
  String get setLinkWorkflowPolicyTitle;

  /// No description provided for @setLinkWorkflowPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'SLA, escalation, notification channels'**
  String get setLinkWorkflowPolicySubtitle;

  /// No description provided for @setLinkComplianceCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Compliance center'**
  String get setLinkComplianceCenterTitle;

  /// No description provided for @setLinkComplianceCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Audit logs and activity review'**
  String get setLinkComplianceCenterSubtitle;

  /// No description provided for @setLinkWorkflowAutomationTitle.
  ///
  /// In en, this message translates to:
  /// **'Workflow automation'**
  String get setLinkWorkflowAutomationTitle;

  /// No description provided for @setLinkWorkflowAutomationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approval pipelines and SLA profiles'**
  String get setLinkWorkflowAutomationSubtitle;

  /// No description provided for @setLinkAutomationRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Automation rules'**
  String get setLinkAutomationRulesTitle;

  /// No description provided for @setLinkAutomationRulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled automation audit'**
  String get setLinkAutomationRulesSubtitle;

  /// No description provided for @setLinkSchoolProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'School profile'**
  String get setLinkSchoolProfileTitle;

  /// No description provided for @setLinkAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance & theme'**
  String get setLinkAppearanceTitle;

  /// No description provided for @setLinkSchoolBrandColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand & appearance'**
  String get setLinkSchoolBrandColorsTitle;

  /// No description provided for @setLinkSchoolProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name, contact, published details'**
  String get setLinkSchoolProfileSubtitle;

  /// No description provided for @setLinkInstitutionSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Institution setup'**
  String get setLinkInstitutionSetupTitle;

  /// No description provided for @setLinkInstitutionSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profile, academic levels, classes, and modules for this school'**
  String get setLinkInstitutionSetupSubtitle;

  /// No description provided for @setLinkInstitutionStructureTitle.
  ///
  /// In en, this message translates to:
  /// **'Structure & modules'**
  String get setLinkInstitutionStructureTitle;

  /// No description provided for @setLinkInstitutionStructureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Primary/secondary bands, boarding, transport, health'**
  String get setLinkInstitutionStructureSubtitle;

  /// No description provided for @setInstitutionSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Institution setup'**
  String get setInstitutionSetupTitle;

  /// No description provided for @setInstitutionSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Platform administration — configure each school from Schools'**
  String get setInstitutionSetupSubtitle;

  /// No description provided for @setPlatformManagedSchoolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Platform manages your school'**
  String get setPlatformManagedSchoolsTitle;

  /// No description provided for @setPlatformManagedSchoolsHint.
  ///
  /// In en, this message translates to:
  /// **'Kimara Islamic Centre is the administrator for all schools. Profile, logo, structure, and modules are configured by the platform. Your school team runs day-to-day operations from the admin console and role workspaces.'**
  String get setPlatformManagedSchoolsHint;

  /// No description provided for @setInstitutionProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit institution profile'**
  String get setInstitutionProfileTitle;

  /// No description provided for @setInstitutionProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update name, contact, and location details'**
  String get setInstitutionProfileSubtitle;

  /// No description provided for @setInstitutionEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get setInstitutionEditProfile;

  /// No description provided for @setInstitutionSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get setInstitutionSaveProfile;

  /// No description provided for @setInstitutionProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Institution profile updated'**
  String get setInstitutionProfileSaved;

  /// No description provided for @setInstitutionLogoTitle.
  ///
  /// In en, this message translates to:
  /// **'School logo'**
  String get setInstitutionLogoTitle;

  /// No description provided for @setInstitutionLogoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload your school logo for reports, staff forms, login screen, and other documents.'**
  String get setInstitutionLogoSubtitle;

  /// No description provided for @setInstitutionLogoUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload logo'**
  String get setInstitutionLogoUpload;

  /// No description provided for @setInstitutionLogoReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace logo'**
  String get setInstitutionLogoReplace;

  /// No description provided for @setInstitutionLogoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove logo'**
  String get setInstitutionLogoRemove;

  /// No description provided for @setInstitutionLogoSaved.
  ///
  /// In en, this message translates to:
  /// **'School logo updated'**
  String get setInstitutionLogoSaved;

  /// No description provided for @setInstitutionLogoRemoved.
  ///
  /// In en, this message translates to:
  /// **'School logo removed'**
  String get setInstitutionLogoRemoved;

  /// No description provided for @setInstitutionRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get setInstitutionRegion;

  /// No description provided for @setInstitutionDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get setInstitutionDistrict;

  /// No description provided for @setInstitutionWard.
  ///
  /// In en, this message translates to:
  /// **'Ward'**
  String get setInstitutionWard;

  /// No description provided for @setInstitutionAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get setInstitutionAddress;

  /// No description provided for @setInstitutionAcademicBandsTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic levels'**
  String get setInstitutionAcademicBandsTitle;

  /// No description provided for @setInstitutionAcademicBandsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable or disable pre-primary, primary, secondary, and A-level bands'**
  String get setInstitutionAcademicBandsSubtitle;

  /// No description provided for @setInstitutionPrePrimary.
  ///
  /// In en, this message translates to:
  /// **'Pre-primary'**
  String get setInstitutionPrePrimary;

  /// No description provided for @setInstitutionPrePrimarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Baby class, nursery, and kindergarten'**
  String get setInstitutionPrePrimarySubtitle;

  /// No description provided for @setInstitutionPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get setInstitutionPrimary;

  /// No description provided for @setInstitutionPrimarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Standard 1 through 7'**
  String get setInstitutionPrimarySubtitle;

  /// No description provided for @setInstitutionSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary'**
  String get setInstitutionSecondary;

  /// No description provided for @setInstitutionSecondarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Form 1 through Form 4 (O-Level)'**
  String get setInstitutionSecondarySubtitle;

  /// No description provided for @setInstitutionALevel.
  ///
  /// In en, this message translates to:
  /// **'A-Level'**
  String get setInstitutionALevel;

  /// No description provided for @setInstitutionALevelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Form 5 and Form 6'**
  String get setInstitutionALevelSubtitle;

  /// No description provided for @setInstitutionAcademicBandRequired.
  ///
  /// In en, this message translates to:
  /// **'Enable at least one academic level'**
  String get setInstitutionAcademicBandRequired;

  /// No description provided for @setLinkInstitutionMonitoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Institution monitoring'**
  String get setLinkInstitutionMonitoringTitle;

  /// No description provided for @setLinkInstitutionMonitoringSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Health, modules, governance'**
  String get setLinkInstitutionMonitoringSubtitle;

  /// No description provided for @setLinkServiceHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Service health'**
  String get setLinkServiceHealthTitle;

  /// No description provided for @setLinkServiceHealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'API liveness, readiness, Prometheus metrics'**
  String get setLinkServiceHealthSubtitle;

  /// No description provided for @setLinkApiDocsTitle.
  ///
  /// In en, this message translates to:
  /// **'API documentation'**
  String get setLinkApiDocsTitle;

  /// No description provided for @setLinkApiDocsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'OpenAPI 3.0 — public endpoints'**
  String get setLinkApiDocsSubtitle;

  /// No description provided for @setApiDocsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'API documentation'**
  String get setApiDocsDialogTitle;

  /// No description provided for @setCopyUrl.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get setCopyUrl;

  /// No description provided for @setClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get setClose;

  /// No description provided for @setApiDocsCopied.
  ///
  /// In en, this message translates to:
  /// **'API docs URL copied — open in browser'**
  String get setApiDocsCopied;

  /// No description provided for @execTitle.
  ///
  /// In en, this message translates to:
  /// **'Executive command center'**
  String get execTitle;

  /// No description provided for @execAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Executive access required'**
  String get execAccessRequired;

  /// No description provided for @execAccessRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Available to school director, headmaster, and administration roles.'**
  String get execAccessRequiredBody;

  /// No description provided for @execGoToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Go to dashboard'**
  String get execGoToDashboard;

  /// No description provided for @execCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load executive data'**
  String get execCouldNotLoad;

  /// No description provided for @execDirectorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enrollment · finance · academic performance · risks'**
  String get execDirectorSubtitle;

  /// No description provided for @execAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get execAnalytics;

  /// No description provided for @execHeadmasterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'School operations snapshot'**
  String get execHeadmasterSubtitle;

  /// No description provided for @execHeadmasterHome.
  ///
  /// In en, this message translates to:
  /// **'Headmaster home'**
  String get execHeadmasterHome;

  /// No description provided for @execAdminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Institution operations and risk posture'**
  String get execAdminSubtitle;

  /// No description provided for @execAdminConsole.
  ///
  /// In en, this message translates to:
  /// **'Admin console'**
  String get execAdminConsole;

  /// No description provided for @notifPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts, messages, and school-wide updates'**
  String get notifPageSubtitle;

  /// No description provided for @notifStatUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notifStatUnread;

  /// No description provided for @notifStatAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get notifStatAlerts;

  /// No description provided for @notifStatHighPriority.
  ///
  /// In en, this message translates to:
  /// **'High priority'**
  String get notifStatHighPriority;

  /// No description provided for @notifCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications'**
  String get notifCouldNotLoad;

  /// No description provided for @notifInboxClear.
  ///
  /// In en, this message translates to:
  /// **'Inbox clear'**
  String get notifInboxClear;

  /// No description provided for @notifNoMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'No notifications match this filter.'**
  String get notifNoMatchFilter;

  /// No description provided for @notifFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notifFallbackTitle;

  /// No description provided for @onbWizardTitle.
  ///
  /// In en, this message translates to:
  /// **'School onboarding wizard'**
  String get onbWizardTitle;

  /// No description provided for @onbWizardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total} · {percent}% complete'**
  String onbWizardSubtitle(int step, int total, int percent);

  /// No description provided for @onbOpenStep.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String onbOpenStep(String title);

  /// No description provided for @onbMarkComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark this step complete'**
  String get onbMarkComplete;

  /// No description provided for @onbPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get onbPrevious;

  /// No description provided for @onbNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get onbNextStep;

  /// No description provided for @onbFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish onboarding'**
  String get onbFinish;

  /// No description provided for @onbAllSteps.
  ///
  /// In en, this message translates to:
  /// **'All steps'**
  String get onbAllSteps;

  /// No description provided for @onbStepProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'School profile'**
  String get onbStepProfileTitle;

  /// No description provided for @onbStepProfileDesc.
  ///
  /// In en, this message translates to:
  /// **'Institution name, contact, and timezone'**
  String get onbStepProfileDesc;

  /// No description provided for @onbStepBrandingTitle.
  ///
  /// In en, this message translates to:
  /// **'Branding'**
  String get onbStepBrandingTitle;

  /// No description provided for @onbStepBrandingDesc.
  ///
  /// In en, this message translates to:
  /// **'Logo, colors, and published school identity'**
  String get onbStepBrandingDesc;

  /// No description provided for @onbStepAcademicYearTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get onbStepAcademicYearTitle;

  /// No description provided for @onbStepAcademicYearDesc.
  ///
  /// In en, this message translates to:
  /// **'Create and activate the current academic year'**
  String get onbStepAcademicYearDesc;

  /// No description provided for @onbStepClassesTitle.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get onbStepClassesTitle;

  /// No description provided for @onbStepClassesDesc.
  ///
  /// In en, this message translates to:
  /// **'Define levels, classes, and streams'**
  String get onbStepClassesDesc;

  /// No description provided for @onbStepStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get onbStepStaffTitle;

  /// No description provided for @onbStepStaffDesc.
  ///
  /// In en, this message translates to:
  /// **'Provision teacher and officer accounts'**
  String get onbStepStaffDesc;

  /// No description provided for @onbStepParentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get onbStepParentsTitle;

  /// No description provided for @onbStepParentsDesc.
  ///
  /// In en, this message translates to:
  /// **'Import parent portal accounts'**
  String get onbStepParentsDesc;

  /// No description provided for @onbStepStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get onbStepStudentsTitle;

  /// No description provided for @onbStepStudentsDesc.
  ///
  /// In en, this message translates to:
  /// **'Batch Excel admission with guardian contacts'**
  String get onbStepStudentsDesc;

  /// No description provided for @onbStepFeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get onbStepFeesTitle;

  /// No description provided for @onbStepFeesDesc.
  ///
  /// In en, this message translates to:
  /// **'Fee structures and billing readiness'**
  String get onbStepFeesDesc;

  /// No description provided for @onbStepVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get onbStepVerificationTitle;

  /// No description provided for @onbStepVerificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Run staging validation and UAT packs'**
  String get onbStepVerificationDesc;

  /// No description provided for @onbStepGoLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Go live'**
  String get onbStepGoLiveTitle;

  /// No description provided for @onbStepGoLiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Production checklist and executive sign-off'**
  String get onbStepGoLiveDesc;

  /// No description provided for @impCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Data import center'**
  String get impCenterTitle;

  /// No description provided for @impCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'CSV and Excel imports with validation, preview, and error reports'**
  String get impCenterSubtitle;

  /// No description provided for @impOnboardingWizard.
  ///
  /// In en, this message translates to:
  /// **'Onboarding wizard'**
  String get impOnboardingWizard;

  /// No description provided for @impStudentsExcelTitle.
  ///
  /// In en, this message translates to:
  /// **'Students (Excel)'**
  String get impStudentsExcelTitle;

  /// No description provided for @impStudentsExcelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Full batch registration with parent contact columns — server-side validation'**
  String get impStudentsExcelSubtitle;

  /// No description provided for @impOpenStudentBatch.
  ///
  /// In en, this message translates to:
  /// **'Open student batch import'**
  String get impOpenStudentBatch;

  /// No description provided for @impSingleAdmission.
  ///
  /// In en, this message translates to:
  /// **'Single admission'**
  String get impSingleAdmission;

  /// No description provided for @impStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff import'**
  String get impStaffTitle;

  /// No description provided for @impStaffDesc.
  ///
  /// In en, this message translates to:
  /// **'Creates staff logins via POST /api/v1/school/users. Rollback deletes created accounts.'**
  String get impStaffDesc;

  /// No description provided for @impParentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parents import'**
  String get impParentsTitle;

  /// No description provided for @impParentsDesc.
  ///
  /// In en, this message translates to:
  /// **'Creates parent portal logins. Link children via student batch parent columns or admin assignment.'**
  String get impParentsDesc;

  /// No description provided for @impFeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fee structures import'**
  String get impFeesTitle;

  /// No description provided for @impFeesDesc.
  ///
  /// In en, this message translates to:
  /// **'Requires MySQL billing (USE_MYSQL_REPOSITORIES=true).'**
  String get impFeesDesc;

  /// No description provided for @impClassesSubjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Classes & subjects'**
  String get impClassesSubjectsTitle;

  /// No description provided for @impClassesSubjectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use institution settings or the academic master module'**
  String get impClassesSubjectsSubtitle;

  /// No description provided for @impInstitutionSettings.
  ///
  /// In en, this message translates to:
  /// **'Institution settings'**
  String get impInstitutionSettings;

  /// No description provided for @impAcademicMaster.
  ///
  /// In en, this message translates to:
  /// **'Academic master'**
  String get impAcademicMaster;

  /// No description provided for @impErrEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'email required'**
  String get impErrEmailRequired;

  /// No description provided for @impErrFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'fullName required'**
  String get impErrFullNameRequired;

  /// No description provided for @impErrRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'role required'**
  String get impErrRoleRequired;

  /// No description provided for @impErrNameRequired.
  ///
  /// In en, this message translates to:
  /// **'name required'**
  String get impErrNameRequired;

  /// No description provided for @impErrAmountNumeric.
  ///
  /// In en, this message translates to:
  /// **'amountTzs must be numeric'**
  String get impErrAmountNumeric;

  /// No description provided for @impDownloadTemplate.
  ///
  /// In en, this message translates to:
  /// **'Download CSV template'**
  String get impDownloadTemplate;

  /// No description provided for @impCopyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Copy CSV template'**
  String get impCopyTemplate;

  /// No description provided for @impSelectCsv.
  ///
  /// In en, this message translates to:
  /// **'Select CSV'**
  String get impSelectCsv;

  /// No description provided for @impImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get impImporting;

  /// No description provided for @impImportRows.
  ///
  /// In en, this message translates to:
  /// **'Import {count} rows'**
  String impImportRows(int count);

  /// No description provided for @impRollbackBatch.
  ///
  /// In en, this message translates to:
  /// **'Rollback batch'**
  String get impRollbackBatch;

  /// No description provided for @impPreviewSummary.
  ///
  /// In en, this message translates to:
  /// **'Preview: {rows} rows · Validated errors: {errors}'**
  String impPreviewSummary(int rows, int errors);

  /// No description provided for @impResultSummary.
  ///
  /// In en, this message translates to:
  /// **'Result: {ok} succeeded, {fail} failed'**
  String impResultSummary(int ok, int fail);

  /// No description provided for @impErrorReport.
  ///
  /// In en, this message translates to:
  /// **'Error report'**
  String get impErrorReport;

  /// No description provided for @impMoreErrors.
  ///
  /// In en, this message translates to:
  /// **'… and {count} more'**
  String impMoreErrors(int count);

  /// No description provided for @impShowingFirstRows.
  ///
  /// In en, this message translates to:
  /// **'Showing first 5 of {total} rows'**
  String impShowingFirstRows(int total);

  /// No description provided for @impExcelUseBatch.
  ///
  /// In en, this message translates to:
  /// **'Excel rows: use Students batch (.xlsx) import or save as CSV for this panel.'**
  String get impExcelUseBatch;

  /// No description provided for @impRowError.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: {error}'**
  String impRowError(int row, String error);

  /// No description provided for @impRollbackAttempted.
  ///
  /// In en, this message translates to:
  /// **'Rollback attempted for tracked records'**
  String get impRollbackAttempted;

  /// No description provided for @impTemplateCopied.
  ///
  /// In en, this message translates to:
  /// **'CSV template copied to clipboard'**
  String get impTemplateCopied;

  /// No description provided for @impTemplateDownloaded.
  ///
  /// In en, this message translates to:
  /// **'CSV template downloaded'**
  String get impTemplateDownloaded;

  /// No description provided for @catAreaFinanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get catAreaFinanceTitle;

  /// No description provided for @catAreaFinanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fees, invoices, collections, and receipts'**
  String get catAreaFinanceSubtitle;

  /// No description provided for @catAreaAcademicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get catAreaAcademicsTitle;

  /// No description provided for @catAreaAcademicsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Classes, subjects, timetable, attendance, and exams'**
  String get catAreaAcademicsSubtitle;

  /// No description provided for @catAreaStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get catAreaStudentsTitle;

  /// No description provided for @catAreaStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Admissions, directory, and student records'**
  String get catAreaStudentsSubtitle;

  /// No description provided for @catAreaSystem_ownerTitle.
  ///
  /// In en, this message translates to:
  /// **'System owner'**
  String get catAreaSystem_ownerTitle;

  /// No description provided for @catAreaSystem_ownerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Institution configuration and platform health'**
  String get catAreaSystem_ownerSubtitle;

  /// No description provided for @catAreaBoardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding'**
  String get catAreaBoardingTitle;

  /// No description provided for @catAreaBoardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hostels, rooms, and allocations'**
  String get catAreaBoardingSubtitle;

  /// No description provided for @catAreaHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catAreaHealthTitle;

  /// No description provided for @catAreaHealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic and medical records'**
  String get catAreaHealthSubtitle;

  /// No description provided for @catAreaSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get catAreaSecurityTitle;

  /// No description provided for @catAreaSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gate passes and visitors'**
  String get catAreaSecuritySubtitle;

  /// No description provided for @catAreaTransportTitle.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catAreaTransportTitle;

  /// No description provided for @catAreaTransportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet and routes'**
  String get catAreaTransportSubtitle;

  /// No description provided for @catAreaKitchenTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get catAreaKitchenTitle;

  /// No description provided for @catAreaKitchenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meals and inventory'**
  String get catAreaKitchenSubtitle;

  /// No description provided for @catAreaDisciplineTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get catAreaDisciplineTitle;

  /// No description provided for @catAreaDisciplineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Conduct and incidents'**
  String get catAreaDisciplineSubtitle;

  /// No description provided for @catAreaParentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get catAreaParentsTitle;

  /// No description provided for @catAreaParentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guardians and family links'**
  String get catAreaParentsSubtitle;

  /// No description provided for @catAreaHrTitle.
  ///
  /// In en, this message translates to:
  /// **'Human resources'**
  String get catAreaHrTitle;

  /// No description provided for @catAreaHrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Employees, payroll, leave, and attendance'**
  String get catAreaHrSubtitle;

  /// No description provided for @catAreaWorkflowTitle.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get catAreaWorkflowTitle;

  /// No description provided for @catAreaWorkflowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approvals and requests'**
  String get catAreaWorkflowSubtitle;

  /// No description provided for @catSubFinance_pending_admissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending fee assignment'**
  String get catSubFinance_pending_admissionsLabel;

  /// No description provided for @catSubFinance_pending_admissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept students & assign installments'**
  String get catSubFinance_pending_admissionsSubtitle;

  /// No description provided for @catSubFinance_invoicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Fee collection'**
  String get catSubFinance_invoicesLabel;

  /// No description provided for @catSubFinance_invoicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices and outstanding balances'**
  String get catSubFinance_invoicesSubtitle;

  /// No description provided for @catSubFinance_paymentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get catSubFinance_paymentsLabel;

  /// No description provided for @catSubFinance_paymentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cash, mobile money, bank transfer'**
  String get catSubFinance_paymentsSubtitle;

  /// No description provided for @catSubFinance_categoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Fee categories'**
  String get catSubFinance_categoriesLabel;

  /// No description provided for @catSubFinance_categoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tuition, transport, boarding fees'**
  String get catSubFinance_categoriesSubtitle;

  /// No description provided for @catSubFinance_scholarshipsLabel.
  ///
  /// In en, this message translates to:
  /// **'Scholarships & waivers'**
  String get catSubFinance_scholarshipsLabel;

  /// No description provided for @catSubFinance_scholarshipsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discounts applied during billing'**
  String get catSubFinance_scholarshipsSubtitle;

  /// No description provided for @catSubFinance_billing_runsLabel.
  ///
  /// In en, this message translates to:
  /// **'Billing runs'**
  String get catSubFinance_billing_runsLabel;

  /// No description provided for @catSubFinance_billing_runsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate term invoices'**
  String get catSubFinance_billing_runsSubtitle;

  /// No description provided for @catSubFinance_journalLabel.
  ///
  /// In en, this message translates to:
  /// **'General ledger'**
  String get catSubFinance_journalLabel;

  /// No description provided for @catSubFinance_journalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Posted journal entries'**
  String get catSubFinance_journalSubtitle;

  /// No description provided for @catSubFinance_chart_of_accountsLabel.
  ///
  /// In en, this message translates to:
  /// **'Chart of accounts'**
  String get catSubFinance_chart_of_accountsLabel;

  /// No description provided for @catSubFinance_chart_of_accountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ledger account codes'**
  String get catSubFinance_chart_of_accountsSubtitle;

  /// No description provided for @catSubReportsLabel.
  ///
  /// In en, this message translates to:
  /// **'Fee reports'**
  String get catSubReportsLabel;

  /// No description provided for @catSubReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Collection and defaulter reports'**
  String get catSubReportsSubtitle;

  /// No description provided for @catSubAcademics_pending_admissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending admissions'**
  String get catSubAcademics_pending_admissionsLabel;

  /// No description provided for @catSubAcademics_pending_admissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept students and assign class & stream'**
  String get catSubAcademics_pending_admissionsSubtitle;

  /// No description provided for @catSubAcademics_studentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Student academic management'**
  String get catSubAcademics_studentsLabel;

  /// No description provided for @catSubAcademics_studentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profiles, placement, transfers, report cards'**
  String get catSubAcademics_studentsSubtitle;

  /// No description provided for @catSubAcademics_academic_yearLabel.
  ///
  /// In en, this message translates to:
  /// **'Academic year & terms'**
  String get catSubAcademics_academic_yearLabel;

  /// No description provided for @catSubAcademics_academic_yearSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Years, terms, open/close/lock'**
  String get catSubAcademics_academic_yearSubtitle;

  /// No description provided for @catSubAcademics_classesLabel.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get catSubAcademics_classesLabel;

  /// No description provided for @catSubAcademics_classesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sections and class teachers'**
  String get catSubAcademics_classesSubtitle;

  /// No description provided for @catSubAcademics_curriculumLabel.
  ///
  /// In en, this message translates to:
  /// **'Curriculum & subjects'**
  String get catSubAcademics_curriculumLabel;

  /// No description provided for @catSubAcademics_curriculumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subjects, categories, compulsory/elective'**
  String get catSubAcademics_curriculumSubtitle;

  /// No description provided for @catSubAcademics_subjectsLabel.
  ///
  /// In en, this message translates to:
  /// **'Subjects catalog'**
  String get catSubAcademics_subjectsLabel;

  /// No description provided for @catSubAcademics_subjectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subject centre and allocations'**
  String get catSubAcademics_subjectsSubtitle;

  /// No description provided for @catSubAcademics_teachersLabel.
  ///
  /// In en, this message translates to:
  /// **'Teacher allocation'**
  String get catSubAcademics_teachersLabel;

  /// No description provided for @catSubAcademics_teachersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subject-class assignment & syllabus'**
  String get catSubAcademics_teachersSubtitle;

  /// No description provided for @catSubAcademics_timetable_builderLabel.
  ///
  /// In en, this message translates to:
  /// **'Timetable builder'**
  String get catSubAcademics_timetable_builderLabel;

  /// No description provided for @catSubAcademics_timetable_builderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Class, teacher & room timetables'**
  String get catSubAcademics_timetable_builderSubtitle;

  /// No description provided for @catSubAcademics_timetableLabel.
  ///
  /// In en, this message translates to:
  /// **'Timetable catalog'**
  String get catSubAcademics_timetableLabel;

  /// No description provided for @catSubAcademics_timetableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Published period schedules'**
  String get catSubAcademics_timetableSubtitle;

  /// No description provided for @catSubAcademics_examinationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Examination management'**
  String get catSubAcademics_examinationsLabel;

  /// No description provided for @catSubAcademics_examinationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Setup, scheduling, invigilation'**
  String get catSubAcademics_examinationsSubtitle;

  /// No description provided for @catSubAcademics_examsLabel.
  ///
  /// In en, this message translates to:
  /// **'Exams catalog'**
  String get catSubAcademics_examsLabel;

  /// No description provided for @catSubAcademics_examsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled examinations list'**
  String get catSubAcademics_examsSubtitle;

  /// No description provided for @catSubAcademics_marksLabel.
  ///
  /// In en, this message translates to:
  /// **'Marks & approval'**
  String get catSubAcademics_marksLabel;

  /// No description provided for @catSubAcademics_marksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher → HOD → Academic Master'**
  String get catSubAcademics_marksSubtitle;

  /// No description provided for @catSubAcademics_gradingLabel.
  ///
  /// In en, this message translates to:
  /// **'Grading schemes'**
  String get catSubAcademics_gradingLabel;

  /// No description provided for @catSubAcademics_gradingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A–F scales, national schemes'**
  String get catSubAcademics_gradingSubtitle;

  /// No description provided for @catSubAcademics_resultsLabel.
  ///
  /// In en, this message translates to:
  /// **'Result processing'**
  String get catSubAcademics_resultsLabel;

  /// No description provided for @catSubAcademics_resultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rankings, GPA, divisions'**
  String get catSubAcademics_resultsSubtitle;

  /// No description provided for @catSubAcademics_report_cardsLabel.
  ///
  /// In en, this message translates to:
  /// **'Report cards'**
  String get catSubAcademics_report_cardsLabel;

  /// No description provided for @catSubAcademics_report_cardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate & publish PDF/Excel'**
  String get catSubAcademics_report_cardsSubtitle;

  /// No description provided for @catSubAcademics_promotionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Promotion management'**
  String get catSubAcademics_promotionsLabel;

  /// No description provided for @catSubAcademics_promotionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic & manual promotion rules'**
  String get catSubAcademics_promotionsSubtitle;

  /// No description provided for @catSubAcademics_alumniLabel.
  ///
  /// In en, this message translates to:
  /// **'Alumni & graduates'**
  String get catSubAcademics_alumniLabel;

  /// No description provided for @catSubAcademics_alumniSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Graduated students and academic history'**
  String get catSubAcademics_alumniSubtitle;

  /// No description provided for @catSubAcademics_attendance_registerLabel.
  ///
  /// In en, this message translates to:
  /// **'Attendance register'**
  String get catSubAcademics_attendance_registerLabel;

  /// No description provided for @catSubAcademics_attendance_registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily roll call — mark P / A / L'**
  String get catSubAcademics_attendance_registerSubtitle;

  /// No description provided for @catSubAcademics_attendanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Attendance report'**
  String get catSubAcademics_attendanceLabel;

  /// No description provided for @catSubAcademics_attendanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Class-wise attendance summary'**
  String get catSubAcademics_attendanceSubtitle;

  /// No description provided for @catSubAcademics_analyticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Academic analytics'**
  String get catSubAcademics_analyticsLabel;

  /// No description provided for @catSubAcademics_analyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Performance dashboards'**
  String get catSubAcademics_analyticsSubtitle;

  /// No description provided for @catSubAcademics_communicationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Academic communications'**
  String get catSubAcademics_communicationsLabel;

  /// No description provided for @catSubAcademics_communicationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMS, email, app, parent portal'**
  String get catSubAcademics_communicationsSubtitle;

  /// No description provided for @catSubStudents_directoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Student directory'**
  String get catSubStudents_directoryLabel;

  /// No description provided for @catSubStudents_directorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search and open student 360°'**
  String get catSubStudents_directorySubtitle;

  /// No description provided for @catSubStudents_admitLabel.
  ///
  /// In en, this message translates to:
  /// **'Admission'**
  String get catSubStudents_admitLabel;

  /// No description provided for @catSubStudents_admitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New student registration'**
  String get catSubStudents_admitSubtitle;

  /// No description provided for @catSubStudents_batchLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch registration'**
  String get catSubStudents_batchLabel;

  /// No description provided for @catSubStudents_batchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Excel template upload for bulk admission'**
  String get catSubStudents_batchSubtitle;

  /// No description provided for @catSubSystem_owner_analyticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform analytics'**
  String get catSubSystem_owner_analyticsLabel;

  /// No description provided for @catSubSystem_owner_analyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-school KPIs and breakdown'**
  String get catSubSystem_owner_analyticsSubtitle;

  /// No description provided for @catSubSystem_owner_dashboardLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform dashboard'**
  String get catSubSystem_owner_dashboardLabel;

  /// No description provided for @catSubSystem_owner_dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'System owner control center'**
  String get catSubSystem_owner_dashboardSubtitle;

  /// No description provided for @catSubSettingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Institution settings'**
  String get catSubSettingsLabel;

  /// No description provided for @catSubSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Branding, modules, and school configuration'**
  String get catSubSettingsSubtitle;

  /// No description provided for @catSubBoarding_pending_admissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending admissions (head matron)'**
  String get catSubBoarding_pending_admissionsLabel;

  /// No description provided for @catSubBoarding_pending_admissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept boarding students and assign dormitory'**
  String get catSubBoarding_pending_admissionsSubtitle;

  /// No description provided for @catSubBoarding_guardian_pending_admissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending bed assignments'**
  String get catSubBoarding_guardian_pending_admissionsLabel;

  /// No description provided for @catSubBoarding_guardian_pending_admissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dormitory matron assigns room and bed'**
  String get catSubBoarding_guardian_pending_admissionsSubtitle;

  /// No description provided for @catSubBoarding_dormitoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Dormitories'**
  String get catSubBoarding_dormitoriesLabel;

  /// No description provided for @catSubBoarding_dormitoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Capacity and occupancy'**
  String get catSubBoarding_dormitoriesSubtitle;

  /// No description provided for @catSubBoarding_allocationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Room allocation'**
  String get catSubBoarding_allocationsLabel;

  /// No description provided for @catSubBoarding_allocationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assign beds to students'**
  String get catSubBoarding_allocationsSubtitle;

  /// No description provided for @catSubHealth_recordsLabel.
  ///
  /// In en, this message translates to:
  /// **'Medical records'**
  String get catSubHealth_recordsLabel;

  /// No description provided for @catSubHealth_recordsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allergies and chronic conditions'**
  String get catSubHealth_recordsSubtitle;

  /// No description provided for @catSubHealth_visitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits'**
  String get catSubHealth_visitsLabel;

  /// No description provided for @catSubHealth_visitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s visits and outcomes'**
  String get catSubHealth_visitsSubtitle;

  /// No description provided for @catSubSecurity_gate_passesLabel.
  ///
  /// In en, this message translates to:
  /// **'Gate passes'**
  String get catSubSecurity_gate_passesLabel;

  /// No description provided for @catSubSecurity_gate_passesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Student exit permissions'**
  String get catSubSecurity_gate_passesSubtitle;

  /// No description provided for @catSubSecurity_visitorsLabel.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get catSubSecurity_visitorsLabel;

  /// No description provided for @catSubSecurity_visitorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check-in and check-out'**
  String get catSubSecurity_visitorsSubtitle;

  /// No description provided for @catSubTransport_pending_admissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending admissions'**
  String get catSubTransport_pending_admissionsLabel;

  /// No description provided for @catSubTransport_pending_admissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Head driver: assign bus, driver & route'**
  String get catSubTransport_pending_admissionsSubtitle;

  /// No description provided for @catSubTransport_vehiclesLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get catSubTransport_vehiclesLabel;

  /// No description provided for @catSubTransport_vehiclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buses and drivers'**
  String get catSubTransport_vehiclesSubtitle;

  /// No description provided for @catSubTransport_routesLabel.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get catSubTransport_routesLabel;

  /// No description provided for @catSubTransport_routesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stops and student lists'**
  String get catSubTransport_routesSubtitle;

  /// No description provided for @catSubKitchen_mealsLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal schedule'**
  String get catSubKitchen_mealsLabel;

  /// No description provided for @catSubKitchen_mealsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily menus'**
  String get catSubKitchen_mealsSubtitle;

  /// No description provided for @catSubKitchen_inventoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get catSubKitchen_inventoryLabel;

  /// No description provided for @catSubKitchen_inventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stock and reorder levels'**
  String get catSubKitchen_inventorySubtitle;

  /// No description provided for @catSubDiscipline_casesLabel.
  ///
  /// In en, this message translates to:
  /// **'Discipline cases'**
  String get catSubDiscipline_casesLabel;

  /// No description provided for @catSubDiscipline_casesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open and closed incidents'**
  String get catSubDiscipline_casesSubtitle;

  /// No description provided for @catSubParents_directoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Parent directory'**
  String get catSubParents_directoryLabel;

  /// No description provided for @catSubParents_directorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guardian accounts'**
  String get catSubParents_directorySubtitle;

  /// No description provided for @catSubHr_employeesLabel.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get catSubHr_employeesLabel;

  /// No description provided for @catSubHr_employeesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Staff records and profiles'**
  String get catSubHr_employeesSubtitle;

  /// No description provided for @catSubHr_payrollLabel.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get catSubHr_payrollLabel;

  /// No description provided for @catSubHr_payrollSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Salary runs and payslips'**
  String get catSubHr_payrollSubtitle;

  /// No description provided for @catSubHr_leaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get catSubHr_leaveLabel;

  /// No description provided for @catSubHr_leaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Applications and approvals'**
  String get catSubHr_leaveSubtitle;

  /// No description provided for @catSubHr_attendanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get catSubHr_attendanceLabel;

  /// No description provided for @catSubHr_attendanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily staff attendance'**
  String get catSubHr_attendanceSubtitle;

  /// No description provided for @catSubHr_performanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get catSubHr_performanceLabel;

  /// No description provided for @catSubHr_performanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews and appraisals'**
  String get catSubHr_performanceSubtitle;

  /// No description provided for @catSubHr_disciplinaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Disciplinary'**
  String get catSubHr_disciplinaryLabel;

  /// No description provided for @catSubHr_disciplinarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Staff conduct records'**
  String get catSubHr_disciplinarySubtitle;

  /// No description provided for @catSubHr_trainingLabel.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get catSubHr_trainingLabel;

  /// No description provided for @catSubHr_trainingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Courses and certifications'**
  String get catSubHr_trainingSubtitle;

  /// No description provided for @catSubHr_self_serviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Self service'**
  String get catSubHr_self_serviceLabel;

  /// No description provided for @catSubHr_self_serviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Payslips and leave balances'**
  String get catSubHr_self_serviceSubtitle;

  /// No description provided for @catSubHr_reportsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get catSubHr_reportsLabel;

  /// No description provided for @catSubHr_reportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'HR analytics and exports'**
  String get catSubHr_reportsSubtitle;

  /// No description provided for @catSubWorkflow_systemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Systems & workflows'**
  String get catSubWorkflow_systemsLabel;

  /// No description provided for @catSubWorkflow_systemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Modules, pipelines, and role responsibilities'**
  String get catSubWorkflow_systemsSubtitle;

  /// No description provided for @catSubWorkflow_requestsLabel.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get catSubWorkflow_requestsLabel;

  /// No description provided for @catSubWorkflow_requestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pending and completed'**
  String get catSubWorkflow_requestsSubtitle;

  /// No description provided for @catSubWorkflow_analyticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get catSubWorkflow_analyticsLabel;

  /// No description provided for @catSubWorkflow_analyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SLA and throughput'**
  String get catSubWorkflow_analyticsSubtitle;

  /// No description provided for @catSubWorkflow_policy_settingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Policy settings'**
  String get catSubWorkflow_policy_settingsLabel;

  /// No description provided for @catSubWorkflow_policy_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approval chains'**
  String get catSubWorkflow_policy_settingsSubtitle;

  /// No description provided for @catRoleGroupLeadershipExecutive.
  ///
  /// In en, this message translates to:
  /// **'Leadership & executive'**
  String get catRoleGroupLeadershipExecutive;

  /// No description provided for @catRoleGroupAcademicTeaching.
  ///
  /// In en, this message translates to:
  /// **'Academic & teaching'**
  String get catRoleGroupAcademicTeaching;

  /// No description provided for @catRoleGroupStudentFamilyServices.
  ///
  /// In en, this message translates to:
  /// **'Student & family services'**
  String get catRoleGroupStudentFamilyServices;

  /// No description provided for @catRoleGroupFinanceHumanResources.
  ///
  /// In en, this message translates to:
  /// **'Finance & human resources'**
  String get catRoleGroupFinanceHumanResources;

  /// No description provided for @catRoleGroupTransportBoarding.
  ///
  /// In en, this message translates to:
  /// **'Transport & boarding'**
  String get catRoleGroupTransportBoarding;

  /// No description provided for @catRoleGroupHealthSecurity.
  ///
  /// In en, this message translates to:
  /// **'Health & security'**
  String get catRoleGroupHealthSecurity;

  /// No description provided for @catRoleGroupKitchenSupportServices.
  ///
  /// In en, this message translates to:
  /// **'Kitchen & support services'**
  String get catRoleGroupKitchenSupportServices;

  /// No description provided for @catRoleGroupParentsPlatform.
  ///
  /// In en, this message translates to:
  /// **'Parents & platform'**
  String get catRoleGroupParentsPlatform;

  /// No description provided for @catRoleSuperAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Super admin'**
  String get catRoleSuperAdminTitle;

  /// No description provided for @catRoleSuperAdminSummary.
  ///
  /// In en, this message translates to:
  /// **'Platform owner — manages multiple schools, system configuration, and platform health.'**
  String get catRoleSuperAdminSummary;

  /// No description provided for @catRoleSuperAdminMod1.
  ///
  /// In en, this message translates to:
  /// **'System owner'**
  String get catRoleSuperAdminMod1;

  /// No description provided for @catRoleSuperAdminMod2.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get catRoleSuperAdminMod2;

  /// No description provided for @catRoleSuperAdminMod3.
  ///
  /// In en, this message translates to:
  /// **'All modules (override)'**
  String get catRoleSuperAdminMod3;

  /// No description provided for @catRoleSuperAdminTask1.
  ///
  /// In en, this message translates to:
  /// **'Create schools'**
  String get catRoleSuperAdminTask1;

  /// No description provided for @catRoleSuperAdminTask2.
  ///
  /// In en, this message translates to:
  /// **'Platform dashboard'**
  String get catRoleSuperAdminTask2;

  /// No description provided for @catRoleSuperAdminTask3.
  ///
  /// In en, this message translates to:
  /// **'Institution settings'**
  String get catRoleSuperAdminTask3;

  /// No description provided for @catRoleSuperAdminTask4.
  ///
  /// In en, this message translates to:
  /// **'Module enablement'**
  String get catRoleSuperAdminTask4;

  /// No description provided for @catRoleAdministrationTitle.
  ///
  /// In en, this message translates to:
  /// **'School administration'**
  String get catRoleAdministrationTitle;

  /// No description provided for @catRoleAdministrationSummary.
  ///
  /// In en, this message translates to:
  /// **'School-level administrator — full ERP access, staff accounts, monitoring, and configuration.'**
  String get catRoleAdministrationSummary;

  /// No description provided for @catRoleAdministrationMod1.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get catRoleAdministrationMod1;

  /// No description provided for @catRoleAdministrationMod2.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get catRoleAdministrationMod2;

  /// No description provided for @catRoleAdministrationMod3.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get catRoleAdministrationMod3;

  /// No description provided for @catRoleAdministrationMod4.
  ///
  /// In en, this message translates to:
  /// **'HR'**
  String get catRoleAdministrationMod4;

  /// No description provided for @catRoleAdministrationMod5.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get catRoleAdministrationMod5;

  /// No description provided for @catRoleAdministrationMod6.
  ///
  /// In en, this message translates to:
  /// **'School administration'**
  String get catRoleAdministrationMod6;

  /// No description provided for @catRoleAdministrationMod7.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get catRoleAdministrationMod7;

  /// No description provided for @catRoleAdministrationMod8.
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get catRoleAdministrationMod8;

  /// No description provided for @catRoleAdministrationTask1.
  ///
  /// In en, this message translates to:
  /// **'Staff account provisioning'**
  String get catRoleAdministrationTask1;

  /// No description provided for @catRoleAdministrationTask2.
  ///
  /// In en, this message translates to:
  /// **'School monitoring'**
  String get catRoleAdministrationTask2;

  /// No description provided for @catRoleAdministrationTask3.
  ///
  /// In en, this message translates to:
  /// **'Module configuration'**
  String get catRoleAdministrationTask3;

  /// No description provided for @catRoleAdministrationTask4.
  ///
  /// In en, this message translates to:
  /// **'Data import & onboarding'**
  String get catRoleAdministrationTask4;

  /// No description provided for @catRoleAdministrationTask5.
  ///
  /// In en, this message translates to:
  /// **'Workflow policy settings'**
  String get catRoleAdministrationTask5;

  /// No description provided for @catRoleSchoolDirectorTitle.
  ///
  /// In en, this message translates to:
  /// **'School / institution director'**
  String get catRoleSchoolDirectorTitle;

  /// No description provided for @catRoleSchoolDirectorSummary.
  ///
  /// In en, this message translates to:
  /// **'Executive oversight — approvals, analytics, department monitoring, strategy, and compliance.'**
  String get catRoleSchoolDirectorSummary;

  /// No description provided for @catRoleSchoolDirectorMod1.
  ///
  /// In en, this message translates to:
  /// **'Executive'**
  String get catRoleSchoolDirectorMod1;

  /// No description provided for @catRoleSchoolDirectorMod2.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get catRoleSchoolDirectorMod2;

  /// No description provided for @catRoleSchoolDirectorMod3.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get catRoleSchoolDirectorMod3;

  /// No description provided for @catRoleSchoolDirectorMod4.
  ///
  /// In en, this message translates to:
  /// **'Communication center'**
  String get catRoleSchoolDirectorMod4;

  /// No description provided for @catRoleSchoolDirectorMod5.
  ///
  /// In en, this message translates to:
  /// **'Audit'**
  String get catRoleSchoolDirectorMod5;

  /// No description provided for @catRoleSchoolDirectorTask1.
  ///
  /// In en, this message translates to:
  /// **'Approval center'**
  String get catRoleSchoolDirectorTask1;

  /// No description provided for @catRoleSchoolDirectorTask2.
  ///
  /// In en, this message translates to:
  /// **'Executive analytics'**
  String get catRoleSchoolDirectorTask2;

  /// No description provided for @catRoleSchoolDirectorTask3.
  ///
  /// In en, this message translates to:
  /// **'Department monitoring'**
  String get catRoleSchoolDirectorTask3;

  /// No description provided for @catRoleSchoolDirectorTask4.
  ///
  /// In en, this message translates to:
  /// **'Strategic goals'**
  String get catRoleSchoolDirectorTask4;

  /// No description provided for @catRoleSchoolDirectorTask5.
  ///
  /// In en, this message translates to:
  /// **'Risk & compliance'**
  String get catRoleSchoolDirectorTask5;

  /// No description provided for @catRoleSchoolDirectorTask6.
  ///
  /// In en, this message translates to:
  /// **'Admissions oversight'**
  String get catRoleSchoolDirectorTask6;

  /// No description provided for @catRoleHeadmasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Headmaster'**
  String get catRoleHeadmasterTitle;

  /// No description provided for @catRoleHeadmasterSummary.
  ///
  /// In en, this message translates to:
  /// **'School leadership with full operational access — leads from headmaster modules and can open any role workspace as support when needed.'**
  String get catRoleHeadmasterSummary;

  /// No description provided for @catRoleHeadmasterMod1.
  ///
  /// In en, this message translates to:
  /// **'Headmaster leadership hub'**
  String get catRoleHeadmasterMod1;

  /// No description provided for @catRoleHeadmasterMod2.
  ///
  /// In en, this message translates to:
  /// **'All support role workspaces'**
  String get catRoleHeadmasterMod2;

  /// No description provided for @catRoleHeadmasterMod3.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get catRoleHeadmasterMod3;

  /// No description provided for @catRoleHeadmasterMod4.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get catRoleHeadmasterMod4;

  /// No description provided for @catRoleHeadmasterMod5.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get catRoleHeadmasterMod5;

  /// No description provided for @catRoleHeadmasterMod6.
  ///
  /// In en, this message translates to:
  /// **'HR'**
  String get catRoleHeadmasterMod6;

  /// No description provided for @catRoleHeadmasterMod7.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catRoleHeadmasterMod7;

  /// No description provided for @catRoleHeadmasterMod8.
  ///
  /// In en, this message translates to:
  /// **'Boarding'**
  String get catRoleHeadmasterMod8;

  /// No description provided for @catRoleHeadmasterMod9.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catRoleHeadmasterMod9;

  /// No description provided for @catRoleHeadmasterMod10.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get catRoleHeadmasterMod10;

  /// No description provided for @catRoleHeadmasterMod11.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get catRoleHeadmasterMod11;

  /// No description provided for @catRoleHeadmasterMod12.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get catRoleHeadmasterMod12;

  /// No description provided for @catRoleHeadmasterMod13.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get catRoleHeadmasterMod13;

  /// No description provided for @catRoleHeadmasterMod14.
  ///
  /// In en, this message translates to:
  /// **'School settings'**
  String get catRoleHeadmasterMod14;

  /// No description provided for @catRoleHeadmasterTask1.
  ///
  /// In en, this message translates to:
  /// **'Leadership dashboard & approvals'**
  String get catRoleHeadmasterTask1;

  /// No description provided for @catRoleHeadmasterTask2.
  ///
  /// In en, this message translates to:
  /// **'Admissions & student oversight'**
  String get catRoleHeadmasterTask2;

  /// No description provided for @catRoleHeadmasterTask3.
  ///
  /// In en, this message translates to:
  /// **'Step into any role workspace (support modules)'**
  String get catRoleHeadmasterTask3;

  /// No description provided for @catRoleHeadmasterTask4.
  ///
  /// In en, this message translates to:
  /// **'Cross-department reports & audit'**
  String get catRoleHeadmasterTask4;

  /// No description provided for @catRoleHeadmasterTask5.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts & school configuration'**
  String get catRoleHeadmasterTask5;

  /// No description provided for @catRoleAcademicMasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic master'**
  String get catRoleAcademicMasterTitle;

  /// No description provided for @catRoleAcademicMasterSummary.
  ///
  /// In en, this message translates to:
  /// **'Leads teaching & learning — curriculum, exams, marks approval chain, promotions, and admissions.'**
  String get catRoleAcademicMasterSummary;

  /// No description provided for @catRoleAcademicMasterMod1.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get catRoleAcademicMasterMod1;

  /// No description provided for @catRoleAcademicMasterMod2.
  ///
  /// In en, this message translates to:
  /// **'Students (pending admissions)'**
  String get catRoleAcademicMasterMod2;

  /// No description provided for @catRoleAcademicMasterMod3.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get catRoleAcademicMasterMod3;

  /// No description provided for @catRoleAcademicMasterTask1.
  ///
  /// In en, this message translates to:
  /// **'Pending admissions'**
  String get catRoleAcademicMasterTask1;

  /// No description provided for @catRoleAcademicMasterTask2.
  ///
  /// In en, this message translates to:
  /// **'Curriculum & subjects'**
  String get catRoleAcademicMasterTask2;

  /// No description provided for @catRoleAcademicMasterTask3.
  ///
  /// In en, this message translates to:
  /// **'Timetable & exams'**
  String get catRoleAcademicMasterTask3;

  /// No description provided for @catRoleAcademicMasterTask4.
  ///
  /// In en, this message translates to:
  /// **'Marks & result processing'**
  String get catRoleAcademicMasterTask4;

  /// No description provided for @catRoleAcademicMasterTask5.
  ///
  /// In en, this message translates to:
  /// **'Report cards & promotions'**
  String get catRoleAcademicMasterTask5;

  /// No description provided for @catRoleAcademicMasterTask6.
  ///
  /// In en, this message translates to:
  /// **'Academic analytics'**
  String get catRoleAcademicMasterTask6;

  /// No description provided for @catRoleAcademicMasterTask7.
  ///
  /// In en, this message translates to:
  /// **'Leave escalations'**
  String get catRoleAcademicMasterTask7;

  /// No description provided for @catRoleAcademicStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic staff (HOD)'**
  String get catRoleAcademicStaffTitle;

  /// No description provided for @catRoleAcademicStaffSummary.
  ///
  /// In en, this message translates to:
  /// **'Head of department — reviews and approves class marks before Academic Master publishes results.'**
  String get catRoleAcademicStaffSummary;

  /// No description provided for @catRoleAcademicStaffMod1.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get catRoleAcademicStaffMod1;

  /// No description provided for @catRoleAcademicStaffTask1.
  ///
  /// In en, this message translates to:
  /// **'HOD marks approval'**
  String get catRoleAcademicStaffTask1;

  /// No description provided for @catRoleClassTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Class teacher'**
  String get catRoleClassTeacherTitle;

  /// No description provided for @catRoleClassTeacherSummary.
  ///
  /// In en, this message translates to:
  /// **'Owns one class — attendance, welfare, discipline, parent contact, and leave recommendations.'**
  String get catRoleClassTeacherSummary;

  /// No description provided for @catRoleClassTeacherMod1.
  ///
  /// In en, this message translates to:
  /// **'Class teacher workspace'**
  String get catRoleClassTeacherMod1;

  /// No description provided for @catRoleClassTeacherMod2.
  ///
  /// In en, this message translates to:
  /// **'Student leave'**
  String get catRoleClassTeacherMod2;

  /// No description provided for @catRoleClassTeacherMod3.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get catRoleClassTeacherMod3;

  /// No description provided for @catRoleClassTeacherMod4.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get catRoleClassTeacherMod4;

  /// No description provided for @catRoleClassTeacherTask1.
  ///
  /// In en, this message translates to:
  /// **'Class students & attendance'**
  String get catRoleClassTeacherTask1;

  /// No description provided for @catRoleClassTeacherTask2.
  ///
  /// In en, this message translates to:
  /// **'Leave requests review'**
  String get catRoleClassTeacherTask2;

  /// No description provided for @catRoleClassTeacherTask3.
  ///
  /// In en, this message translates to:
  /// **'Discipline records'**
  String get catRoleClassTeacherTask3;

  /// No description provided for @catRoleClassTeacherTask4.
  ///
  /// In en, this message translates to:
  /// **'Parent communication'**
  String get catRoleClassTeacherTask4;

  /// No description provided for @catRoleClassTeacherTask5.
  ///
  /// In en, this message translates to:
  /// **'Promotion recommendations'**
  String get catRoleClassTeacherTask5;

  /// No description provided for @catRoleClassTeacherTask6.
  ///
  /// In en, this message translates to:
  /// **'Exam monitoring'**
  String get catRoleClassTeacherTask6;

  /// No description provided for @catRoleSubjectTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject teacher'**
  String get catRoleSubjectTeacherTitle;

  /// No description provided for @catRoleSubjectTeacherSummary.
  ///
  /// In en, this message translates to:
  /// **'Teaches assigned subjects — marks entry, assessments, lesson planning, and subject attendance.'**
  String get catRoleSubjectTeacherSummary;

  /// No description provided for @catRoleSubjectTeacherMod1.
  ///
  /// In en, this message translates to:
  /// **'Subject teacher workspace'**
  String get catRoleSubjectTeacherMod1;

  /// No description provided for @catRoleSubjectTeacherMod2.
  ///
  /// In en, this message translates to:
  /// **'Academics (marks)'**
  String get catRoleSubjectTeacherMod2;

  /// No description provided for @catRoleSubjectTeacherMod3.
  ///
  /// In en, this message translates to:
  /// **'Student leave'**
  String get catRoleSubjectTeacherMod3;

  /// No description provided for @catRoleSubjectTeacherTask1.
  ///
  /// In en, this message translates to:
  /// **'Marks entry & assessments'**
  String get catRoleSubjectTeacherTask1;

  /// No description provided for @catRoleSubjectTeacherTask2.
  ///
  /// In en, this message translates to:
  /// **'Subject attendance'**
  String get catRoleSubjectTeacherTask2;

  /// No description provided for @catRoleSubjectTeacherTask3.
  ///
  /// In en, this message translates to:
  /// **'Lesson planning & syllabus'**
  String get catRoleSubjectTeacherTask3;

  /// No description provided for @catRoleSubjectTeacherTask4.
  ///
  /// In en, this message translates to:
  /// **'Report card remarks'**
  String get catRoleSubjectTeacherTask4;

  /// No description provided for @catRoleSubjectTeacherTask5.
  ///
  /// In en, this message translates to:
  /// **'Discipline referrals'**
  String get catRoleSubjectTeacherTask5;

  /// No description provided for @catRoleSubjectTeacherTask6.
  ///
  /// In en, this message translates to:
  /// **'Parent notices'**
  String get catRoleSubjectTeacherTask6;

  /// No description provided for @catRoleSchoolSecretaryTitle.
  ///
  /// In en, this message translates to:
  /// **'School secretary'**
  String get catRoleSchoolSecretaryTitle;

  /// No description provided for @catRoleSchoolSecretarySummary.
  ///
  /// In en, this message translates to:
  /// **'Front office — student/staff records, correspondence, admissions paperwork, and certificates.'**
  String get catRoleSchoolSecretarySummary;

  /// No description provided for @catRoleSchoolSecretaryMod1.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get catRoleSchoolSecretaryMod1;

  /// No description provided for @catRoleSchoolSecretaryMod2.
  ///
  /// In en, this message translates to:
  /// **'HR (records)'**
  String get catRoleSchoolSecretaryMod2;

  /// No description provided for @catRoleSchoolSecretaryMod3.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get catRoleSchoolSecretaryMod3;

  /// No description provided for @catRoleSchoolSecretaryMod4.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get catRoleSchoolSecretaryMod4;

  /// No description provided for @catRoleSchoolSecretaryTask1.
  ///
  /// In en, this message translates to:
  /// **'Student & staff records'**
  String get catRoleSchoolSecretaryTask1;

  /// No description provided for @catRoleSchoolSecretaryTask2.
  ///
  /// In en, this message translates to:
  /// **'Admissions paperwork'**
  String get catRoleSchoolSecretaryTask2;

  /// No description provided for @catRoleSchoolSecretaryTask3.
  ///
  /// In en, this message translates to:
  /// **'Correspondence & meetings'**
  String get catRoleSchoolSecretaryTask3;

  /// No description provided for @catRoleSchoolSecretaryTask4.
  ///
  /// In en, this message translates to:
  /// **'Certificates & documents'**
  String get catRoleSchoolSecretaryTask4;

  /// No description provided for @catRoleSchoolSecretaryTask5.
  ///
  /// In en, this message translates to:
  /// **'Visitor log'**
  String get catRoleSchoolSecretaryTask5;

  /// No description provided for @catRoleAccountsStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts staff'**
  String get catRoleAccountsStaffTitle;

  /// No description provided for @catRoleAccountsStaffSummary.
  ///
  /// In en, this message translates to:
  /// **'Finance officer — assigns fees at admission, invoices students, and records payments.'**
  String get catRoleAccountsStaffSummary;

  /// No description provided for @catRoleAccountsStaffMod1.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get catRoleAccountsStaffMod1;

  /// No description provided for @catRoleAccountsStaffMod2.
  ///
  /// In en, this message translates to:
  /// **'Students (pending fee assignment)'**
  String get catRoleAccountsStaffMod2;

  /// No description provided for @catRoleAccountsStaffMod3.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get catRoleAccountsStaffMod3;

  /// No description provided for @catRoleAccountsStaffTask1.
  ///
  /// In en, this message translates to:
  /// **'Pending fee assignment'**
  String get catRoleAccountsStaffTask1;

  /// No description provided for @catRoleAccountsStaffTask2.
  ///
  /// In en, this message translates to:
  /// **'Fee collection & invoices'**
  String get catRoleAccountsStaffTask2;

  /// No description provided for @catRoleAccountsStaffTask3.
  ///
  /// In en, this message translates to:
  /// **'Record payments'**
  String get catRoleAccountsStaffTask3;

  /// No description provided for @catRoleAccountsStaffTask4.
  ///
  /// In en, this message translates to:
  /// **'Fee categories'**
  String get catRoleAccountsStaffTask4;

  /// No description provided for @catRoleAccountsStaffTask5.
  ///
  /// In en, this message translates to:
  /// **'Collection reports'**
  String get catRoleAccountsStaffTask5;

  /// No description provided for @catRoleHrStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'HR staff'**
  String get catRoleHrStaffTitle;

  /// No description provided for @catRoleHrStaffSummary.
  ///
  /// In en, this message translates to:
  /// **'Human resources — employee enrollment, payroll, leave, attendance, and staff records only.'**
  String get catRoleHrStaffSummary;

  /// No description provided for @catRoleHrStaffMod1.
  ///
  /// In en, this message translates to:
  /// **'Human resources'**
  String get catRoleHrStaffMod1;

  /// No description provided for @catRoleHrStaffMod2.
  ///
  /// In en, this message translates to:
  /// **'Workflow (staff leave)'**
  String get catRoleHrStaffMod2;

  /// No description provided for @catRoleHrStaffTask1.
  ///
  /// In en, this message translates to:
  /// **'Employee enrollment'**
  String get catRoleHrStaffTask1;

  /// No description provided for @catRoleHrStaffTask2.
  ///
  /// In en, this message translates to:
  /// **'Payroll runs & payslips'**
  String get catRoleHrStaffTask2;

  /// No description provided for @catRoleHrStaffTask3.
  ///
  /// In en, this message translates to:
  /// **'Leave management'**
  String get catRoleHrStaffTask3;

  /// No description provided for @catRoleHrStaffTask4.
  ///
  /// In en, this message translates to:
  /// **'Attendance records'**
  String get catRoleHrStaffTask4;

  /// No description provided for @catRoleHrStaffTask5.
  ///
  /// In en, this message translates to:
  /// **'Staff documents'**
  String get catRoleHrStaffTask5;

  /// No description provided for @catRoleHeadDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Head driver'**
  String get catRoleHeadDriverTitle;

  /// No description provided for @catRoleHeadDriverSummary.
  ///
  /// In en, this message translates to:
  /// **'Transport manager — fleet, routes, drivers, and assigning day scholars to buses.'**
  String get catRoleHeadDriverSummary;

  /// No description provided for @catRoleHeadDriverMod1.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catRoleHeadDriverMod1;

  /// No description provided for @catRoleHeadDriverMod2.
  ///
  /// In en, this message translates to:
  /// **'Students (pending transport admissions)'**
  String get catRoleHeadDriverMod2;

  /// No description provided for @catRoleHeadDriverTask1.
  ///
  /// In en, this message translates to:
  /// **'Pending transport admissions'**
  String get catRoleHeadDriverTask1;

  /// No description provided for @catRoleHeadDriverTask2.
  ///
  /// In en, this message translates to:
  /// **'Vehicle & driver management'**
  String get catRoleHeadDriverTask2;

  /// No description provided for @catRoleHeadDriverTask3.
  ///
  /// In en, this message translates to:
  /// **'Route planning'**
  String get catRoleHeadDriverTask3;

  /// No description provided for @catRoleHeadDriverTask4.
  ///
  /// In en, this message translates to:
  /// **'Daily operations'**
  String get catRoleHeadDriverTask4;

  /// No description provided for @catRoleHeadDriverTask5.
  ///
  /// In en, this message translates to:
  /// **'Fuel & safety compliance'**
  String get catRoleHeadDriverTask5;

  /// No description provided for @catRoleDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get catRoleDriverTitle;

  /// No description provided for @catRoleDriverSummary.
  ///
  /// In en, this message translates to:
  /// **'Runs assigned route — daily inspections, passenger lists, trips, and incident reporting.'**
  String get catRoleDriverSummary;

  /// No description provided for @catRoleDriverMod1.
  ///
  /// In en, this message translates to:
  /// **'Driver workspace'**
  String get catRoleDriverMod1;

  /// No description provided for @catRoleDriverMod2.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catRoleDriverMod2;

  /// No description provided for @catRoleDriverTask1.
  ///
  /// In en, this message translates to:
  /// **'Daily vehicle inspection'**
  String get catRoleDriverTask1;

  /// No description provided for @catRoleDriverTask2.
  ///
  /// In en, this message translates to:
  /// **'Passenger verification'**
  String get catRoleDriverTask2;

  /// No description provided for @catRoleDriverTask3.
  ///
  /// In en, this message translates to:
  /// **'Trip management'**
  String get catRoleDriverTask3;

  /// No description provided for @catRoleDriverTask4.
  ///
  /// In en, this message translates to:
  /// **'Fuel recording'**
  String get catRoleDriverTask4;

  /// No description provided for @catRoleDriverTask5.
  ///
  /// In en, this message translates to:
  /// **'Incident reporting'**
  String get catRoleDriverTask5;

  /// No description provided for @catRoleHeadBoardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Head matron (head boarding)'**
  String get catRoleHeadBoardingTitle;

  /// No description provided for @catRoleHeadBoardingSummary.
  ///
  /// In en, this message translates to:
  /// **'Boarding lead — accepts boarding students, assigns dormitories, and oversees hostel operations.'**
  String get catRoleHeadBoardingSummary;

  /// No description provided for @catRoleHeadBoardingMod1.
  ///
  /// In en, this message translates to:
  /// **'Boarding'**
  String get catRoleHeadBoardingMod1;

  /// No description provided for @catRoleHeadBoardingMod2.
  ///
  /// In en, this message translates to:
  /// **'Students (pending boarding admissions)'**
  String get catRoleHeadBoardingMod2;

  /// No description provided for @catRoleHeadBoardingMod3.
  ///
  /// In en, this message translates to:
  /// **'Student leave'**
  String get catRoleHeadBoardingMod3;

  /// No description provided for @catRoleHeadBoardingTask1.
  ///
  /// In en, this message translates to:
  /// **'Pending boarding admissions'**
  String get catRoleHeadBoardingTask1;

  /// No description provided for @catRoleHeadBoardingTask2.
  ///
  /// In en, this message translates to:
  /// **'Hostel & room allocation'**
  String get catRoleHeadBoardingTask2;

  /// No description provided for @catRoleHeadBoardingTask3.
  ///
  /// In en, this message translates to:
  /// **'Boarding attendance'**
  String get catRoleHeadBoardingTask3;

  /// No description provided for @catRoleHeadBoardingTask4.
  ///
  /// In en, this message translates to:
  /// **'Welfare & discipline'**
  String get catRoleHeadBoardingTask4;

  /// No description provided for @catRoleHeadBoardingTask5.
  ///
  /// In en, this message translates to:
  /// **'Visitor management'**
  String get catRoleHeadBoardingTask5;

  /// No description provided for @catRoleBoardingGuardianTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding guardian (matron / patron)'**
  String get catRoleBoardingGuardianTitle;

  /// No description provided for @catRoleBoardingGuardianSummary.
  ///
  /// In en, this message translates to:
  /// **'Dormitory care — assigns beds, roll call, welfare, health monitoring, and room inspections.'**
  String get catRoleBoardingGuardianSummary;

  /// No description provided for @catRoleBoardingGuardianMod1.
  ///
  /// In en, this message translates to:
  /// **'Boarding'**
  String get catRoleBoardingGuardianMod1;

  /// No description provided for @catRoleBoardingGuardianMod2.
  ///
  /// In en, this message translates to:
  /// **'Students (pending bed assignment)'**
  String get catRoleBoardingGuardianMod2;

  /// No description provided for @catRoleBoardingGuardianMod3.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catRoleBoardingGuardianMod3;

  /// No description provided for @catRoleBoardingGuardianTask1.
  ///
  /// In en, this message translates to:
  /// **'Pending bed assignments'**
  String get catRoleBoardingGuardianTask1;

  /// No description provided for @catRoleBoardingGuardianTask2.
  ///
  /// In en, this message translates to:
  /// **'Roll call & welfare'**
  String get catRoleBoardingGuardianTask2;

  /// No description provided for @catRoleBoardingGuardianTask3.
  ///
  /// In en, this message translates to:
  /// **'Health monitoring'**
  String get catRoleBoardingGuardianTask3;

  /// No description provided for @catRoleBoardingGuardianTask4.
  ///
  /// In en, this message translates to:
  /// **'Room inspection'**
  String get catRoleBoardingGuardianTask4;

  /// No description provided for @catRoleBoardingGuardianTask5.
  ///
  /// In en, this message translates to:
  /// **'Leave monitoring'**
  String get catRoleBoardingGuardianTask5;

  /// No description provided for @catRoleSchoolDoctorTitle.
  ///
  /// In en, this message translates to:
  /// **'School doctor'**
  String get catRoleSchoolDoctorTitle;

  /// No description provided for @catRoleSchoolDoctorSummary.
  ///
  /// In en, this message translates to:
  /// **'Clinical lead — diagnoses, sick bay, referrals, medical leave, and health screenings.'**
  String get catRoleSchoolDoctorSummary;

  /// No description provided for @catRoleSchoolDoctorMod1.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catRoleSchoolDoctorMod1;

  /// No description provided for @catRoleSchoolDoctorMod2.
  ///
  /// In en, this message translates to:
  /// **'Student leave (medical)'**
  String get catRoleSchoolDoctorMod2;

  /// No description provided for @catRoleSchoolDoctorMod3.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get catRoleSchoolDoctorMod3;

  /// No description provided for @catRoleSchoolDoctorTask1.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits & sick bay'**
  String get catRoleSchoolDoctorTask1;

  /// No description provided for @catRoleSchoolDoctorTask2.
  ///
  /// In en, this message translates to:
  /// **'Medical leave approval'**
  String get catRoleSchoolDoctorTask2;

  /// No description provided for @catRoleSchoolDoctorTask3.
  ///
  /// In en, this message translates to:
  /// **'Hospital referrals'**
  String get catRoleSchoolDoctorTask3;

  /// No description provided for @catRoleSchoolDoctorTask4.
  ///
  /// In en, this message translates to:
  /// **'Health screenings'**
  String get catRoleSchoolDoctorTask4;

  /// No description provided for @catRoleSchoolDoctorTask5.
  ///
  /// In en, this message translates to:
  /// **'Sports clearance'**
  String get catRoleSchoolDoctorTask5;

  /// No description provided for @catRoleSchoolNurseTitle.
  ///
  /// In en, this message translates to:
  /// **'School nurse'**
  String get catRoleSchoolNurseTitle;

  /// No description provided for @catRoleSchoolNurseSummary.
  ///
  /// In en, this message translates to:
  /// **'Front-line clinic — visits, first aid, medication, and draft referrals to the doctor.'**
  String get catRoleSchoolNurseSummary;

  /// No description provided for @catRoleSchoolNurseMod1.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catRoleSchoolNurseMod1;

  /// No description provided for @catRoleSchoolNurseTask1.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits'**
  String get catRoleSchoolNurseTask1;

  /// No description provided for @catRoleSchoolNurseTask2.
  ///
  /// In en, this message translates to:
  /// **'Sick bay & first aid'**
  String get catRoleSchoolNurseTask2;

  /// No description provided for @catRoleSchoolNurseTask3.
  ///
  /// In en, this message translates to:
  /// **'Medication administration'**
  String get catRoleSchoolNurseTask3;

  /// No description provided for @catRoleSchoolNurseTask4.
  ///
  /// In en, this message translates to:
  /// **'Chronic condition monitoring'**
  String get catRoleSchoolNurseTask4;

  /// No description provided for @catRoleSchoolNurseTask5.
  ///
  /// In en, this message translates to:
  /// **'Daily medical log'**
  String get catRoleSchoolNurseTask5;

  /// No description provided for @catRoleHeadSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Head of security'**
  String get catRoleHeadSecurityTitle;

  /// No description provided for @catRoleHeadSecuritySummary.
  ///
  /// In en, this message translates to:
  /// **'Campus security command — personnel, gate passes, access control, incidents, and emergencies.'**
  String get catRoleHeadSecuritySummary;

  /// No description provided for @catRoleHeadSecurityMod1.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get catRoleHeadSecurityMod1;

  /// No description provided for @catRoleHeadSecurityMod2.
  ///
  /// In en, this message translates to:
  /// **'Student leave'**
  String get catRoleHeadSecurityMod2;

  /// No description provided for @catRoleHeadSecurityMod3.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get catRoleHeadSecurityMod3;

  /// No description provided for @catRoleHeadSecurityTask1.
  ///
  /// In en, this message translates to:
  /// **'Gate passes'**
  String get catRoleHeadSecurityTask1;

  /// No description provided for @catRoleHeadSecurityTask2.
  ///
  /// In en, this message translates to:
  /// **'Visitor & vehicle logs'**
  String get catRoleHeadSecurityTask2;

  /// No description provided for @catRoleHeadSecurityTask3.
  ///
  /// In en, this message translates to:
  /// **'Security incidents'**
  String get catRoleHeadSecurityTask3;

  /// No description provided for @catRoleHeadSecurityTask4.
  ///
  /// In en, this message translates to:
  /// **'Duty rosters'**
  String get catRoleHeadSecurityTask4;

  /// No description provided for @catRoleHeadSecurityTask5.
  ///
  /// In en, this message translates to:
  /// **'Emergency drills'**
  String get catRoleHeadSecurityTask5;

  /// No description provided for @catRoleSecurityGuardTitle.
  ///
  /// In en, this message translates to:
  /// **'Security guard'**
  String get catRoleSecurityGuardTitle;

  /// No description provided for @catRoleSecurityGuardSummary.
  ///
  /// In en, this message translates to:
  /// **'On-duty guard — verifies visitors, controls student exits, patrols, and reports incidents.'**
  String get catRoleSecurityGuardSummary;

  /// No description provided for @catRoleSecurityGuardMod1.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get catRoleSecurityGuardMod1;

  /// No description provided for @catRoleSecurityGuardTask1.
  ///
  /// In en, this message translates to:
  /// **'Visitor management'**
  String get catRoleSecurityGuardTask1;

  /// No description provided for @catRoleSecurityGuardTask2.
  ///
  /// In en, this message translates to:
  /// **'Student exit control'**
  String get catRoleSecurityGuardTask2;

  /// No description provided for @catRoleSecurityGuardTask3.
  ///
  /// In en, this message translates to:
  /// **'Patrol reporting'**
  String get catRoleSecurityGuardTask3;

  /// No description provided for @catRoleSecurityGuardTask4.
  ///
  /// In en, this message translates to:
  /// **'Incident reporting'**
  String get catRoleSecurityGuardTask4;

  /// No description provided for @catRoleSecurityGuardTask5.
  ///
  /// In en, this message translates to:
  /// **'Emergency response'**
  String get catRoleSecurityGuardTask5;

  /// No description provided for @catRoleDisciplineOfficerTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline officer'**
  String get catRoleDisciplineOfficerTitle;

  /// No description provided for @catRoleDisciplineOfficerSummary.
  ///
  /// In en, this message translates to:
  /// **'Investigates misconduct — cases, warnings, suspensions, and counseling referrals.'**
  String get catRoleDisciplineOfficerSummary;

  /// No description provided for @catRoleDisciplineOfficerMod1.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get catRoleDisciplineOfficerMod1;

  /// No description provided for @catRoleDisciplineOfficerMod2.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get catRoleDisciplineOfficerMod2;

  /// No description provided for @catRoleDisciplineOfficerTask1.
  ///
  /// In en, this message translates to:
  /// **'Discipline cases'**
  String get catRoleDisciplineOfficerTask1;

  /// No description provided for @catRoleDisciplineOfficerTask2.
  ///
  /// In en, this message translates to:
  /// **'Investigations'**
  String get catRoleDisciplineOfficerTask2;

  /// No description provided for @catRoleDisciplineOfficerTask3.
  ///
  /// In en, this message translates to:
  /// **'Warnings & suspensions'**
  String get catRoleDisciplineOfficerTask3;

  /// No description provided for @catRoleDisciplineOfficerTask4.
  ///
  /// In en, this message translates to:
  /// **'Counseling referrals'**
  String get catRoleDisciplineOfficerTask4;

  /// No description provided for @catRoleDisciplineOfficerTask5.
  ///
  /// In en, this message translates to:
  /// **'Parent communication'**
  String get catRoleDisciplineOfficerTask5;

  /// No description provided for @catRoleHeadChefTitle.
  ///
  /// In en, this message translates to:
  /// **'Head chef'**
  String get catRoleHeadChefTitle;

  /// No description provided for @catRoleHeadChefSummary.
  ///
  /// In en, this message translates to:
  /// **'Kitchen operations — meal planning, inventory, staff, hygiene, and service.'**
  String get catRoleHeadChefSummary;

  /// No description provided for @catRoleHeadChefMod1.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get catRoleHeadChefMod1;

  /// No description provided for @catRoleHeadChefTask1.
  ///
  /// In en, this message translates to:
  /// **'Meal planning & menus'**
  String get catRoleHeadChefTask1;

  /// No description provided for @catRoleHeadChefTask2.
  ///
  /// In en, this message translates to:
  /// **'Kitchen inventory'**
  String get catRoleHeadChefTask2;

  /// No description provided for @catRoleHeadChefTask3.
  ///
  /// In en, this message translates to:
  /// **'Food safety & preparation'**
  String get catRoleHeadChefTask3;

  /// No description provided for @catRoleHeadChefTask4.
  ///
  /// In en, this message translates to:
  /// **'Special diets'**
  String get catRoleHeadChefTask4;

  /// No description provided for @catRoleHeadChefTask5.
  ///
  /// In en, this message translates to:
  /// **'Wastage tracking'**
  String get catRoleHeadChefTask5;

  /// No description provided for @catRolePrintingOfficerTitle.
  ///
  /// In en, this message translates to:
  /// **'Printing officer'**
  String get catRolePrintingOfficerTitle;

  /// No description provided for @catRolePrintingOfficerSummary.
  ///
  /// In en, this message translates to:
  /// **'Print shop — manages queue, printers, inventory, scanning, and print logs.'**
  String get catRolePrintingOfficerSummary;

  /// No description provided for @catRolePrintingOfficerMod1.
  ///
  /// In en, this message translates to:
  /// **'Printing officer workspace'**
  String get catRolePrintingOfficerMod1;

  /// No description provided for @catRolePrintingOfficerTask1.
  ///
  /// In en, this message translates to:
  /// **'Print queue'**
  String get catRolePrintingOfficerTask1;

  /// No description provided for @catRolePrintingOfficerTask2.
  ///
  /// In en, this message translates to:
  /// **'Printer maintenance'**
  String get catRolePrintingOfficerTask2;

  /// No description provided for @catRolePrintingOfficerTask3.
  ///
  /// In en, this message translates to:
  /// **'Inventory & scanning'**
  String get catRolePrintingOfficerTask3;

  /// No description provided for @catRolePrintingOfficerTask4.
  ///
  /// In en, this message translates to:
  /// **'Print logs & reports'**
  String get catRolePrintingOfficerTask4;

  /// No description provided for @catRoleParentTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent / guardian'**
  String get catRoleParentTitle;

  /// No description provided for @catRoleParentSummary.
  ///
  /// In en, this message translates to:
  /// **'Parent portal — views child progress, pays fees, requests leave, and receives school notices.'**
  String get catRoleParentSummary;

  /// No description provided for @catRoleParentMod1.
  ///
  /// In en, this message translates to:
  /// **'Parent portal'**
  String get catRoleParentMod1;

  /// No description provided for @catRoleParentMod2.
  ///
  /// In en, this message translates to:
  /// **'Finance (fees)'**
  String get catRoleParentMod2;

  /// No description provided for @catRoleParentMod3.
  ///
  /// In en, this message translates to:
  /// **'Student leave'**
  String get catRoleParentMod3;

  /// No description provided for @catRoleParentTask1.
  ///
  /// In en, this message translates to:
  /// **'Student profile & attendance'**
  String get catRoleParentTask1;

  /// No description provided for @catRoleParentTask2.
  ///
  /// In en, this message translates to:
  /// **'Results & report cards'**
  String get catRoleParentTask2;

  /// No description provided for @catRoleParentTask3.
  ///
  /// In en, this message translates to:
  /// **'Fee balances & payments'**
  String get catRoleParentTask3;

  /// No description provided for @catRoleParentTask4.
  ///
  /// In en, this message translates to:
  /// **'Leave requests'**
  String get catRoleParentTask4;

  /// No description provided for @catRoleParentTask5.
  ///
  /// In en, this message translates to:
  /// **'Transport & health updates'**
  String get catRoleParentTask5;

  /// No description provided for @catRoleParentTask6.
  ///
  /// In en, this message translates to:
  /// **'School announcements'**
  String get catRoleParentTask6;

  /// No description provided for @catSysStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get catSysStudentsTitle;

  /// No description provided for @catSysStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Admission, directory, student 360°'**
  String get catSysStudentsSubtitle;

  /// No description provided for @catSysAcademicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get catSysAcademicsTitle;

  /// No description provided for @catSysAcademicsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Classes, timetable, exams, attendance'**
  String get catSysAcademicsSubtitle;

  /// No description provided for @catSysFinanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get catSysFinanceTitle;

  /// No description provided for @catSysFinanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fees, invoices, payments, reports'**
  String get catSysFinanceSubtitle;

  /// No description provided for @catSysHrTitle.
  ///
  /// In en, this message translates to:
  /// **'Human resources'**
  String get catSysHrTitle;

  /// No description provided for @catSysHrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Employees, payroll, leave, attendance'**
  String get catSysHrSubtitle;

  /// No description provided for @catSysTransportTitle.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catSysTransportTitle;

  /// No description provided for @catSysTransportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet, routes, student assignments'**
  String get catSysTransportSubtitle;

  /// No description provided for @catSysBoardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding'**
  String get catSysBoardingTitle;

  /// No description provided for @catSysBoardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dormitories, rooms, bed allocation'**
  String get catSysBoardingSubtitle;

  /// No description provided for @catSysHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catSysHealthTitle;

  /// No description provided for @catSysHealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits and medical records'**
  String get catSysHealthSubtitle;

  /// No description provided for @catSysSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get catSysSecurityTitle;

  /// No description provided for @catSysSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gate passes and visitors'**
  String get catSysSecuritySubtitle;

  /// No description provided for @catSysParentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get catSysParentsTitle;

  /// No description provided for @catSysParentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guardian accounts and portal'**
  String get catSysParentsSubtitle;

  /// No description provided for @catSysDisciplineTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get catSysDisciplineTitle;

  /// No description provided for @catSysDisciplineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Conduct cases and incidents'**
  String get catSysDisciplineSubtitle;

  /// No description provided for @catSysKitchenTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get catSysKitchenTitle;

  /// No description provided for @catSysKitchenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meals and inventory'**
  String get catSysKitchenSubtitle;

  /// No description provided for @catSysWorkflowTitle.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get catSysWorkflowTitle;

  /// No description provided for @catSysWorkflowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approvals, requests, policy chains'**
  String get catSysWorkflowSubtitle;

  /// No description provided for @catSysSchoolAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'School administration'**
  String get catSysSchoolAdminTitle;

  /// No description provided for @catSysSchoolAdminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts, monitoring, settings'**
  String get catSysSchoolAdminSubtitle;

  /// No description provided for @catPipeStudentAdmissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Student admission'**
  String get catPipeStudentAdmissionTitle;

  /// No description provided for @catPipeStudentAdmissionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From registration to fully active enrolment'**
  String get catPipeStudentAdmissionSubtitle;

  /// No description provided for @catPipeStudentAdmissionStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Register student'**
  String get catPipeStudentAdmissionStep1Title;

  /// No description provided for @catPipeStudentAdmissionStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Complete Tanzania admission form — identity, parents, documents, health & transport.'**
  String get catPipeStudentAdmissionStep1Desc;

  /// No description provided for @catPipeStudentAdmissionStep1Role.
  ///
  /// In en, this message translates to:
  /// **'Registry / Administration'**
  String get catPipeStudentAdmissionStep1Role;

  /// No description provided for @catPipeStudentAdmissionStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Admission confirmation'**
  String get catPipeStudentAdmissionStep2Title;

  /// No description provided for @catPipeStudentAdmissionStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Interactive summary and downloadable PDF for parents and school records.'**
  String get catPipeStudentAdmissionStep2Desc;

  /// No description provided for @catPipeStudentAdmissionStep2Role.
  ///
  /// In en, this message translates to:
  /// **'Registry'**
  String get catPipeStudentAdmissionStep2Role;

  /// No description provided for @catPipeStudentAdmissionStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Academic approval'**
  String get catPipeStudentAdmissionStep3Title;

  /// No description provided for @catPipeStudentAdmissionStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Assign or confirm class and stream — required before transport, boarding, or fees.'**
  String get catPipeStudentAdmissionStep3Desc;

  /// No description provided for @catPipeStudentAdmissionStep3Role.
  ///
  /// In en, this message translates to:
  /// **'Academic office'**
  String get catPipeStudentAdmissionStep3Role;

  /// No description provided for @catPipeStudentAdmissionStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Transport assignment'**
  String get catPipeStudentAdmissionStep4Title;

  /// No description provided for @catPipeStudentAdmissionStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Head driver assigns bus, driver, route, and pickup point for day scholars.'**
  String get catPipeStudentAdmissionStep4Desc;

  /// No description provided for @catPipeStudentAdmissionStep4Role.
  ///
  /// In en, this message translates to:
  /// **'Head driver'**
  String get catPipeStudentAdmissionStep4Role;

  /// No description provided for @catPipeStudentAdmissionStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Boarding — dormitory'**
  String get catPipeStudentAdmissionStep5Title;

  /// No description provided for @catPipeStudentAdmissionStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Head matron accepts boarding students and assigns a dormitory.'**
  String get catPipeStudentAdmissionStep5Desc;

  /// No description provided for @catPipeStudentAdmissionStep5Role.
  ///
  /// In en, this message translates to:
  /// **'Head matron'**
  String get catPipeStudentAdmissionStep5Role;

  /// No description provided for @catPipeStudentAdmissionStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Boarding — room & bed'**
  String get catPipeStudentAdmissionStep6Title;

  /// No description provided for @catPipeStudentAdmissionStep6Desc.
  ///
  /// In en, this message translates to:
  /// **'Dormitory matron assigns room and bed within the dormitory.'**
  String get catPipeStudentAdmissionStep6Desc;

  /// No description provided for @catPipeStudentAdmissionStep6Role.
  ///
  /// In en, this message translates to:
  /// **'Dormitory matron'**
  String get catPipeStudentAdmissionStep6Role;

  /// No description provided for @catPipeStudentAdmissionStep7Title.
  ///
  /// In en, this message translates to:
  /// **'Fee assignment'**
  String get catPipeStudentAdmissionStep7Title;

  /// No description provided for @catPipeStudentAdmissionStep7Desc.
  ///
  /// In en, this message translates to:
  /// **'Accounts assigns tuition installments and other charges.'**
  String get catPipeStudentAdmissionStep7Desc;

  /// No description provided for @catPipeStudentAdmissionStep7Role.
  ///
  /// In en, this message translates to:
  /// **'Accounts / Finance'**
  String get catPipeStudentAdmissionStep7Role;

  /// No description provided for @catPipeStudentAdmissionStep8Title.
  ///
  /// In en, this message translates to:
  /// **'Student active'**
  String get catPipeStudentAdmissionStep8Title;

  /// No description provided for @catPipeStudentAdmissionStep8Desc.
  ///
  /// In en, this message translates to:
  /// **'Student status becomes ACTIVE — full access to academics, finance, and portals.'**
  String get catPipeStudentAdmissionStep8Desc;

  /// No description provided for @catPipeStudentAdmissionStep8Role.
  ///
  /// In en, this message translates to:
  /// **'All departments'**
  String get catPipeStudentAdmissionStep8Role;

  /// No description provided for @catPipeEmployeeEnrollmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Employee enrollment'**
  String get catPipeEmployeeEnrollmentTitle;

  /// No description provided for @catPipeEmployeeEnrollmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From HR registration to onboarded staff member'**
  String get catPipeEmployeeEnrollmentSubtitle;

  /// No description provided for @catPipeEmployeeEnrollmentStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Create employee record'**
  String get catPipeEmployeeEnrollmentStep1Title;

  /// No description provided for @catPipeEmployeeEnrollmentStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Basic info, employment, payroll, academic (teachers), medical, and document uploads.'**
  String get catPipeEmployeeEnrollmentStep1Desc;

  /// No description provided for @catPipeEmployeeEnrollmentStep1Role.
  ///
  /// In en, this message translates to:
  /// **'HR staff'**
  String get catPipeEmployeeEnrollmentStep1Role;

  /// No description provided for @catPipeEmployeeEnrollmentStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Enrollment confirmation'**
  String get catPipeEmployeeEnrollmentStep2Title;

  /// No description provided for @catPipeEmployeeEnrollmentStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Interactive onboarding packet and downloadable PDF.'**
  String get catPipeEmployeeEnrollmentStep2Desc;

  /// No description provided for @catPipeEmployeeEnrollmentStep2Role.
  ///
  /// In en, this message translates to:
  /// **'HR staff'**
  String get catPipeEmployeeEnrollmentStep2Role;

  /// No description provided for @catPipeEmployeeEnrollmentStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Teaching qualifications'**
  String get catPipeEmployeeEnrollmentStep3Title;

  /// No description provided for @catPipeEmployeeEnrollmentStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Add subject qualifications and teaching licence for teaching staff.'**
  String get catPipeEmployeeEnrollmentStep3Desc;

  /// No description provided for @catPipeEmployeeEnrollmentStep3Role.
  ///
  /// In en, this message translates to:
  /// **'HR / Academic'**
  String get catPipeEmployeeEnrollmentStep3Role;

  /// No description provided for @catPipeEmployeeEnrollmentStep4Title.
  ///
  /// In en, this message translates to:
  /// **'System account'**
  String get catPipeEmployeeEnrollmentStep4Title;

  /// No description provided for @catPipeEmployeeEnrollmentStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Administrator creates login, assigns role, and links to employee profile.'**
  String get catPipeEmployeeEnrollmentStep4Desc;

  /// No description provided for @catPipeEmployeeEnrollmentStep4Role.
  ///
  /// In en, this message translates to:
  /// **'School administrator'**
  String get catPipeEmployeeEnrollmentStep4Role;

  /// No description provided for @catPipeEmployeeEnrollmentStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Payroll setup'**
  String get catPipeEmployeeEnrollmentStep5Title;

  /// No description provided for @catPipeEmployeeEnrollmentStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Confirm bank details, statutory numbers, and salary for payroll runs.'**
  String get catPipeEmployeeEnrollmentStep5Desc;

  /// No description provided for @catPipeEmployeeEnrollmentStep5Role.
  ///
  /// In en, this message translates to:
  /// **'HR / Finance'**
  String get catPipeEmployeeEnrollmentStep5Role;

  /// No description provided for @catPipeEmployeeEnrollmentStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Induction complete'**
  String get catPipeEmployeeEnrollmentStep6Title;

  /// No description provided for @catPipeEmployeeEnrollmentStep6Desc.
  ///
  /// In en, this message translates to:
  /// **'Employee is active — attendance, leave, and self-service available.'**
  String get catPipeEmployeeEnrollmentStep6Desc;

  /// No description provided for @catPipeEmployeeEnrollmentStep6Role.
  ///
  /// In en, this message translates to:
  /// **'Department head'**
  String get catPipeEmployeeEnrollmentStep6Role;

  /// No description provided for @catPipeStudentLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Student leave & gate pass'**
  String get catPipeStudentLeaveTitle;

  /// No description provided for @catPipeStudentLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Parent request through clearance to exit'**
  String get catPipeStudentLeaveSubtitle;

  /// No description provided for @catPipeStudentLeaveStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Leave request'**
  String get catPipeStudentLeaveStep1Title;

  /// No description provided for @catPipeStudentLeaveStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Parent or guardian submits leave request via portal or class teacher.'**
  String get catPipeStudentLeaveStep1Desc;

  /// No description provided for @catPipeStudentLeaveStep1Role.
  ///
  /// In en, this message translates to:
  /// **'Parent / Class teacher'**
  String get catPipeStudentLeaveStep1Role;

  /// No description provided for @catPipeStudentLeaveStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Class teacher review'**
  String get catPipeStudentLeaveStep2Title;

  /// No description provided for @catPipeStudentLeaveStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Class teacher confirms attendance impact and forwards request.'**
  String get catPipeStudentLeaveStep2Desc;

  /// No description provided for @catPipeStudentLeaveStep2Role.
  ///
  /// In en, this message translates to:
  /// **'Class teacher'**
  String get catPipeStudentLeaveStep2Role;

  /// No description provided for @catPipeStudentLeaveStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Approval chain'**
  String get catPipeStudentLeaveStep3Title;

  /// No description provided for @catPipeStudentLeaveStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Headmaster, boarding, health, or security review depending on leave type.'**
  String get catPipeStudentLeaveStep3Desc;

  /// No description provided for @catPipeStudentLeaveStep3Role.
  ///
  /// In en, this message translates to:
  /// **'Approvers'**
  String get catPipeStudentLeaveStep3Role;

  /// No description provided for @catPipeStudentLeaveStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Gate pass issued'**
  String get catPipeStudentLeaveStep4Title;

  /// No description provided for @catPipeStudentLeaveStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Security issues gate pass for student exit and return.'**
  String get catPipeStudentLeaveStep4Desc;

  /// No description provided for @catPipeStudentLeaveStep4Role.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get catPipeStudentLeaveStep4Role;

  /// No description provided for @catPipeHrLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff leave'**
  String get catPipeHrLeaveTitle;

  /// No description provided for @catPipeHrLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Employee leave request and approval'**
  String get catPipeHrLeaveSubtitle;

  /// No description provided for @catPipeHrLeaveStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Request leave'**
  String get catPipeHrLeaveStep1Title;

  /// No description provided for @catPipeHrLeaveStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Employee submits annual, sick, maternity, or other leave with dates and reason.'**
  String get catPipeHrLeaveStep1Desc;

  /// No description provided for @catPipeHrLeaveStep1Role.
  ///
  /// In en, this message translates to:
  /// **'Employee / HR'**
  String get catPipeHrLeaveStep1Role;

  /// No description provided for @catPipeHrLeaveStep2Title.
  ///
  /// In en, this message translates to:
  /// **'HR review'**
  String get catPipeHrLeaveStep2Title;

  /// No description provided for @catPipeHrLeaveStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'HR verifies balance, coverage, and forwards to headmaster if required.'**
  String get catPipeHrLeaveStep2Desc;

  /// No description provided for @catPipeHrLeaveStep2Role.
  ///
  /// In en, this message translates to:
  /// **'HR staff'**
  String get catPipeHrLeaveStep2Role;

  /// No description provided for @catPipeHrLeaveStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Headmaster approval'**
  String get catPipeHrLeaveStep3Title;

  /// No description provided for @catPipeHrLeaveStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Final approval for extended or sensitive leave types.'**
  String get catPipeHrLeaveStep3Desc;

  /// No description provided for @catPipeHrLeaveStep3Role.
  ///
  /// In en, this message translates to:
  /// **'Headmaster'**
  String get catPipeHrLeaveStep3Role;

  /// No description provided for @catPipeHrLeaveStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Leave recorded'**
  String get catPipeHrLeaveStep4Title;

  /// No description provided for @catPipeHrLeaveStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Approved leave updates balances and attendance expectations.'**
  String get catPipeHrLeaveStep4Desc;

  /// No description provided for @catPipeHrLeaveStep4Role.
  ///
  /// In en, this message translates to:
  /// **'HR'**
  String get catPipeHrLeaveStep4Role;

  /// No description provided for @catPipeMarksResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Marks & report cards'**
  String get catPipeMarksResultsTitle;

  /// No description provided for @catPipeMarksResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From teacher entry to published results'**
  String get catPipeMarksResultsSubtitle;

  /// No description provided for @catPipeMarksResultsStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Enter marks'**
  String get catPipeMarksResultsStep1Title;

  /// No description provided for @catPipeMarksResultsStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Subject teachers record continuous assessment and exam scores.'**
  String get catPipeMarksResultsStep1Desc;

  /// No description provided for @catPipeMarksResultsStep1Role.
  ///
  /// In en, this message translates to:
  /// **'Subject teacher'**
  String get catPipeMarksResultsStep1Role;

  /// No description provided for @catPipeMarksResultsStep2Title.
  ///
  /// In en, this message translates to:
  /// **'HOD approval'**
  String get catPipeMarksResultsStep2Title;

  /// No description provided for @catPipeMarksResultsStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Head of department reviews and approves class marks.'**
  String get catPipeMarksResultsStep2Desc;

  /// No description provided for @catPipeMarksResultsStep2Role.
  ///
  /// In en, this message translates to:
  /// **'Head of department'**
  String get catPipeMarksResultsStep2Role;

  /// No description provided for @catPipeMarksResultsStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Result processing'**
  String get catPipeMarksResultsStep3Title;

  /// No description provided for @catPipeMarksResultsStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Academic master computes rankings, GPA, and divisions.'**
  String get catPipeMarksResultsStep3Desc;

  /// No description provided for @catPipeMarksResultsStep3Role.
  ///
  /// In en, this message translates to:
  /// **'Academic master'**
  String get catPipeMarksResultsStep3Role;

  /// No description provided for @catPipeMarksResultsStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Generate report cards'**
  String get catPipeMarksResultsStep4Title;

  /// No description provided for @catPipeMarksResultsStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Academic office generates draft report cards from approved results.'**
  String get catPipeMarksResultsStep4Desc;

  /// No description provided for @catPipeMarksResultsStep4Role.
  ///
  /// In en, this message translates to:
  /// **'Academic office'**
  String get catPipeMarksResultsStep4Role;

  /// No description provided for @catPipeMarksResultsStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Headmaster approval'**
  String get catPipeMarksResultsStep5Title;

  /// No description provided for @catPipeMarksResultsStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Headmaster reviews and approves — report cards are then released to parents automatically.'**
  String get catPipeMarksResultsStep5Desc;

  /// No description provided for @catPipeMarksResultsStep5Role.
  ///
  /// In en, this message translates to:
  /// **'Headmaster'**
  String get catPipeMarksResultsStep5Role;

  /// No description provided for @catPipeFeeCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Fee collection'**
  String get catPipeFeeCollectionTitle;

  /// No description provided for @catPipeFeeCollectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assign charges, invoice, and collect payment'**
  String get catPipeFeeCollectionSubtitle;

  /// No description provided for @catPipeFeeCollectionStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Fee assignment'**
  String get catPipeFeeCollectionStep1Title;

  /// No description provided for @catPipeFeeCollectionStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Assign fee structure during admission or at term start.'**
  String get catPipeFeeCollectionStep1Desc;

  /// No description provided for @catPipeFeeCollectionStep1Role.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get catPipeFeeCollectionStep1Role;

  /// No description provided for @catPipeFeeCollectionStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get catPipeFeeCollectionStep2Title;

  /// No description provided for @catPipeFeeCollectionStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Generate invoices and track outstanding balances per student.'**
  String get catPipeFeeCollectionStep2Desc;

  /// No description provided for @catPipeFeeCollectionStep2Role.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get catPipeFeeCollectionStep2Role;

  /// No description provided for @catPipeFeeCollectionStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get catPipeFeeCollectionStep3Title;

  /// No description provided for @catPipeFeeCollectionStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Collect cash, mobile money, or bank transfer and issue receipt.'**
  String get catPipeFeeCollectionStep3Desc;

  /// No description provided for @catPipeFeeCollectionStep3Role.
  ///
  /// In en, this message translates to:
  /// **'Cashier / Accounts'**
  String get catPipeFeeCollectionStep3Role;

  /// No description provided for @catPipeFeeCollectionStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get catPipeFeeCollectionStep4Title;

  /// No description provided for @catPipeFeeCollectionStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Collection summaries, defaulters, and financial reports.'**
  String get catPipeFeeCollectionStep4Desc;

  /// No description provided for @catPipeFeeCollectionStep4Role.
  ///
  /// In en, this message translates to:
  /// **'Finance / Director'**
  String get catPipeFeeCollectionStep4Role;

  /// No description provided for @catPipeApprovalsHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Central approvals'**
  String get catPipeApprovalsHubTitle;

  /// No description provided for @catPipeApprovalsHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All pending workflow requests in one place'**
  String get catPipeApprovalsHubSubtitle;

  /// No description provided for @catPipeApprovalsHubStep1Title.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get catPipeApprovalsHubStep1Title;

  /// No description provided for @catPipeApprovalsHubStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'View requests you submitted and their current stage.'**
  String get catPipeApprovalsHubStep1Desc;

  /// No description provided for @catPipeApprovalsHubStep1Role.
  ///
  /// In en, this message translates to:
  /// **'Any staff'**
  String get catPipeApprovalsHubStep1Role;

  /// No description provided for @catPipeApprovalsHubStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Act on pending items'**
  String get catPipeApprovalsHubStep2Title;

  /// No description provided for @catPipeApprovalsHubStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Approve, reject, or forward items assigned to your role.'**
  String get catPipeApprovalsHubStep2Desc;

  /// No description provided for @catPipeApprovalsHubStep2Role.
  ///
  /// In en, this message translates to:
  /// **'Approvers'**
  String get catPipeApprovalsHubStep2Role;

  /// No description provided for @catPipeApprovalsHubStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Workflow analytics'**
  String get catPipeApprovalsHubStep3Title;

  /// No description provided for @catPipeApprovalsHubStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'SLA, throughput, and backlog monitoring.'**
  String get catPipeApprovalsHubStep3Desc;

  /// No description provided for @catPipeApprovalsHubStep3Role.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get catPipeApprovalsHubStep3Role;

  /// No description provided for @catPipeApprovalsHubStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Policy settings'**
  String get catPipeApprovalsHubStep4Title;

  /// No description provided for @catPipeApprovalsHubStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Configure approval chains per school structure.'**
  String get catPipeApprovalsHubStep4Desc;

  /// No description provided for @catPipeApprovalsHubStep4Role.
  ///
  /// In en, this message translates to:
  /// **'School administrator'**
  String get catPipeApprovalsHubStep4Role;

  /// No description provided for @catModAcademicsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get catModAcademicsEyebrow;

  /// No description provided for @catModAcademicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get catModAcademicsTitle;

  /// No description provided for @catModAcademicsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Classes, subjects, timetables, attendance, and examinations'**
  String get catModAcademicsSubtitle;

  /// No description provided for @catModAcademicsTabClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get catModAcademicsTabClasses;

  /// No description provided for @catModAcademicsColClassesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get catModAcademicsColClassesName;

  /// No description provided for @catModAcademicsColClassesStream.
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get catModAcademicsColClassesStream;

  /// No description provided for @catModAcademicsColClassesStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get catModAcademicsColClassesStudents;

  /// No description provided for @catModAcademicsColClassesClassteacher.
  ///
  /// In en, this message translates to:
  /// **'Class teacher'**
  String get catModAcademicsColClassesClassteacher;

  /// No description provided for @catModAcademicsTabSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get catModAcademicsTabSubjects;

  /// No description provided for @catModAcademicsColSubjectsCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get catModAcademicsColSubjectsCode;

  /// No description provided for @catModAcademicsColSubjectsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get catModAcademicsColSubjectsName;

  /// No description provided for @catModAcademicsColSubjectsLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get catModAcademicsColSubjectsLevel;

  /// No description provided for @catModAcademicsColSubjectsTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get catModAcademicsColSubjectsTeacher;

  /// No description provided for @catModAcademicsTabTimetable.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get catModAcademicsTabTimetable;

  /// No description provided for @catModAcademicsColTimetableClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get catModAcademicsColTimetableClass;

  /// No description provided for @catModAcademicsColTimetableDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get catModAcademicsColTimetableDay;

  /// No description provided for @catModAcademicsColTimetablePeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get catModAcademicsColTimetablePeriod;

  /// No description provided for @catModAcademicsColTimetableSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get catModAcademicsColTimetableSubject;

  /// No description provided for @catModAcademicsColTimetableRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get catModAcademicsColTimetableRoom;

  /// No description provided for @catModAcademicsTabAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get catModAcademicsTabAttendance;

  /// No description provided for @catModAcademicsColAttendanceDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get catModAcademicsColAttendanceDate;

  /// No description provided for @catModAcademicsColAttendanceClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get catModAcademicsColAttendanceClass;

  /// No description provided for @catModAcademicsColAttendancePresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get catModAcademicsColAttendancePresent;

  /// No description provided for @catModAcademicsColAttendanceAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get catModAcademicsColAttendanceAbsent;

  /// No description provided for @catModAcademicsColAttendanceLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get catModAcademicsColAttendanceLate;

  /// No description provided for @catModAcademicsTabExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get catModAcademicsTabExams;

  /// No description provided for @catModAcademicsColExamsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get catModAcademicsColExamsName;

  /// No description provided for @catModAcademicsColExamsTerm.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get catModAcademicsColExamsTerm;

  /// No description provided for @catModAcademicsColExamsStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get catModAcademicsColExamsStart;

  /// No description provided for @catModAcademicsColExamsEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get catModAcademicsColExamsEnd;

  /// No description provided for @catModAcademicsColExamsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get catModAcademicsColExamsStatus;

  /// No description provided for @catModBoardingEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Residential'**
  String get catModBoardingEyebrow;

  /// No description provided for @catModBoardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding'**
  String get catModBoardingTitle;

  /// No description provided for @catModBoardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dormitories, room allocations, and occupancy'**
  String get catModBoardingSubtitle;

  /// No description provided for @catModBoardingTabDormitories.
  ///
  /// In en, this message translates to:
  /// **'Dormitories'**
  String get catModBoardingTabDormitories;

  /// No description provided for @catModBoardingColDormitoriesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get catModBoardingColDormitoriesName;

  /// No description provided for @catModBoardingColDormitoriesGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get catModBoardingColDormitoriesGender;

  /// No description provided for @catModBoardingColDormitoriesCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get catModBoardingColDormitoriesCapacity;

  /// No description provided for @catModBoardingColDormitoriesOccupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get catModBoardingColDormitoriesOccupied;

  /// No description provided for @catModBoardingTabAllocations.
  ///
  /// In en, this message translates to:
  /// **'Allocations'**
  String get catModBoardingTabAllocations;

  /// No description provided for @catModBoardingColAllocationsStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get catModBoardingColAllocationsStudent;

  /// No description provided for @catModBoardingColAllocationsDormitory.
  ///
  /// In en, this message translates to:
  /// **'Dormitory'**
  String get catModBoardingColAllocationsDormitory;

  /// No description provided for @catModBoardingColAllocationsRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get catModBoardingColAllocationsRoom;

  /// No description provided for @catModBoardingColAllocationsBed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get catModBoardingColAllocationsBed;

  /// No description provided for @catModBoardingColAllocationsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get catModBoardingColAllocationsStatus;

  /// No description provided for @catModHealthEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Clinic'**
  String get catModHealthEyebrow;

  /// No description provided for @catModHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catModHealthTitle;

  /// No description provided for @catModHealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Medical records, clinic visits, and medication tracking'**
  String get catModHealthSubtitle;

  /// No description provided for @catModHealthTabMedicalrecords.
  ///
  /// In en, this message translates to:
  /// **'Medical records'**
  String get catModHealthTabMedicalrecords;

  /// No description provided for @catModHealthColMedicalrecordsStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get catModHealthColMedicalrecordsStudent;

  /// No description provided for @catModHealthColMedicalrecordsBloodgroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get catModHealthColMedicalrecordsBloodgroup;

  /// No description provided for @catModHealthColMedicalrecordsAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get catModHealthColMedicalrecordsAllergies;

  /// No description provided for @catModHealthColMedicalrecordsChronic.
  ///
  /// In en, this message translates to:
  /// **'Chronic'**
  String get catModHealthColMedicalrecordsChronic;

  /// No description provided for @catModHealthTabClinicvisits.
  ///
  /// In en, this message translates to:
  /// **'Clinic visits'**
  String get catModHealthTabClinicvisits;

  /// No description provided for @catModHealthColClinicvisitsStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get catModHealthColClinicvisitsStudent;

  /// No description provided for @catModHealthColClinicvisitsDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get catModHealthColClinicvisitsDate;

  /// No description provided for @catModHealthColClinicvisitsComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get catModHealthColClinicvisitsComplaint;

  /// No description provided for @catModHealthColClinicvisitsOutcome.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get catModHealthColClinicvisitsOutcome;

  /// No description provided for @catModSecurityEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Campus'**
  String get catModSecurityEyebrow;

  /// No description provided for @catModSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get catModSecurityTitle;

  /// No description provided for @catModSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gate passes, visitors, and clearance'**
  String get catModSecuritySubtitle;

  /// No description provided for @catModSecurityTabGatepasses.
  ///
  /// In en, this message translates to:
  /// **'Gate passes'**
  String get catModSecurityTabGatepasses;

  /// No description provided for @catModSecurityColGatepassesStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get catModSecurityColGatepassesStudent;

  /// No description provided for @catModSecurityColGatepassesType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get catModSecurityColGatepassesType;

  /// No description provided for @catModSecurityColGatepassesFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get catModSecurityColGatepassesFrom;

  /// No description provided for @catModSecurityColGatepassesTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get catModSecurityColGatepassesTo;

  /// No description provided for @catModSecurityColGatepassesStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get catModSecurityColGatepassesStatus;

  /// No description provided for @catModSecurityTabVisitors.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get catModSecurityTabVisitors;

  /// No description provided for @catModSecurityColVisitorsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get catModSecurityColVisitorsName;

  /// No description provided for @catModSecurityColVisitorsPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get catModSecurityColVisitorsPurpose;

  /// No description provided for @catModSecurityColVisitorsHost.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get catModSecurityColVisitorsHost;

  /// No description provided for @catModSecurityColVisitorsCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get catModSecurityColVisitorsCheckIn;

  /// No description provided for @catModSecurityColVisitorsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get catModSecurityColVisitorsStatus;

  /// No description provided for @catModDisciplineEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Conduct'**
  String get catModDisciplineEyebrow;

  /// No description provided for @catModDisciplineTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get catModDisciplineTitle;

  /// No description provided for @catModDisciplineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Behavior cases, sanctions, and follow-up'**
  String get catModDisciplineSubtitle;

  /// No description provided for @catModDisciplineTabCases.
  ///
  /// In en, this message translates to:
  /// **'Cases'**
  String get catModDisciplineTabCases;

  /// No description provided for @catModDisciplineColCasesStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get catModDisciplineColCasesStudent;

  /// No description provided for @catModDisciplineColCasesIncident.
  ///
  /// In en, this message translates to:
  /// **'Incident'**
  String get catModDisciplineColCasesIncident;

  /// No description provided for @catModDisciplineColCasesDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get catModDisciplineColCasesDate;

  /// No description provided for @catModDisciplineColCasesSanction.
  ///
  /// In en, this message translates to:
  /// **'Sanction'**
  String get catModDisciplineColCasesSanction;

  /// No description provided for @catModDisciplineColCasesStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get catModDisciplineColCasesStatus;

  /// No description provided for @catModTransportEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Fleet'**
  String get catModTransportEyebrow;

  /// No description provided for @catModTransportTitle.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catModTransportTitle;

  /// No description provided for @catModTransportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles, routes, and student pickup'**
  String get catModTransportSubtitle;

  /// No description provided for @catModTransportTabVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get catModTransportTabVehicles;

  /// No description provided for @catModTransportColVehiclesPlate.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get catModTransportColVehiclesPlate;

  /// No description provided for @catModTransportColVehiclesType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get catModTransportColVehiclesType;

  /// No description provided for @catModTransportColVehiclesCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get catModTransportColVehiclesCapacity;

  /// No description provided for @catModTransportColVehiclesDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get catModTransportColVehiclesDriver;

  /// No description provided for @catModTransportColVehiclesStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get catModTransportColVehiclesStatus;

  /// No description provided for @catModTransportTabRoutes.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get catModTransportTabRoutes;

  /// No description provided for @catModTransportColRoutesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get catModTransportColRoutesName;

  /// No description provided for @catModTransportColRoutesVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get catModTransportColRoutesVehicle;

  /// No description provided for @catModTransportColRoutesStops.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get catModTransportColRoutesStops;

  /// No description provided for @catModTransportColRoutesStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get catModTransportColRoutesStudents;

  /// No description provided for @catModKitchenEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Catering'**
  String get catModKitchenEyebrow;

  /// No description provided for @catModKitchenTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get catModKitchenTitle;

  /// No description provided for @catModKitchenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meal schedules, dietary needs, and inventory'**
  String get catModKitchenSubtitle;

  /// No description provided for @catModKitchenTabMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get catModKitchenTabMeals;

  /// No description provided for @catModKitchenColMealsDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get catModKitchenColMealsDate;

  /// No description provided for @catModKitchenColMealsMeal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get catModKitchenColMealsMeal;

  /// No description provided for @catModKitchenColMealsMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get catModKitchenColMealsMenu;

  /// No description provided for @catModKitchenColMealsNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get catModKitchenColMealsNotes;

  /// No description provided for @catModKitchenTabInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get catModKitchenTabInventory;

  /// No description provided for @catModKitchenColInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get catModKitchenColInventoryItem;

  /// No description provided for @catModKitchenColInventoryQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get catModKitchenColInventoryQuantity;

  /// No description provided for @catModKitchenColInventoryUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get catModKitchenColInventoryUnit;

  /// No description provided for @catModKitchenColInventoryReorderat.
  ///
  /// In en, this message translates to:
  /// **'Reorder at'**
  String get catModKitchenColInventoryReorderat;

  /// No description provided for @catModNotificationsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Comms'**
  String get catModNotificationsEyebrow;

  /// No description provided for @catModNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get catModNotificationsTitle;

  /// No description provided for @catModNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'In-app, SMS, email, and push delivery'**
  String get catModNotificationsSubtitle;

  /// No description provided for @catModNotificationsTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catModNotificationsTabAll;

  /// No description provided for @catModNotificationsColAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get catModNotificationsColAllTitle;

  /// No description provided for @catModNotificationsColAllBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get catModNotificationsColAllBody;

  /// No description provided for @catModNotificationsColAllChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get catModNotificationsColAllChannel;

  /// No description provided for @catModNotificationsColAllRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get catModNotificationsColAllRead;

  /// No description provided for @catModNotificationsColAllCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get catModNotificationsColAllCreated;

  /// No description provided for @catModParentsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get catModParentsEyebrow;

  /// No description provided for @catModParentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get catModParentsTitle;

  /// No description provided for @catModParentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guardian accounts and student links'**
  String get catModParentsSubtitle;

  /// No description provided for @catModParentsTabDirectory.
  ///
  /// In en, this message translates to:
  /// **'Directory'**
  String get catModParentsTabDirectory;

  /// No description provided for @catModParentsColDirectoryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get catModParentsColDirectoryName;

  /// No description provided for @catModParentsColDirectoryEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get catModParentsColDirectoryEmail;

  /// No description provided for @catModParentsColDirectoryPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get catModParentsColDirectoryPhone;

  /// No description provided for @catModParentsColDirectoryChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get catModParentsColDirectoryChildren;

  /// No description provided for @hcHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Head Chef'**
  String get hcHubTitle;

  /// No description provided for @hcHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen operations, meals & food safety'**
  String get hcHubSubtitle;

  /// No description provided for @hcModulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your modules'**
  String get hcModulesTitle;

  /// No description provided for @hcDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meal planning, kitchen operations & food safety'**
  String get hcDashboardSubtitle;

  /// No description provided for @hcLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading kitchen overview…'**
  String get hcLoadingOverview;

  /// No description provided for @hcDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Chef'**
  String get hcDefaultName;

  /// No description provided for @hcWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Manage meal schedules, inventory, kitchen staff, and food safety compliance.'**
  String get hcWelcomeMessage;

  /// No description provided for @hcKitchenOverview.
  ///
  /// In en, this message translates to:
  /// **'Kitchen overview'**
  String get hcKitchenOverview;

  /// No description provided for @hcInventorySummary.
  ///
  /// In en, this message translates to:
  /// **'Inventory summary'**
  String get hcInventorySummary;

  /// No description provided for @hcDailyWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Daily workflow'**
  String get hcDailyWorkflow;

  /// No description provided for @hcKpiMealsToday.
  ///
  /// In en, this message translates to:
  /// **'Meals today'**
  String get hcKpiMealsToday;

  /// No description provided for @hcKpiStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get hcKpiStudents;

  /// No description provided for @hcKpiStaffMeals.
  ///
  /// In en, this message translates to:
  /// **'Staff meals'**
  String get hcKpiStaffMeals;

  /// No description provided for @hcKpiSpecialDiets.
  ///
  /// In en, this message translates to:
  /// **'Special diets'**
  String get hcKpiSpecialDiets;

  /// No description provided for @hcKpiActiveStaff.
  ///
  /// In en, this message translates to:
  /// **'Active staff'**
  String get hcKpiActiveStaff;

  /// No description provided for @hcKpiLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get hcKpiLowStock;

  /// No description provided for @hcKpiOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get hcKpiOutOfStock;

  /// No description provided for @hcKpiExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring'**
  String get hcKpiExpiring;

  /// No description provided for @hcKpiDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get hcKpiDeliveries;

  /// No description provided for @hcQuickMealSchedule.
  ///
  /// In en, this message translates to:
  /// **'Check today\'s meal schedule'**
  String get hcQuickMealSchedule;

  /// No description provided for @hcQuickIngredients.
  ///
  /// In en, this message translates to:
  /// **'Review available ingredients'**
  String get hcQuickIngredients;

  /// No description provided for @hcQuickStaffDuties.
  ///
  /// In en, this message translates to:
  /// **'Assign kitchen staff duties'**
  String get hcQuickStaffDuties;

  /// No description provided for @hcQuickHygiene.
  ///
  /// In en, this message translates to:
  /// **'Inspect kitchen hygiene'**
  String get hcQuickHygiene;

  /// No description provided for @hcModMealPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal planning'**
  String get hcModMealPlansTitle;

  /// No description provided for @hcModMealPlansSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly breakfast, lunch & dinner schedules'**
  String get hcModMealPlansSubtitle;

  /// No description provided for @hcModMenusTitle.
  ///
  /// In en, this message translates to:
  /// **'Menu management'**
  String get hcModMenusTitle;

  /// No description provided for @hcModMenusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Menus, ingredients & nutrition info'**
  String get hcModMenusSubtitle;

  /// No description provided for @hcModAllocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal allocation'**
  String get hcModAllocationTitle;

  /// No description provided for @hcModAllocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Boarding, day scholars & staff meals'**
  String get hcModAllocationSubtitle;

  /// No description provided for @hcModDietsTitle.
  ///
  /// In en, this message translates to:
  /// **'Special diets'**
  String get hcModDietsTitle;

  /// No description provided for @hcModDietsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Medical, allergy & religious requirements'**
  String get hcModDietsSubtitle;

  /// No description provided for @hcModInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen inventory'**
  String get hcModInventoryTitle;

  /// No description provided for @hcModInventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stock levels, usage & expiry tracking'**
  String get hcModInventorySubtitle;

  /// No description provided for @hcModStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock requests'**
  String get hcModStockTitle;

  /// No description provided for @hcModStockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit food & supply requests'**
  String get hcModStockSubtitle;

  /// No description provided for @hcModStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen staff'**
  String get hcModStaffTitle;

  /// No description provided for @hcModStaffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Duty schedules & task assignments'**
  String get hcModStaffSubtitle;

  /// No description provided for @hcModPreparationTitle.
  ///
  /// In en, this message translates to:
  /// **'Food preparation'**
  String get hcModPreparationTitle;

  /// No description provided for @hcModPreparationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prep time, serving & completion status'**
  String get hcModPreparationSubtitle;

  /// No description provided for @hcModHygieneTitle.
  ///
  /// In en, this message translates to:
  /// **'Food safety'**
  String get hcModHygieneTitle;

  /// No description provided for @hcModHygieneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hygiene inspections & compliance'**
  String get hcModHygieneSubtitle;

  /// No description provided for @hcModEquipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get hcModEquipmentTitle;

  /// No description provided for @hcModEquipmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stoves, ovens, fridges & maintenance'**
  String get hcModEquipmentSubtitle;

  /// No description provided for @hcModServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal service'**
  String get hcModServiceTitle;

  /// No description provided for @hcModServiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meals prepared, served & leftovers'**
  String get hcModServiceSubtitle;

  /// No description provided for @hcModWastageTitle.
  ///
  /// In en, this message translates to:
  /// **'Wastage'**
  String get hcModWastageTitle;

  /// No description provided for @hcModWastageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Food waste, spoilage & overstock losses'**
  String get hcModWastageSubtitle;

  /// No description provided for @hcModCommsTitle.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get hcModCommsTitle;

  /// No description provided for @hcModCommsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Storekeeper, procurement & administration'**
  String get hcModCommsSubtitle;

  /// No description provided for @hcModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen reports'**
  String get hcModReportsTitle;

  /// No description provided for @hcModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meals, inventory, safety & wastage analytics'**
  String get hcModReportsSubtitle;

  /// No description provided for @hcAddMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Add meal plan'**
  String get hcAddMealPlan;

  /// No description provided for @hcMealPlanDialog.
  ///
  /// In en, this message translates to:
  /// **'Meal plan'**
  String get hcMealPlanDialog;

  /// No description provided for @hcFieldMealDate.
  ///
  /// In en, this message translates to:
  /// **'Meal date (YYYY-MM-DD)'**
  String get hcFieldMealDate;

  /// No description provided for @hcFieldMealType.
  ///
  /// In en, this message translates to:
  /// **'Meal type (breakfast/lunch/dinner)'**
  String get hcFieldMealType;

  /// No description provided for @hcFieldMenuItems.
  ///
  /// In en, this message translates to:
  /// **'Menu items (comma-separated)'**
  String get hcFieldMenuItems;

  /// No description provided for @hcFieldExpectedStudents.
  ///
  /// In en, this message translates to:
  /// **'Expected students'**
  String get hcFieldExpectedStudents;

  /// No description provided for @hcMealPlanCreated.
  ///
  /// In en, this message translates to:
  /// **'Meal plan created'**
  String get hcMealPlanCreated;

  /// No description provided for @hcAddMenu.
  ///
  /// In en, this message translates to:
  /// **'Add menu'**
  String get hcAddMenu;

  /// No description provided for @hcKitchenMenuDialog.
  ///
  /// In en, this message translates to:
  /// **'Kitchen menu'**
  String get hcKitchenMenuDialog;

  /// No description provided for @hcFieldMenuName.
  ///
  /// In en, this message translates to:
  /// **'Menu name'**
  String get hcFieldMenuName;

  /// No description provided for @hcFieldMealCategory.
  ///
  /// In en, this message translates to:
  /// **'Meal category'**
  String get hcFieldMealCategory;

  /// No description provided for @hcFieldIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients (comma-separated)'**
  String get hcFieldIngredients;

  /// No description provided for @hcFieldNutritionalInfo.
  ///
  /// In en, this message translates to:
  /// **'Nutritional info'**
  String get hcFieldNutritionalInfo;

  /// No description provided for @hcMenuCreated.
  ///
  /// In en, this message translates to:
  /// **'Menu created'**
  String get hcMenuCreated;

  /// No description provided for @hcKpiBoardingStudents.
  ///
  /// In en, this message translates to:
  /// **'Boarding students'**
  String get hcKpiBoardingStudents;

  /// No description provided for @hcKpiDayScholars.
  ///
  /// In en, this message translates to:
  /// **'Day scholars'**
  String get hcKpiDayScholars;

  /// No description provided for @hcKpiExpectedToday.
  ///
  /// In en, this message translates to:
  /// **'Expected today'**
  String get hcKpiExpectedToday;

  /// No description provided for @hcKpiServedToday.
  ///
  /// In en, this message translates to:
  /// **'Served today'**
  String get hcKpiServedToday;

  /// No description provided for @hcAddDietRecord.
  ///
  /// In en, this message translates to:
  /// **'Add diet record'**
  String get hcAddDietRecord;

  /// No description provided for @hcSpecialDietDialog.
  ///
  /// In en, this message translates to:
  /// **'Special diet'**
  String get hcSpecialDietDialog;

  /// No description provided for @hcFieldClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get hcFieldClass;

  /// No description provided for @hcFieldDietType.
  ///
  /// In en, this message translates to:
  /// **'Diet type'**
  String get hcFieldDietType;

  /// No description provided for @hcFieldRestrictions.
  ///
  /// In en, this message translates to:
  /// **'Restrictions / notes'**
  String get hcFieldRestrictions;

  /// No description provided for @hcSpecialDietRecorded.
  ///
  /// In en, this message translates to:
  /// **'Special diet recorded'**
  String get hcSpecialDietRecorded;

  /// No description provided for @hcRequestStock.
  ///
  /// In en, this message translates to:
  /// **'Request stock'**
  String get hcRequestStock;

  /// No description provided for @hcStockRequestDialog.
  ///
  /// In en, this message translates to:
  /// **'Stock request'**
  String get hcStockRequestDialog;

  /// No description provided for @hcFieldItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get hcFieldItem;

  /// No description provided for @hcFieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get hcFieldQuantity;

  /// No description provided for @hcFieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit (kg, L, etc.)'**
  String get hcFieldUnit;

  /// No description provided for @hcFieldReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get hcFieldReason;

  /// No description provided for @hcStockRequestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Stock request submitted'**
  String get hcStockRequestSubmitted;

  /// No description provided for @hcAssignDuty.
  ///
  /// In en, this message translates to:
  /// **'Assign duty'**
  String get hcAssignDuty;

  /// No description provided for @hcFieldStaffName.
  ///
  /// In en, this message translates to:
  /// **'Staff name'**
  String get hcFieldStaffName;

  /// No description provided for @hcFieldRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get hcFieldRole;

  /// No description provided for @hcFieldShift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get hcFieldShift;

  /// No description provided for @hcFieldDutyTask.
  ///
  /// In en, this message translates to:
  /// **'Duty / task'**
  String get hcFieldDutyTask;

  /// No description provided for @hcDutyAssigned.
  ///
  /// In en, this message translates to:
  /// **'Duty assigned'**
  String get hcDutyAssigned;

  /// No description provided for @hcRecordPrep.
  ///
  /// In en, this message translates to:
  /// **'Record prep'**
  String get hcRecordPrep;

  /// No description provided for @hcFoodPreparationDialog.
  ///
  /// In en, this message translates to:
  /// **'Food preparation'**
  String get hcFoodPreparationDialog;

  /// No description provided for @hcFieldPreparationTime.
  ///
  /// In en, this message translates to:
  /// **'Preparation time'**
  String get hcFieldPreparationTime;

  /// No description provided for @hcFieldServingTime.
  ///
  /// In en, this message translates to:
  /// **'Serving time'**
  String get hcFieldServingTime;

  /// No description provided for @hcPreparationRecorded.
  ///
  /// In en, this message translates to:
  /// **'Preparation recorded'**
  String get hcPreparationRecorded;

  /// No description provided for @hcRecordInspection.
  ///
  /// In en, this message translates to:
  /// **'Record inspection'**
  String get hcRecordInspection;

  /// No description provided for @hcHygieneInspectionDialog.
  ///
  /// In en, this message translates to:
  /// **'Hygiene inspection'**
  String get hcHygieneInspectionDialog;

  /// No description provided for @hcFieldKitchenCleanliness.
  ///
  /// In en, this message translates to:
  /// **'Kitchen cleanliness'**
  String get hcFieldKitchenCleanliness;

  /// No description provided for @hcFieldStaffHygiene.
  ///
  /// In en, this message translates to:
  /// **'Staff hygiene'**
  String get hcFieldStaffHygiene;

  /// No description provided for @hcFieldEquipmentCleanliness.
  ///
  /// In en, this message translates to:
  /// **'Equipment cleanliness'**
  String get hcFieldEquipmentCleanliness;

  /// No description provided for @hcFieldStorageConditions.
  ///
  /// In en, this message translates to:
  /// **'Storage conditions'**
  String get hcFieldStorageConditions;

  /// No description provided for @hcInspectionRecorded.
  ///
  /// In en, this message translates to:
  /// **'Inspection recorded'**
  String get hcInspectionRecorded;

  /// No description provided for @hcReportMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Report maintenance'**
  String get hcReportMaintenance;

  /// No description provided for @hcEquipmentMaintenanceDialog.
  ///
  /// In en, this message translates to:
  /// **'Equipment maintenance'**
  String get hcEquipmentMaintenanceDialog;

  /// No description provided for @hcFieldEquipmentName.
  ///
  /// In en, this message translates to:
  /// **'Equipment name'**
  String get hcFieldEquipmentName;

  /// No description provided for @hcFieldEquipmentType.
  ///
  /// In en, this message translates to:
  /// **'Equipment type'**
  String get hcFieldEquipmentType;

  /// No description provided for @hcFieldEquipmentStatus.
  ///
  /// In en, this message translates to:
  /// **'Status (e.g. MAINTENANCE_DUE)'**
  String get hcFieldEquipmentStatus;

  /// No description provided for @hcMaintenanceReported.
  ///
  /// In en, this message translates to:
  /// **'Maintenance reported'**
  String get hcMaintenanceReported;

  /// No description provided for @hcRecordService.
  ///
  /// In en, this message translates to:
  /// **'Record service'**
  String get hcRecordService;

  /// No description provided for @hcMealServiceDialog.
  ///
  /// In en, this message translates to:
  /// **'Meal service'**
  String get hcMealServiceDialog;

  /// No description provided for @hcFieldMealsPrepared.
  ///
  /// In en, this message translates to:
  /// **'Meals prepared'**
  String get hcFieldMealsPrepared;

  /// No description provided for @hcFieldMealsServed.
  ///
  /// In en, this message translates to:
  /// **'Meals served'**
  String get hcFieldMealsServed;

  /// No description provided for @hcFieldLeftoverQuantity.
  ///
  /// In en, this message translates to:
  /// **'Leftover quantity'**
  String get hcFieldLeftoverQuantity;

  /// No description provided for @hcMealServiceRecorded.
  ///
  /// In en, this message translates to:
  /// **'Meal service recorded'**
  String get hcMealServiceRecorded;

  /// No description provided for @hcRecordWastage.
  ///
  /// In en, this message translates to:
  /// **'Record wastage'**
  String get hcRecordWastage;

  /// No description provided for @hcFoodWastageDialog.
  ///
  /// In en, this message translates to:
  /// **'Food wastage'**
  String get hcFoodWastageDialog;

  /// No description provided for @hcFieldWastageType.
  ///
  /// In en, this message translates to:
  /// **'Wastage type'**
  String get hcFieldWastageType;

  /// No description provided for @hcFieldItemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get hcFieldItemName;

  /// No description provided for @hcWastageRecorded.
  ///
  /// In en, this message translates to:
  /// **'Wastage recorded'**
  String get hcWastageRecorded;

  /// No description provided for @hcSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get hcSendMessage;

  /// No description provided for @hcKitchenCommunicationDialog.
  ///
  /// In en, this message translates to:
  /// **'Kitchen communication'**
  String get hcKitchenCommunicationDialog;

  /// No description provided for @hcFieldRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get hcFieldRecipient;

  /// No description provided for @hcFieldSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get hcFieldSubject;

  /// No description provided for @hcFieldMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get hcFieldMessage;

  /// No description provided for @hcFieldCommunicationType.
  ///
  /// In en, this message translates to:
  /// **'Type (e.g. STOCK_REQUEST)'**
  String get hcFieldCommunicationType;

  /// No description provided for @hcMessageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get hcMessageSent;

  /// No description provided for @poHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Printing Officer'**
  String get poHubTitle;

  /// No description provided for @poHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Print queue, resources & document archive'**
  String get poHubSubtitle;

  /// No description provided for @poModulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your modules'**
  String get poModulesTitle;

  /// No description provided for @poDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Print centre operations'**
  String get poDashboardSubtitle;

  /// No description provided for @poLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading print centre…'**
  String get poLoadingOverview;

  /// No description provided for @poDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Officer'**
  String get poDefaultName;

  /// No description provided for @poWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Process approved print jobs, monitor printers and supplies, and archive scanned documents.'**
  String get poWelcomeMessage;

  /// No description provided for @poPrintQueue.
  ///
  /// In en, this message translates to:
  /// **'Print queue'**
  String get poPrintQueue;

  /// No description provided for @poResourceStatus.
  ///
  /// In en, this message translates to:
  /// **'Resource status'**
  String get poResourceStatus;

  /// No description provided for @poQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get poQuickActions;

  /// No description provided for @poKpiPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get poKpiPending;

  /// No description provided for @poKpiApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get poKpiApproved;

  /// No description provided for @poKpiCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get poKpiCompleted;

  /// No description provided for @poKpiFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get poKpiFailed;

  /// No description provided for @poKpiPrintersOnline.
  ///
  /// In en, this message translates to:
  /// **'Printers online'**
  String get poKpiPrintersOnline;

  /// No description provided for @poKpiLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock items'**
  String get poKpiLowStock;

  /// No description provided for @poKpiAvgToner.
  ///
  /// In en, this message translates to:
  /// **'Avg toner level'**
  String get poKpiAvgToner;

  /// No description provided for @poQuickProcessQueue.
  ///
  /// In en, this message translates to:
  /// **'Process print queue'**
  String get poQuickProcessQueue;

  /// No description provided for @poQuickCheckPrinters.
  ///
  /// In en, this message translates to:
  /// **'Check printers'**
  String get poQuickCheckPrinters;

  /// No description provided for @poQuickArchiveScan.
  ///
  /// In en, this message translates to:
  /// **'Archive a scan'**
  String get poQuickArchiveScan;

  /// No description provided for @poModQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Print queue'**
  String get poModQueueTitle;

  /// No description provided for @poModQueueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete or fail approved jobs'**
  String get poModQueueSubtitle;

  /// No description provided for @poModPrintersTitle.
  ///
  /// In en, this message translates to:
  /// **'Printers'**
  String get poModPrintersTitle;

  /// No description provided for @poModPrintersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Status, toner & paper levels'**
  String get poModPrintersSubtitle;

  /// No description provided for @poModInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get poModInventoryTitle;

  /// No description provided for @poModInventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paper, toner & supplies stock'**
  String get poModInventorySubtitle;

  /// No description provided for @poModScanningTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan archive'**
  String get poModScanningTitle;

  /// No description provided for @poModScanningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Archive scanned documents'**
  String get poModScanningSubtitle;

  /// No description provided for @poModLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Print logs'**
  String get poModLogsTitle;

  /// No description provided for @poModLogsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Completed print history'**
  String get poModLogsSubtitle;

  /// No description provided for @poModReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Print reports'**
  String get poModReportsTitle;

  /// No description provided for @poModReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Jobs, logs & scan summary'**
  String get poModReportsSubtitle;

  /// No description provided for @poCouldNotLoadQueue.
  ///
  /// In en, this message translates to:
  /// **'Could not load print queue'**
  String get poCouldNotLoadQueue;

  /// No description provided for @poQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Queue empty'**
  String get poQueueEmpty;

  /// No description provided for @poNoPrintJobs.
  ///
  /// In en, this message translates to:
  /// **'No print jobs in the queue.'**
  String get poNoPrintJobs;

  /// No description provided for @poPrintJobs.
  ///
  /// In en, this message translates to:
  /// **'Print jobs'**
  String get poPrintJobs;

  /// No description provided for @poComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get poComplete;

  /// No description provided for @poFail.
  ///
  /// In en, this message translates to:
  /// **'Fail'**
  String get poFail;

  /// No description provided for @poCouldNotLoadPrinters.
  ///
  /// In en, this message translates to:
  /// **'Could not load printers'**
  String get poCouldNotLoadPrinters;

  /// No description provided for @poPrinterStatus.
  ///
  /// In en, this message translates to:
  /// **'Printer status'**
  String get poPrinterStatus;

  /// No description provided for @poCouldNotLoadInventory.
  ///
  /// In en, this message translates to:
  /// **'Could not load inventory'**
  String get poCouldNotLoadInventory;

  /// No description provided for @poSupplies.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get poSupplies;

  /// No description provided for @poUnits.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get poUnits;

  /// No description provided for @poReorderAt.
  ///
  /// In en, this message translates to:
  /// **'reorder at'**
  String get poReorderAt;

  /// No description provided for @poScanArchived.
  ///
  /// In en, this message translates to:
  /// **'Scan archived'**
  String get poScanArchived;

  /// No description provided for @poArchiveScan.
  ///
  /// In en, this message translates to:
  /// **'Archive scan'**
  String get poArchiveScan;

  /// No description provided for @poFieldDocumentName.
  ///
  /// In en, this message translates to:
  /// **'Document name'**
  String get poFieldDocumentName;

  /// No description provided for @poFieldDocumentType.
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get poFieldDocumentType;

  /// No description provided for @poDocTypeExamPaper.
  ///
  /// In en, this message translates to:
  /// **'Exam paper'**
  String get poDocTypeExamPaper;

  /// No description provided for @poDocTypeReportCard.
  ///
  /// In en, this message translates to:
  /// **'Report card'**
  String get poDocTypeReportCard;

  /// No description provided for @poDocTypeCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get poDocTypeCertificate;

  /// No description provided for @poDocTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get poDocTypeOther;

  /// No description provided for @poFieldArchiveLocation.
  ///
  /// In en, this message translates to:
  /// **'Archive location'**
  String get poFieldArchiveLocation;

  /// No description provided for @poScanArchiveSection.
  ///
  /// In en, this message translates to:
  /// **'Scan archive'**
  String get poScanArchiveSection;

  /// No description provided for @poCouldNotLoadScans.
  ///
  /// In en, this message translates to:
  /// **'Could not load scans'**
  String get poCouldNotLoadScans;

  /// No description provided for @poCouldNotLoadLogs.
  ///
  /// In en, this message translates to:
  /// **'Could not load logs'**
  String get poCouldNotLoadLogs;

  /// No description provided for @poNoPrintLogs.
  ///
  /// In en, this message translates to:
  /// **'No print logs'**
  String get poNoPrintLogs;

  /// No description provided for @poCompletedJobsAppear.
  ///
  /// In en, this message translates to:
  /// **'Completed jobs will appear here.'**
  String get poCompletedJobsAppear;

  /// No description provided for @poPrintHistory.
  ///
  /// In en, this message translates to:
  /// **'Print history'**
  String get poPrintHistory;

  /// No description provided for @poCouldNotLoadReports.
  ///
  /// In en, this message translates to:
  /// **'Could not load reports'**
  String get poCouldNotLoadReports;

  /// No description provided for @poJobSummary.
  ///
  /// In en, this message translates to:
  /// **'Job summary'**
  String get poJobSummary;

  /// No description provided for @poTotalJobs.
  ///
  /// In en, this message translates to:
  /// **'Total jobs'**
  String get poTotalJobs;

  /// No description provided for @poExamPapers.
  ///
  /// In en, this message translates to:
  /// **'Exam papers'**
  String get poExamPapers;

  /// No description provided for @poReportCards.
  ///
  /// In en, this message translates to:
  /// **'Report cards'**
  String get poReportCards;

  /// No description provided for @poCertificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get poCertificates;

  /// No description provided for @poRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get poRecentActivity;

  /// No description provided for @poPrintLogEntries.
  ///
  /// In en, this message translates to:
  /// **'Print log entries'**
  String get poPrintLogEntries;

  /// No description provided for @poArchivedScans.
  ///
  /// In en, this message translates to:
  /// **'Archived scans'**
  String get poArchivedScans;

  /// No description provided for @classTeacherLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave requests'**
  String get classTeacherLeaveTitle;

  /// No description provided for @classTeacherLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review parent leave submissions for your class'**
  String get classTeacherLeaveSubtitle;

  /// No description provided for @classTeacherParentCommunicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent communication'**
  String get classTeacherParentCommunicationTitle;

  /// No description provided for @classTeacherRemarksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Comments & submit for Academic Master approval'**
  String get classTeacherRemarksSubtitle;

  /// No description provided for @classTeacherExamMonitoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam monitoring'**
  String get classTeacherExamMonitoringTitle;

  /// No description provided for @classTeacherRemarksPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add comments & submit for Academic Master approval'**
  String get classTeacherRemarksPageSubtitle;

  /// No description provided for @classTeacherNoRemarksYet.
  ///
  /// In en, this message translates to:
  /// **'No remarks yet'**
  String get classTeacherNoRemarksYet;

  /// No description provided for @classTeacherNoRemarksYetMessage.
  ///
  /// In en, this message translates to:
  /// **'Add report card remarks for your class students.'**
  String get classTeacherNoRemarksYetMessage;

  /// No description provided for @classTeacherRemarksSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Remarks submitted for Academic Master approval'**
  String get classTeacherRemarksSubmitted;

  /// No description provided for @classTeacherEditRemark.
  ///
  /// In en, this message translates to:
  /// **'Edit remark'**
  String get classTeacherEditRemark;

  /// No description provided for @classTeacherNoRemarkYet.
  ///
  /// In en, this message translates to:
  /// **'(No remark yet)'**
  String get classTeacherNoRemarkYet;

  /// No description provided for @editLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @subjectTeacherRemarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Report card remarks'**
  String get subjectTeacherRemarksTitle;

  /// No description provided for @subjectTeacherParentCommunicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent communication'**
  String get subjectTeacherParentCommunicationTitle;

  /// No description provided for @subjectTeacherExamMonitoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam monitoring'**
  String get subjectTeacherExamMonitoringTitle;

  /// No description provided for @amHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic Master'**
  String get amHubTitle;

  /// No description provided for @amLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading academic overview…'**
  String get amLoadingOverview;

  /// No description provided for @amDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Academic Master'**
  String get amDefaultName;

  /// No description provided for @amDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Teaching & learning command centre'**
  String get amDashboardSubtitle;

  /// No description provided for @amWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Oversee curriculum, examinations, timetables, promotions, and academic performance across the school.'**
  String get amWelcomeMessage;

  /// No description provided for @amSectionAcademicOverview.
  ///
  /// In en, this message translates to:
  /// **'Academic overview'**
  String get amSectionAcademicOverview;

  /// No description provided for @amKpiTotalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total students'**
  String get amKpiTotalStudents;

  /// No description provided for @amKpiEnrolledStudents.
  ///
  /// In en, this message translates to:
  /// **'Enrolled (class assigned)'**
  String get amKpiEnrolledStudents;

  /// No description provided for @amKpiTotalTeachers.
  ///
  /// In en, this message translates to:
  /// **'Total teachers'**
  String get amKpiTotalTeachers;

  /// No description provided for @amKpiTotalSubjects.
  ///
  /// In en, this message translates to:
  /// **'Total subjects'**
  String get amKpiTotalSubjects;

  /// No description provided for @amKpiTotalClasses.
  ///
  /// In en, this message translates to:
  /// **'Total classes'**
  String get amKpiTotalClasses;

  /// No description provided for @amKpiAcademicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get amKpiAcademicYear;

  /// No description provided for @amKpiCurrentTerm.
  ///
  /// In en, this message translates to:
  /// **'Current term'**
  String get amKpiCurrentTerm;

  /// No description provided for @amSectionExaminationOverview.
  ///
  /// In en, this message translates to:
  /// **'Examination overview'**
  String get amSectionExaminationOverview;

  /// No description provided for @amKpiUpcomingExams.
  ///
  /// In en, this message translates to:
  /// **'Upcoming exams'**
  String get amKpiUpcomingExams;

  /// No description provided for @amKpiOngoingExams.
  ///
  /// In en, this message translates to:
  /// **'Ongoing exams'**
  String get amKpiOngoingExams;

  /// No description provided for @amKpiPendingMarks.
  ///
  /// In en, this message translates to:
  /// **'Pending marks'**
  String get amKpiPendingMarks;

  /// No description provided for @amKpiResultsApproval.
  ///
  /// In en, this message translates to:
  /// **'Results approval'**
  String get amKpiResultsApproval;

  /// No description provided for @amSectionPerformanceAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Performance analytics'**
  String get amSectionPerformanceAnalytics;

  /// No description provided for @amSchoolPerformance.
  ///
  /// In en, this message translates to:
  /// **'School performance'**
  String get amSchoolPerformance;

  /// No description provided for @amMetricSchoolAverage.
  ///
  /// In en, this message translates to:
  /// **'School average'**
  String get amMetricSchoolAverage;

  /// No description provided for @amMetricPassRate.
  ///
  /// In en, this message translates to:
  /// **'Pass rate'**
  String get amMetricPassRate;

  /// No description provided for @amMetricFailureRate.
  ///
  /// In en, this message translates to:
  /// **'Failure rate'**
  String get amMetricFailureRate;

  /// No description provided for @amMetricBestClass.
  ///
  /// In en, this message translates to:
  /// **'Best class'**
  String get amMetricBestClass;

  /// No description provided for @amMetricWorstClass.
  ///
  /// In en, this message translates to:
  /// **'Worst class'**
  String get amMetricWorstClass;

  /// No description provided for @amMetricBestSubject.
  ///
  /// In en, this message translates to:
  /// **'Best subject'**
  String get amMetricBestSubject;

  /// No description provided for @amMetricWorstSubject.
  ///
  /// In en, this message translates to:
  /// **'Worst subject'**
  String get amMetricWorstSubject;

  /// No description provided for @amSectionAttendanceOverview.
  ///
  /// In en, this message translates to:
  /// **'Attendance overview'**
  String get amSectionAttendanceOverview;

  /// No description provided for @amKpiStudentAttendance.
  ///
  /// In en, this message translates to:
  /// **'Student attendance'**
  String get amKpiStudentAttendance;

  /// No description provided for @amKpiTeacherAttendance.
  ///
  /// In en, this message translates to:
  /// **'Teacher attendance'**
  String get amKpiTeacherAttendance;

  /// No description provided for @amKpiChronicAbsenteeism.
  ///
  /// In en, this message translates to:
  /// **'Chronic absenteeism'**
  String get amKpiChronicAbsenteeism;

  /// No description provided for @amPendingApprovals.
  ///
  /// In en, this message translates to:
  /// **'Pending approvals'**
  String get amPendingApprovals;

  /// No description provided for @amPendingApprovalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Admissions · Marks · Timetable · Promotions'**
  String get amPendingApprovalsSubtitle;

  /// No description provided for @amApprovalPendingAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Pending admissions'**
  String get amApprovalPendingAdmissions;

  /// No description provided for @amApprovalTimetable.
  ///
  /// In en, this message translates to:
  /// **'Timetable approvals'**
  String get amApprovalTimetable;

  /// No description provided for @amApprovalMarks.
  ///
  /// In en, this message translates to:
  /// **'Marks approval'**
  String get amApprovalMarks;

  /// No description provided for @amApprovalPromotions.
  ///
  /// In en, this message translates to:
  /// **'Promotion approvals'**
  String get amApprovalPromotions;

  /// No description provided for @amDailyWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Daily workflow'**
  String get amDailyWorkflow;

  /// No description provided for @amDailyWorkflowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Admissions, placement, and academic operations'**
  String get amDailyWorkflowSubtitle;

  /// No description provided for @amQuickReviewAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Review pending admissions'**
  String get amQuickReviewAdmissions;

  /// No description provided for @amQuickManageStudents.
  ///
  /// In en, this message translates to:
  /// **'Manage enrolled students'**
  String get amQuickManageStudents;

  /// No description provided for @amQuickApproveMarks.
  ///
  /// In en, this message translates to:
  /// **'Approve marks & results'**
  String get amQuickApproveMarks;

  /// No description provided for @amQuickMonitorAttendance.
  ///
  /// In en, this message translates to:
  /// **'Monitor attendance'**
  String get amQuickMonitorAttendance;

  /// No description provided for @amQuickTimetableApprovals.
  ///
  /// In en, this message translates to:
  /// **'Timetable approvals'**
  String get amQuickTimetableApprovals;

  /// No description provided for @amModLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave escalations'**
  String get amModLeaveTitle;

  /// No description provided for @amModLeaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review parent leave after class teacher'**
  String get amModLeaveSubtitle;

  /// No description provided for @amModStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Student academic management'**
  String get amModStudentsTitle;

  /// No description provided for @amModStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profiles, placement, transfers, report cards'**
  String get amModStudentsSubtitle;

  /// No description provided for @amModAcademicYearTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic year & terms'**
  String get amModAcademicYearTitle;

  /// No description provided for @amModAcademicYearSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Years, terms, open/close/lock'**
  String get amModAcademicYearSubtitle;

  /// No description provided for @amModCurriculumTitle.
  ///
  /// In en, this message translates to:
  /// **'Curriculum & subjects'**
  String get amModCurriculumTitle;

  /// No description provided for @amModCurriculumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subjects, categories, compulsory/elective'**
  String get amModCurriculumSubtitle;

  /// No description provided for @amModTeachersTitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher allocation'**
  String get amModTeachersTitle;

  /// No description provided for @amModTeachersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subject-class assignment & syllabus'**
  String get amModTeachersSubtitle;

  /// No description provided for @amModTimetableTitle.
  ///
  /// In en, this message translates to:
  /// **'Timetable builder'**
  String get amModTimetableTitle;

  /// No description provided for @amModTimetableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Class, teacher & room timetables'**
  String get amModTimetableSubtitle;

  /// No description provided for @amModExaminationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Examination management'**
  String get amModExaminationsTitle;

  /// No description provided for @amModExaminationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Setup, scheduling, invigilation'**
  String get amModExaminationsSubtitle;

  /// No description provided for @amModMarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Marks & approval'**
  String get amModMarksTitle;

  /// No description provided for @amModMarksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher → HOD → Academic Master'**
  String get amModMarksSubtitle;

  /// No description provided for @amModGradingTitle.
  ///
  /// In en, this message translates to:
  /// **'Grading schemes'**
  String get amModGradingTitle;

  /// No description provided for @amModGradingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A–F scales, national schemes'**
  String get amModGradingSubtitle;

  /// No description provided for @amModResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Result processing'**
  String get amModResultsTitle;

  /// No description provided for @amModResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rankings, GPA, divisions'**
  String get amModResultsSubtitle;

  /// No description provided for @amModReportCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Report cards'**
  String get amModReportCardsTitle;

  /// No description provided for @amModReportCardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate & publish PDF/Excel'**
  String get amModReportCardsSubtitle;

  /// No description provided for @amModPromotionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Promotion management'**
  String get amModPromotionsTitle;

  /// No description provided for @amModPromotionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic & manual promotion rules'**
  String get amModPromotionsSubtitle;

  /// No description provided for @amModAlumniTitle.
  ///
  /// In en, this message translates to:
  /// **'Alumni & graduates'**
  String get amModAlumniTitle;

  /// No description provided for @amModAlumniSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Graduated and alumni student registry'**
  String get amModAlumniSubtitle;

  /// No description provided for @amModAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance monitoring'**
  String get amModAttendanceTitle;

  /// No description provided for @amModAttendanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Student & teacher attendance'**
  String get amModAttendanceSubtitle;

  /// No description provided for @amModAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic analytics'**
  String get amModAnalyticsTitle;

  /// No description provided for @amModAnalyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Performance dashboards'**
  String get amModAnalyticsSubtitle;

  /// No description provided for @amModCommunicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic communications'**
  String get amModCommunicationsTitle;

  /// No description provided for @amModCommunicationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMS, email, app, parent portal'**
  String get amModCommunicationsSubtitle;

  /// No description provided for @amModPendingAdmissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending admissions'**
  String get amModPendingAdmissionsTitle;

  /// No description provided for @amModPendingAdmissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept & assign class/stream'**
  String get amModPendingAdmissionsSubtitle;

  /// No description provided for @amLowerSchoolTitle.
  ///
  /// In en, this message translates to:
  /// **'Lower School'**
  String get amLowerSchoolTitle;

  /// No description provided for @amLowerSchoolSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pre + Primary academic operations'**
  String get amLowerSchoolSubtitle;

  /// No description provided for @amLowerSchoolDescription.
  ///
  /// In en, this message translates to:
  /// **'Shared academic office for Pre and Primary — attendance, exams, marks, promotions, report cards.'**
  String get amLowerSchoolDescription;

  /// No description provided for @amKpiClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get amKpiClasses;

  /// No description provided for @amTeacherAllocation.
  ///
  /// In en, this message translates to:
  /// **'Teacher allocation'**
  String get amTeacherAllocation;

  /// No description provided for @amSecondarySchoolSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Form 1–6 academic operations'**
  String get amSecondarySchoolSubtitle;

  /// No description provided for @amSecondarySchoolDescription.
  ///
  /// In en, this message translates to:
  /// **'Independent secondary academics — timetable, examinations, results, promotions.'**
  String get amSecondarySchoolDescription;

  /// No description provided for @amKpiForms.
  ///
  /// In en, this message translates to:
  /// **'Forms'**
  String get amKpiForms;

  /// No description provided for @amKpiStreams.
  ///
  /// In en, this message translates to:
  /// **'Streams'**
  String get amKpiStreams;

  /// No description provided for @amKpiExamQueue.
  ///
  /// In en, this message translates to:
  /// **'Exam queue'**
  String get amKpiExamQueue;

  /// No description provided for @amKpiResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get amKpiResults;

  /// No description provided for @amLowerHeadmasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Lower Headmaster'**
  String get amLowerHeadmasterTitle;

  /// No description provided for @amLowerHeadmasterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pre + Primary leadership'**
  String get amLowerHeadmasterSubtitle;

  /// No description provided for @amLowerHeadmasterLeadership.
  ///
  /// In en, this message translates to:
  /// **'Lower School leadership'**
  String get amLowerHeadmasterLeadership;

  /// No description provided for @amLowerHeadmasterDescription.
  ///
  /// In en, this message translates to:
  /// **'Approvals, discipline overview, and academic quality for Pre and Primary.'**
  String get amLowerHeadmasterDescription;

  /// No description provided for @amKpiDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get amKpiDiscipline;

  /// No description provided for @amKpiStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get amKpiStaff;

  /// No description provided for @amKpiApprovals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get amKpiApprovals;

  /// No description provided for @amOpenHeadmasterWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Open headmaster workspace'**
  String get amOpenHeadmasterWorkspace;

  /// No description provided for @amSecondaryHeadmasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Secondary Headmaster'**
  String get amSecondaryHeadmasterTitle;

  /// No description provided for @amSecondaryHeadmasterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Form-level leadership'**
  String get amSecondaryHeadmasterSubtitle;

  /// No description provided for @amSecondaryLeadership.
  ///
  /// In en, this message translates to:
  /// **'Secondary leadership'**
  String get amSecondaryLeadership;

  /// No description provided for @amSecondaryLeadershipDescription.
  ///
  /// In en, this message translates to:
  /// **'Exam readiness, results quality, and secondary staff oversight.'**
  String get amSecondaryLeadershipDescription;

  /// No description provided for @amKpiExamReadiness.
  ///
  /// In en, this message translates to:
  /// **'Exam readiness'**
  String get amKpiExamReadiness;

  /// No description provided for @drvVehicleFallback.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get drvVehicleFallback;

  /// No description provided for @drvFieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get drvFieldModel;

  /// No description provided for @drvFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get drvFieldType;

  /// No description provided for @drvFieldCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get drvFieldCapacity;

  /// No description provided for @drvSeatsSuffix.
  ///
  /// In en, this message translates to:
  /// **'seats'**
  String get drvSeatsSuffix;

  /// No description provided for @drvFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get drvFieldStatus;

  /// No description provided for @drvFieldFuelLevel.
  ///
  /// In en, this message translates to:
  /// **'Fuel level'**
  String get drvFieldFuelLevel;

  /// No description provided for @drvFieldInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get drvFieldInsurance;

  /// No description provided for @drvFieldRoadLicense.
  ///
  /// In en, this message translates to:
  /// **'Road license'**
  String get drvFieldRoadLicense;

  /// No description provided for @drvRouteFallback.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get drvRouteFallback;

  /// No description provided for @drvFieldDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get drvFieldDistance;

  /// No description provided for @drvFieldEstDuration.
  ///
  /// In en, this message translates to:
  /// **'Est. duration'**
  String get drvFieldEstDuration;

  /// No description provided for @drvFieldMorningPickup.
  ///
  /// In en, this message translates to:
  /// **'Morning pickup'**
  String get drvFieldMorningPickup;

  /// No description provided for @drvFieldMorningDropOff.
  ///
  /// In en, this message translates to:
  /// **'Morning drop-off'**
  String get drvFieldMorningDropOff;

  /// No description provided for @drvEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency: {contact}'**
  String drvEmergencyContact(String contact);

  /// No description provided for @drvVehicleChecksTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle checks'**
  String get drvVehicleChecksTitle;

  /// No description provided for @drvCheckPass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get drvCheckPass;

  /// No description provided for @drvCheckFail.
  ///
  /// In en, this message translates to:
  /// **'Fail'**
  String get drvCheckFail;

  /// No description provided for @drvNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get drvNotesOptional;

  /// No description provided for @drvSubmitInspection.
  ///
  /// In en, this message translates to:
  /// **'Submit inspection'**
  String get drvSubmitInspection;

  /// No description provided for @drvInspectionSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Inspection submitted'**
  String get drvInspectionSubmitted;

  /// No description provided for @drvCheckEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine condition'**
  String get drvCheckEngine;

  /// No description provided for @drvCheckBrakes.
  ///
  /// In en, this message translates to:
  /// **'Brakes'**
  String get drvCheckBrakes;

  /// No description provided for @drvCheckLights.
  ///
  /// In en, this message translates to:
  /// **'Lights'**
  String get drvCheckLights;

  /// No description provided for @drvCheckTires.
  ///
  /// In en, this message translates to:
  /// **'Tires'**
  String get drvCheckTires;

  /// No description provided for @drvCheckMirrors.
  ///
  /// In en, this message translates to:
  /// **'Mirrors'**
  String get drvCheckMirrors;

  /// No description provided for @drvCheckFuelLevel.
  ///
  /// In en, this message translates to:
  /// **'Fuel level'**
  String get drvCheckFuelLevel;

  /// No description provided for @drvCheckFirstAid.
  ///
  /// In en, this message translates to:
  /// **'First aid kit'**
  String get drvCheckFirstAid;

  /// No description provided for @drvCheckFireExtinguisher.
  ///
  /// In en, this message translates to:
  /// **'Fire extinguisher'**
  String get drvCheckFireExtinguisher;

  /// No description provided for @drvCouldNotLoadTrip.
  ///
  /// In en, this message translates to:
  /// **'Could not load trip'**
  String get drvCouldNotLoadTrip;

  /// No description provided for @drvStartTripSection.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get drvStartTripSection;

  /// No description provided for @drvFieldStartingMileage.
  ///
  /// In en, this message translates to:
  /// **'Starting mileage'**
  String get drvFieldStartingMileage;

  /// No description provided for @drvFieldVehicleCondition.
  ///
  /// In en, this message translates to:
  /// **'Vehicle condition'**
  String get drvFieldVehicleCondition;

  /// No description provided for @drvConditionGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get drvConditionGood;

  /// No description provided for @drvConditionFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get drvConditionFair;

  /// No description provided for @drvConditionPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get drvConditionPoor;

  /// No description provided for @drvTripStarted.
  ///
  /// In en, this message translates to:
  /// **'Trip started'**
  String get drvTripStarted;

  /// No description provided for @drvTripCompleted.
  ///
  /// In en, this message translates to:
  /// **'Trip completed'**
  String get drvTripCompleted;

  /// No description provided for @drvActiveTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Active trip — {routeName}'**
  String drvActiveTripTitle(String routeName);

  /// No description provided for @drvFieldDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get drvFieldDeparture;

  /// No description provided for @drvFieldDistanceCovered.
  ///
  /// In en, this message translates to:
  /// **'Distance covered'**
  String get drvFieldDistanceCovered;

  /// No description provided for @drvPassengerAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Passenger attendance'**
  String get drvPassengerAttendanceTitle;

  /// No description provided for @drvPickupAction.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get drvPickupAction;

  /// No description provided for @drvAbsentAction.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get drvAbsentAction;

  /// No description provided for @drvDropOffAction.
  ///
  /// In en, this message translates to:
  /// **'Drop-off'**
  String get drvDropOffAction;

  /// No description provided for @drvEndTripSection.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get drvEndTripSection;

  /// No description provided for @drvFieldEndingMileage.
  ///
  /// In en, this message translates to:
  /// **'Ending mileage'**
  String get drvFieldEndingMileage;

  /// No description provided for @drvFieldTripNotes.
  ///
  /// In en, this message translates to:
  /// **'Trip notes'**
  String get drvFieldTripNotes;

  /// No description provided for @drvEndTrip.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get drvEndTrip;

  /// No description provided for @drvMarkedStatus.
  ///
  /// In en, this message translates to:
  /// **'Marked {status}'**
  String drvMarkedStatus(String status);

  /// No description provided for @amAnalyticsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Performance dashboards · pass rates · subject analysis'**
  String get amAnalyticsPageSubtitle;

  /// No description provided for @amMetricResultsProcessed.
  ///
  /// In en, this message translates to:
  /// **'Results processed'**
  String get amMetricResultsProcessed;

  /// No description provided for @amSubjectAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Subject analysis'**
  String get amSubjectAnalysis;

  /// No description provided for @amTopStudents.
  ///
  /// In en, this message translates to:
  /// **'Top students'**
  String get amTopStudents;

  /// No description provided for @amGenerateResultsForRankings.
  ///
  /// In en, this message translates to:
  /// **'Generate results to see rankings'**
  String get amGenerateResultsForRankings;

  /// No description provided for @amSectionWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic Master workspace'**
  String get amSectionWorkspaceTitle;

  /// No description provided for @amSectionWorkspaceDesc.
  ///
  /// In en, this message translates to:
  /// **'Full access to academic operations. No finance, payroll, or system admin.'**
  String get amSectionWorkspaceDesc;

  /// No description provided for @amFunctionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Functions'**
  String get amFunctionsTitle;

  /// No description provided for @amQuickLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick links'**
  String get amQuickLinksTitle;

  /// No description provided for @amQlStudentDirectory.
  ///
  /// In en, this message translates to:
  /// **'Student directory'**
  String get amQlStudentDirectory;

  /// No description provided for @amQlStudentDirectorySub.
  ///
  /// In en, this message translates to:
  /// **'Search and open profiles'**
  String get amQlStudentDirectorySub;

  /// No description provided for @amQlPendingAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Pending admissions'**
  String get amQlPendingAdmissions;

  /// No description provided for @amQlPendingAdmissionsSub.
  ///
  /// In en, this message translates to:
  /// **'Assign class & stream'**
  String get amQlPendingAdmissionsSub;

  /// No description provided for @amQlSubjectsCatalog.
  ///
  /// In en, this message translates to:
  /// **'Subjects catalog'**
  String get amQlSubjectsCatalog;

  /// No description provided for @amQlSubjectsCatalogSub.
  ///
  /// In en, this message translates to:
  /// **'Manage subject list'**
  String get amQlSubjectsCatalogSub;

  /// No description provided for @amQlClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get amQlClasses;

  /// No description provided for @amQlClassesSub.
  ///
  /// In en, this message translates to:
  /// **'Class & stream setup'**
  String get amQlClassesSub;

  /// No description provided for @amQlTimetableCatalog.
  ///
  /// In en, this message translates to:
  /// **'Timetable catalog'**
  String get amQlTimetableCatalog;

  /// No description provided for @amQlTimetableCatalogSub.
  ///
  /// In en, this message translates to:
  /// **'Existing timetables'**
  String get amQlTimetableCatalogSub;

  /// No description provided for @amQlExamsCatalog.
  ///
  /// In en, this message translates to:
  /// **'Exams catalog'**
  String get amQlExamsCatalog;

  /// No description provided for @amQlExamsCatalogSub.
  ///
  /// In en, this message translates to:
  /// **'Scheduled examinations'**
  String get amQlExamsCatalogSub;

  /// No description provided for @amQlAttendanceRegister.
  ///
  /// In en, this message translates to:
  /// **'Attendance register'**
  String get amQlAttendanceRegister;

  /// No description provided for @amQlAttendanceRegisterSub.
  ///
  /// In en, this message translates to:
  /// **'Mark daily attendance'**
  String get amQlAttendanceRegisterSub;

  /// No description provided for @amQlAttendanceReports.
  ///
  /// In en, this message translates to:
  /// **'Attendance reports'**
  String get amQlAttendanceReports;

  /// No description provided for @amQlAttendanceReportsSub.
  ///
  /// In en, this message translates to:
  /// **'Term summaries'**
  String get amQlAttendanceReportsSub;

  /// No description provided for @amQlOpenQueue.
  ///
  /// In en, this message translates to:
  /// **'Open queue'**
  String get amQlOpenQueue;

  /// No description provided for @amQlOpenQueueSub.
  ///
  /// In en, this message translates to:
  /// **'Students awaiting class assignment'**
  String get amQlOpenQueueSub;

  /// No description provided for @amQlAcademicsHub.
  ///
  /// In en, this message translates to:
  /// **'Academics hub'**
  String get amQlAcademicsHub;

  /// No description provided for @amQlAcademicsHubSub.
  ///
  /// In en, this message translates to:
  /// **'All academic modules'**
  String get amQlAcademicsHubSub;

  /// No description provided for @amQlAmDashboard.
  ///
  /// In en, this message translates to:
  /// **'Academic Master dashboard'**
  String get amQlAmDashboard;

  /// No description provided for @amQlAmDashboardSub.
  ///
  /// In en, this message translates to:
  /// **'Command centre KPIs'**
  String get amQlAmDashboardSub;

  /// No description provided for @amLoadingStreams.
  ///
  /// In en, this message translates to:
  /// **'Loading streams…'**
  String get amLoadingStreams;

  /// No description provided for @amUsingDefaultStreams.
  ///
  /// In en, this message translates to:
  /// **'Using default streams'**
  String get amUsingDefaultStreams;

  /// No description provided for @streamWithCode.
  ///
  /// In en, this message translates to:
  /// **'Stream {code}'**
  String streamWithCode(String code);

  /// No description provided for @amFnLeave1.
  ///
  /// In en, this message translates to:
  /// **'Pending escalations'**
  String get amFnLeave1;

  /// No description provided for @amFnLeave2.
  ///
  /// In en, this message translates to:
  /// **'Approve or reject'**
  String get amFnLeave2;

  /// No description provided for @amFnLeave3.
  ///
  /// In en, this message translates to:
  /// **'Workflow audit'**
  String get amFnLeave3;

  /// No description provided for @amFnStudents1.
  ///
  /// In en, this message translates to:
  /// **'Search & filter students'**
  String get amFnStudents1;

  /// No description provided for @amFnStudents2.
  ///
  /// In en, this message translates to:
  /// **'Class placement'**
  String get amFnStudents2;

  /// No description provided for @amFnStudents3.
  ///
  /// In en, this message translates to:
  /// **'Transfer stream/class'**
  String get amFnStudents3;

  /// No description provided for @amFnStudents4.
  ///
  /// In en, this message translates to:
  /// **'View report cards'**
  String get amFnStudents4;

  /// No description provided for @amFnStudents5.
  ///
  /// In en, this message translates to:
  /// **'Bulk assignment'**
  String get amFnStudents5;

  /// No description provided for @amFnAcademicYear1.
  ///
  /// In en, this message translates to:
  /// **'Create academic year'**
  String get amFnAcademicYear1;

  /// No description provided for @amFnAcademicYear2.
  ///
  /// In en, this message translates to:
  /// **'Term management'**
  String get amFnAcademicYear2;

  /// No description provided for @amFnAcademicYear3.
  ///
  /// In en, this message translates to:
  /// **'Open / close / lock term'**
  String get amFnAcademicYear3;

  /// No description provided for @amFnCurriculum1.
  ///
  /// In en, this message translates to:
  /// **'Subject management'**
  String get amFnCurriculum1;

  /// No description provided for @amFnCurriculum2.
  ///
  /// In en, this message translates to:
  /// **'Subject assignment'**
  String get amFnCurriculum2;

  /// No description provided for @amFnCurriculum3.
  ///
  /// In en, this message translates to:
  /// **'Teacher workload'**
  String get amFnCurriculum3;

  /// No description provided for @amFnCurriculum4.
  ///
  /// In en, this message translates to:
  /// **'Coverage tracking'**
  String get amFnCurriculum4;

  /// No description provided for @amFnTeachers1.
  ///
  /// In en, this message translates to:
  /// **'Assign teacher to class'**
  String get amFnTeachers1;

  /// No description provided for @amFnTeachers2.
  ///
  /// In en, this message translates to:
  /// **'Teaching load'**
  String get amFnTeachers2;

  /// No description provided for @amFnTeachers3.
  ///
  /// In en, this message translates to:
  /// **'Syllabus completion'**
  String get amFnTeachers3;

  /// No description provided for @amFnTeachers4.
  ///
  /// In en, this message translates to:
  /// **'Coverage reports'**
  String get amFnTeachers4;

  /// No description provided for @amFnTimetable1.
  ///
  /// In en, this message translates to:
  /// **'Build timetables'**
  String get amFnTimetable1;

  /// No description provided for @amFnTimetable2.
  ///
  /// In en, this message translates to:
  /// **'Conflict detection'**
  String get amFnTimetable2;

  /// No description provided for @amFnTimetable3.
  ///
  /// In en, this message translates to:
  /// **'Approval workflow'**
  String get amFnTimetable3;

  /// No description provided for @amFnTimetable4.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get amFnTimetable4;

  /// No description provided for @amFnExaminations1.
  ///
  /// In en, this message translates to:
  /// **'Create exams'**
  String get amFnExaminations1;

  /// No description provided for @amFnExaminations2.
  ///
  /// In en, this message translates to:
  /// **'Exam timetable'**
  String get amFnExaminations2;

  /// No description provided for @amFnExaminations3.
  ///
  /// In en, this message translates to:
  /// **'Invigilation schedule'**
  String get amFnExaminations3;

  /// No description provided for @amFnExaminations4.
  ///
  /// In en, this message translates to:
  /// **'Room allocation'**
  String get amFnExaminations4;

  /// No description provided for @amFnMarks1.
  ///
  /// In en, this message translates to:
  /// **'View marks'**
  String get amFnMarks1;

  /// No description provided for @amFnMarks2.
  ///
  /// In en, this message translates to:
  /// **'Approve / reject'**
  String get amFnMarks2;

  /// No description provided for @amFnMarks3.
  ///
  /// In en, this message translates to:
  /// **'Lock marks'**
  String get amFnMarks3;

  /// No description provided for @amFnMarks4.
  ///
  /// In en, this message translates to:
  /// **'Validation rules'**
  String get amFnMarks4;

  /// No description provided for @amFnGrading1.
  ///
  /// In en, this message translates to:
  /// **'Create grading scheme'**
  String get amFnGrading1;

  /// No description provided for @amFnGrading2.
  ///
  /// In en, this message translates to:
  /// **'Class-specific schemes'**
  String get amFnGrading2;

  /// No description provided for @amFnGrading3.
  ///
  /// In en, this message translates to:
  /// **'NECTA alignment'**
  String get amFnGrading3;

  /// No description provided for @amFnResults1.
  ///
  /// In en, this message translates to:
  /// **'Generate results'**
  String get amFnResults1;

  /// No description provided for @amFnResults2.
  ///
  /// In en, this message translates to:
  /// **'Student rankings'**
  String get amFnResults2;

  /// No description provided for @amFnResults3.
  ///
  /// In en, this message translates to:
  /// **'Subject analysis'**
  String get amFnResults3;

  /// No description provided for @amFnResults4.
  ///
  /// In en, this message translates to:
  /// **'Teacher rankings'**
  String get amFnResults4;

  /// No description provided for @amFnReportCards1.
  ///
  /// In en, this message translates to:
  /// **'Student report cards'**
  String get amFnReportCards1;

  /// No description provided for @amFnReportCards2.
  ///
  /// In en, this message translates to:
  /// **'Class report books'**
  String get amFnReportCards2;

  /// No description provided for @amFnReportCards3.
  ///
  /// In en, this message translates to:
  /// **'Approval before publish'**
  String get amFnReportCards3;

  /// No description provided for @amFnPromotions1.
  ///
  /// In en, this message translates to:
  /// **'Promotion criteria'**
  String get amFnPromotions1;

  /// No description provided for @amFnPromotions2.
  ///
  /// In en, this message translates to:
  /// **'Promote / repeat'**
  String get amFnPromotions2;

  /// No description provided for @amFnPromotions3.
  ///
  /// In en, this message translates to:
  /// **'Class teacher → AM → Principal'**
  String get amFnPromotions3;

  /// No description provided for @amFnAlumni1.
  ///
  /// In en, this message translates to:
  /// **'View alumni'**
  String get amFnAlumni1;

  /// No description provided for @amFnAlumni2.
  ///
  /// In en, this message translates to:
  /// **'Graduation status'**
  String get amFnAlumni2;

  /// No description provided for @amFnAlumni3.
  ///
  /// In en, this message translates to:
  /// **'Historical records'**
  String get amFnAlumni3;

  /// No description provided for @amFnAttendance1.
  ///
  /// In en, this message translates to:
  /// **'Daily reports'**
  String get amFnAttendance1;

  /// No description provided for @amFnAttendance2.
  ///
  /// In en, this message translates to:
  /// **'Chronic absenteeism'**
  String get amFnAttendance2;

  /// No description provided for @amFnAttendance3.
  ///
  /// In en, this message translates to:
  /// **'Teacher attendance analytics'**
  String get amFnAttendance3;

  /// No description provided for @amFnAnalytics1.
  ///
  /// In en, this message translates to:
  /// **'Pass/fail trends'**
  String get amFnAnalytics1;

  /// No description provided for @amFnAnalytics2.
  ///
  /// In en, this message translates to:
  /// **'GPA trends'**
  String get amFnAnalytics2;

  /// No description provided for @amFnAnalytics3.
  ///
  /// In en, this message translates to:
  /// **'Class comparison'**
  String get amFnAnalytics3;

  /// No description provided for @amFnAnalytics4.
  ///
  /// In en, this message translates to:
  /// **'Subject analysis'**
  String get amFnAnalytics4;

  /// No description provided for @amFnCommunications1.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get amFnCommunications1;

  /// No description provided for @amFnCommunications2.
  ///
  /// In en, this message translates to:
  /// **'Exam schedules'**
  String get amFnCommunications2;

  /// No description provided for @amFnCommunications3.
  ///
  /// In en, this message translates to:
  /// **'Results notices'**
  String get amFnCommunications3;

  /// No description provided for @amFnCommunications4.
  ///
  /// In en, this message translates to:
  /// **'Promotion notices'**
  String get amFnCommunications4;

  /// No description provided for @amFnPendingAdmissions1.
  ///
  /// In en, this message translates to:
  /// **'Review new registrations'**
  String get amFnPendingAdmissions1;

  /// No description provided for @amFnPendingAdmissions2.
  ///
  /// In en, this message translates to:
  /// **'Assign class & stream'**
  String get amFnPendingAdmissions2;

  /// No description provided for @amTermOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get amTermOpen;

  /// No description provided for @amTermClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get amTermClose;

  /// No description provided for @amTermLock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get amTermLock;

  /// No description provided for @subjectTeacherClassSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Class & subject'**
  String get subjectTeacherClassSubjectLabel;

  /// No description provided for @attendanceSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get attendanceSick;

  /// No description provided for @attendanceExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get attendanceExcused;

  /// No description provided for @hmClassForm1.
  ///
  /// In en, this message translates to:
  /// **'Form 1'**
  String get hmClassForm1;

  /// No description provided for @hmClassForm2.
  ///
  /// In en, this message translates to:
  /// **'Form 2'**
  String get hmClassForm2;

  /// No description provided for @hmClassForm3.
  ///
  /// In en, this message translates to:
  /// **'Form 3'**
  String get hmClassForm3;

  /// No description provided for @hmClassForm4.
  ///
  /// In en, this message translates to:
  /// **'Form 4'**
  String get hmClassForm4;

  /// No description provided for @slDetailLeaveRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave request'**
  String get slDetailLeaveRequestTitle;

  /// No description provided for @slDetailApprovalProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Approval progress'**
  String get slDetailApprovalProgressTitle;

  /// No description provided for @slDetailGatePassTitle.
  ///
  /// In en, this message translates to:
  /// **'Gate pass {number}'**
  String slDetailGatePassTitle(String number);

  /// No description provided for @slDetailMedicalReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical review'**
  String get slDetailMedicalReviewTitle;

  /// No description provided for @slDetailRecommendationLabel.
  ///
  /// In en, this message translates to:
  /// **'Recommendation'**
  String get slDetailRecommendationLabel;

  /// No description provided for @slDetailApprovalHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Approval history'**
  String get slDetailApprovalHistoryTitle;

  /// No description provided for @slActionRecorded.
  ///
  /// In en, this message translates to:
  /// **'Action recorded: {action}'**
  String slActionRecorded(String action);

  /// No description provided for @slReviewLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Review leave'**
  String get slReviewLeaveTitle;

  /// No description provided for @slApproveStepAction.
  ///
  /// In en, this message translates to:
  /// **'Approve step'**
  String get slApproveStepAction;

  /// No description provided for @spaCouldNotLoadQueue.
  ///
  /// In en, this message translates to:
  /// **'Could not load queue'**
  String get spaCouldNotLoadQueue;

  /// No description provided for @spaNoPendingAdmissions.
  ///
  /// In en, this message translates to:
  /// **'No pending admissions'**
  String get spaNoPendingAdmissions;

  /// No description provided for @spaNoPendingBoardingAdmissions.
  ///
  /// In en, this message translates to:
  /// **'No pending boarding admissions'**
  String get spaNoPendingBoardingAdmissions;

  /// No description provided for @spaNoPendingTransportAdmissions.
  ///
  /// In en, this message translates to:
  /// **'No pending transport admissions'**
  String get spaNoPendingTransportAdmissions;

  /// No description provided for @spaNoPendingFeeAssignments.
  ///
  /// In en, this message translates to:
  /// **'No pending fee assignments'**
  String get spaNoPendingFeeAssignments;

  /// No description provided for @spaNoPendingRoomAssignments.
  ///
  /// In en, this message translates to:
  /// **'No pending room assignments'**
  String get spaNoPendingRoomAssignments;

  /// No description provided for @spaEmptyAcademicMessage.
  ///
  /// In en, this message translates to:
  /// **'All newly registered students appear here until the Academic Master approves class and stream.'**
  String get spaEmptyAcademicMessage;

  /// No description provided for @spaEmptyBoardingDormitoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Boarding students appear here after the Academic Master approves their class and stream.'**
  String get spaEmptyBoardingDormitoryMessage;

  /// No description provided for @spaEmptyTransportMessage.
  ///
  /// In en, this message translates to:
  /// **'Day scholars who need school transport appear here after the Academic Master approves their class and stream.'**
  String get spaEmptyTransportMessage;

  /// No description provided for @spaEmptyFinanceMessage.
  ///
  /// In en, this message translates to:
  /// **'Students appear here after academic, transport, and boarding steps are complete — assign fees to activate.'**
  String get spaEmptyFinanceMessage;

  /// No description provided for @spaEmptyBoardingBedMessage.
  ///
  /// In en, this message translates to:
  /// **'Students appear here after the Head Matron assigns a dormitory.'**
  String get spaEmptyBoardingBedMessage;

  /// No description provided for @spaRequestedRoutePickup.
  ///
  /// In en, this message translates to:
  /// **'Requested route: {route} · Pickup: {pickup}'**
  String spaRequestedRoutePickup(String route, String pickup);

  /// No description provided for @spaDormitoryValue.
  ///
  /// In en, this message translates to:
  /// **'Dormitory: {name}'**
  String spaDormitoryValue(String name);

  /// No description provided for @spaForwardedHeadMatron.
  ///
  /// In en, this message translates to:
  /// **'Student approved — forwarded to Head Matron for dormitory assignment'**
  String get spaForwardedHeadMatron;

  /// No description provided for @spaForwardedHeadDriver.
  ///
  /// In en, this message translates to:
  /// **'Student approved — forwarded to Head Driver for bus & route assignment'**
  String get spaForwardedHeadDriver;

  /// No description provided for @spaForwardedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Student approved — forwarded to Accounts for fee assignment'**
  String get spaForwardedAccounts;

  /// No description provided for @spaDormitoryForwardedMatron.
  ///
  /// In en, this message translates to:
  /// **'Dormitory assigned — forwarded to dormitory matron for room & bed'**
  String get spaDormitoryForwardedMatron;

  /// No description provided for @spaBedForwardedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Room & bed assigned — forwarded to Accounts for fee assignment'**
  String get spaBedForwardedAccounts;

  /// No description provided for @spaTransportForwardedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Bus and route assigned — forwarded to Accounts for fee assignment'**
  String get spaTransportForwardedAccounts;

  /// No description provided for @spaFeesAssignedActive.
  ///
  /// In en, this message translates to:
  /// **'Fees assigned — student is now active'**
  String get spaFeesAssignedActive;

  /// No description provided for @spaAddFeeChargeRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one fee charge with a valid amount'**
  String get spaAddFeeChargeRequired;

  /// No description provided for @spaSelectRouteAssignedBusDriver.
  ///
  /// In en, this message translates to:
  /// **'Select a route with an assigned bus and driver'**
  String get spaSelectRouteAssignedBusDriver;

  /// No description provided for @spaFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String spaFailedWithError(String error);

  /// No description provided for @spaApproveAdmissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve admission'**
  String get spaApproveAdmissionTitle;

  /// No description provided for @spaAcceptDayScholarTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept day scholar — assign transport'**
  String get spaAcceptDayScholarTitle;

  /// No description provided for @spaAcceptBoardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept boarding student'**
  String get spaAcceptBoardingTitle;

  /// No description provided for @spaAcceptAssignFeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept student — assign fees'**
  String get spaAcceptAssignFeesTitle;

  /// No description provided for @spaAssignStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign {name}'**
  String spaAssignStudentTitle(String name);

  /// No description provided for @spaApproveAssignAction.
  ///
  /// In en, this message translates to:
  /// **'Approve & assign'**
  String get spaApproveAssignAction;

  /// No description provided for @spaConfirmClassAndStream.
  ///
  /// In en, this message translates to:
  /// **'Confirm class and stream for {admissionNo}.'**
  String spaConfirmClassAndStream(String admissionNo);

  /// No description provided for @spaAcademicApprovalPrerequisite.
  ///
  /// In en, this message translates to:
  /// **'All students must be academically approved before transport or boarding assignment.'**
  String get spaAcademicApprovalPrerequisite;

  /// No description provided for @spaClassRequired.
  ///
  /// In en, this message translates to:
  /// **'Class *'**
  String get spaClassRequired;

  /// No description provided for @spaStreamRequired.
  ///
  /// In en, this message translates to:
  /// **'Stream *'**
  String get spaStreamRequired;

  /// No description provided for @spaCouldNotLoadRoutes.
  ///
  /// In en, this message translates to:
  /// **'Could not load routes'**
  String get spaCouldNotLoadRoutes;

  /// No description provided for @spaHeadDriverHelp.
  ///
  /// In en, this message translates to:
  /// **'As head driver, accept this day scholar and assign a school bus on the requested route. Parent preference: {route} · Pickup: {pickup}.'**
  String spaHeadDriverHelp(String route, String pickup);

  /// No description provided for @spaNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'not specified'**
  String get spaNotSpecified;

  /// No description provided for @spaRouteRequired.
  ///
  /// In en, this message translates to:
  /// **'Route *'**
  String get spaRouteRequired;

  /// No description provided for @spaSelectRouteError.
  ///
  /// In en, this message translates to:
  /// **'Select a route'**
  String get spaSelectRouteError;

  /// No description provided for @spaBusVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Bus / vehicle'**
  String get spaBusVehicleLabel;

  /// No description provided for @spaSelectRouteFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a route first'**
  String get spaSelectRouteFirst;

  /// No description provided for @spaDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get spaDriverLabel;

  /// No description provided for @spaCouldNotLoadDormitories.
  ///
  /// In en, this message translates to:
  /// **'Could not load dormitories'**
  String get spaCouldNotLoadDormitories;

  /// No description provided for @spaHeadMatronHelp.
  ///
  /// In en, this message translates to:
  /// **'As head matron, accept this boarding student and place them in a dormitory. The dormitory matron will assign a room and bed next.'**
  String get spaHeadMatronHelp;

  /// No description provided for @spaDormitoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Dormitory *'**
  String get spaDormitoryRequired;

  /// No description provided for @spaSelectDormitoryError.
  ///
  /// In en, this message translates to:
  /// **'Select dormitory'**
  String get spaSelectDormitoryError;

  /// No description provided for @spaAssignedDormitoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned dormitory'**
  String get spaAssignedDormitoryLabel;

  /// No description provided for @spaAssignRoomBedHelp.
  ///
  /// In en, this message translates to:
  /// **'Assign a room and bed within the dormitory for this student.'**
  String get spaAssignRoomBedHelp;

  /// No description provided for @spaRoomRequired.
  ///
  /// In en, this message translates to:
  /// **'Room *'**
  String get spaRoomRequired;

  /// No description provided for @spaBedRequired.
  ///
  /// In en, this message translates to:
  /// **'Bed *'**
  String get spaBedRequired;

  /// No description provided for @doneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// No description provided for @ssaPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts'**
  String get ssaPageTitle;

  /// No description provided for @ssaPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create logins, edit account details, reset temporary passwords, and manage access.'**
  String get ssaPageSubtitle;

  /// No description provided for @ssaCreateStaffAccount.
  ///
  /// In en, this message translates to:
  /// **'Create staff account'**
  String get ssaCreateStaffAccount;

  /// No description provided for @ssaAssignProfiles.
  ///
  /// In en, this message translates to:
  /// **'Assign profiles'**
  String get ssaAssignProfiles;

  /// No description provided for @ssaAllHrEmployeesAssigned.
  ///
  /// In en, this message translates to:
  /// **'All HR employees have logins assigned.'**
  String get ssaAllHrEmployeesAssigned;

  /// No description provided for @ssaAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get ssaAssign;

  /// No description provided for @ssaAwaitingLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Awaiting login'**
  String get ssaAwaitingLoginTitle;

  /// No description provided for @ssaAwaitingLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'HR employees without a system profile'**
  String get ssaAwaitingLoginSubtitle;

  /// No description provided for @ssaNoPendingProfiles.
  ///
  /// In en, this message translates to:
  /// **'No pending profiles'**
  String get ssaNoPendingProfiles;

  /// No description provided for @ssaEveryHrEmployeeLinked.
  ///
  /// In en, this message translates to:
  /// **'Every HR employee is linked to a login.'**
  String get ssaEveryHrEmployeeLinked;

  /// No description provided for @ssaAssignLogin.
  ///
  /// In en, this message translates to:
  /// **'Assign login'**
  String get ssaAssignLogin;

  /// No description provided for @ssaSchoolLoginsTitle.
  ///
  /// In en, this message translates to:
  /// **'School logins'**
  String get ssaSchoolLoginsTitle;

  /// No description provided for @ssaSchoolLoginsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All staff accounts — edit name, email, password, and roles'**
  String get ssaSchoolLoginsSubtitle;

  /// No description provided for @ssaCouldNotLoadLogins.
  ///
  /// In en, this message translates to:
  /// **'Could not load logins'**
  String get ssaCouldNotLoadLogins;

  /// No description provided for @ssaNoStaffLogins.
  ///
  /// In en, this message translates to:
  /// **'No staff logins'**
  String get ssaNoStaffLogins;

  /// No description provided for @ssaNoStaffLoginsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a staff account or assign profiles to employees.'**
  String get ssaNoStaffLoginsMessage;

  /// No description provided for @ssaSearchAccounts.
  ///
  /// In en, this message translates to:
  /// **'Search accounts'**
  String get ssaSearchAccounts;

  /// No description provided for @ssaSearchAccountsHint.
  ///
  /// In en, this message translates to:
  /// **'Name, email, or role'**
  String get ssaSearchAccountsHint;

  /// No description provided for @ssaAccountsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} accounts'**
  String ssaAccountsCount(int count);

  /// No description provided for @ssaPrimaryRoleValue.
  ///
  /// In en, this message translates to:
  /// **'primary: {value}'**
  String ssaPrimaryRoleValue(String value);

  /// No description provided for @ssaExtraRolesValue.
  ///
  /// In en, this message translates to:
  /// **'extra roles: {value}'**
  String ssaExtraRolesValue(String value);

  /// No description provided for @ssaModulesValue.
  ///
  /// In en, this message translates to:
  /// **'modules: {value}'**
  String ssaModulesValue(String value);

  /// No description provided for @ssaHrEmployeeValue.
  ///
  /// In en, this message translates to:
  /// **'HR: {value}'**
  String ssaHrEmployeeValue(String value);

  /// No description provided for @ssaUnnamedAccount.
  ///
  /// In en, this message translates to:
  /// **'Unnamed account'**
  String get ssaUnnamedAccount;

  /// No description provided for @ssaYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get ssaYou;

  /// No description provided for @ssaSchoolAdmin.
  ///
  /// In en, this message translates to:
  /// **'School admin'**
  String get ssaSchoolAdmin;

  /// No description provided for @ssaPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get ssaPlatform;

  /// No description provided for @ssaTempPassword.
  ///
  /// In en, this message translates to:
  /// **'Temp password'**
  String get ssaTempPassword;

  /// No description provided for @ssaInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get ssaInactive;

  /// No description provided for @ssaRemoveLogin.
  ///
  /// In en, this message translates to:
  /// **'Remove login'**
  String get ssaRemoveLogin;

  /// No description provided for @ssaThisUser.
  ///
  /// In en, this message translates to:
  /// **'this user'**
  String get ssaThisUser;

  /// No description provided for @ssaRemoveStaffLoginQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove staff login?'**
  String get ssaRemoveStaffLoginQuestion;

  /// No description provided for @ssaRemoveLoginBody.
  ///
  /// In en, this message translates to:
  /// **'Remove login access for {name}?\n\nThey will disappear from school logins and return to Awaiting login if linked to an HR employee. This does not delete the HR employee record.'**
  String ssaRemoveLoginBody(String name);

  /// No description provided for @ssaLoginRemoved.
  ///
  /// In en, this message translates to:
  /// **'Login removed'**
  String get ssaLoginRemoved;

  /// No description provided for @ssaAccountIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Account id is missing. Refresh the page and try again.'**
  String get ssaAccountIdMissing;

  /// No description provided for @ssaChoosePrimaryRoleBeforeSaving.
  ///
  /// In en, this message translates to:
  /// **'Choose a primary role before saving.'**
  String get ssaChoosePrimaryRoleBeforeSaving;

  /// No description provided for @ssaTemporaryPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get ssaTemporaryPasswordTitle;

  /// No description provided for @ssaTemporaryPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Share this password securely:\n\n{password}\n\nThe user must choose a new password on next login.'**
  String ssaTemporaryPasswordBody(String password);

  /// No description provided for @ssaTemporaryPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Temporary password updated'**
  String get ssaTemporaryPasswordUpdated;

  /// No description provided for @ssaAccountUpdated.
  ///
  /// In en, this message translates to:
  /// **'Account updated'**
  String get ssaAccountUpdated;

  /// No description provided for @ssaAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account — {name}'**
  String ssaAccountTitle(String name);

  /// No description provided for @ssaAccountIdValue.
  ///
  /// In en, this message translates to:
  /// **'Account ID: {id}'**
  String ssaAccountIdValue(String id);

  /// No description provided for @ssaAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get ssaAccountDetails;

  /// No description provided for @ssaFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get ssaFullName;

  /// No description provided for @ssaLoginEmail.
  ///
  /// In en, this message translates to:
  /// **'Login email'**
  String get ssaLoginEmail;

  /// No description provided for @ssaSetTemporaryPassword.
  ///
  /// In en, this message translates to:
  /// **'Set new temporary password'**
  String get ssaSetTemporaryPassword;

  /// No description provided for @ssaSetTemporaryPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'User must change it on next login. Leave the field empty to auto-generate.'**
  String get ssaSetTemporaryPasswordHint;

  /// No description provided for @ssaTemporaryPasswordOptional.
  ///
  /// In en, this message translates to:
  /// **'Temporary password (optional)'**
  String get ssaTemporaryPasswordOptional;

  /// No description provided for @ssaLeaveEmptyGenerateSecure.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to generate a secure password on save'**
  String get ssaLeaveEmptyGenerateSecure;

  /// No description provided for @ssaLeaveEmptyAutoGenerate.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to auto-generate'**
  String get ssaLeaveEmptyAutoGenerate;

  /// No description provided for @ssaAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get ssaAccess;

  /// No description provided for @ssaPrimaryRole.
  ///
  /// In en, this message translates to:
  /// **'Primary role'**
  String get ssaPrimaryRole;

  /// No description provided for @ssaAdditionalRoles.
  ///
  /// In en, this message translates to:
  /// **'Additional roles'**
  String get ssaAdditionalRoles;

  /// No description provided for @ssaExtraModuleAccess.
  ///
  /// In en, this message translates to:
  /// **'Extra module access'**
  String get ssaExtraModuleAccess;

  /// No description provided for @ssaRolesModulesLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Roles and modules for school admin / platform accounts cannot be changed here. You can still update name, email, and password.'**
  String get ssaRolesModulesLockedHint;

  /// No description provided for @ssaAssignLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign login — {name}'**
  String ssaAssignLoginTitle(String name);

  /// No description provided for @ssaLoginCreated.
  ///
  /// In en, this message translates to:
  /// **'Login created'**
  String get ssaLoginCreated;

  /// No description provided for @ssaLoginCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'Email: {email}\nTemporary password: {password}\n\nShare securely. HR must change the password on first login.'**
  String ssaLoginCreatedBody(String email, String password);

  /// No description provided for @ssaCreateStaffAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Provision a new login with any assignable staff role.'**
  String get ssaCreateStaffAccountSubtitle;

  /// No description provided for @ssaCouldNotLoadRoles.
  ///
  /// In en, this message translates to:
  /// **'Could not load roles'**
  String get ssaCouldNotLoadRoles;

  /// No description provided for @ssaValidEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Valid email required'**
  String get ssaValidEmailRequired;

  /// No description provided for @ssaChooseRole.
  ///
  /// In en, this message translates to:
  /// **'Choose a primary role'**
  String get ssaChooseRole;

  /// No description provided for @ssaPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get ssaPasswordTooShort;

  /// No description provided for @ssaPasswordNeedsUpper.
  ///
  /// In en, this message translates to:
  /// **'Password needs an uppercase letter'**
  String get ssaPasswordNeedsUpper;

  /// No description provided for @ssaPasswordNeedsLower.
  ///
  /// In en, this message translates to:
  /// **'Password needs a lowercase letter'**
  String get ssaPasswordNeedsLower;

  /// No description provided for @ssaPasswordNeedsDigit.
  ///
  /// In en, this message translates to:
  /// **'Password needs a number'**
  String get ssaPasswordNeedsDigit;

  /// No description provided for @ssaCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get ssaCreateAccount;

  /// No description provided for @ssaAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get ssaAccountCreated;

  /// No description provided for @ssaAccountCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'Email: {email}\nTemporary password: {password}\n\nShare these credentials securely.'**
  String ssaAccountCreatedBody(String email, String password);

  /// No description provided for @ssaAssignProfilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Link HR employees to system logins with roles and module access.'**
  String get ssaAssignProfilesSubtitle;

  /// No description provided for @ssaCouldNotLoadEmployees.
  ///
  /// In en, this message translates to:
  /// **'Could not load employees'**
  String get ssaCouldNotLoadEmployees;

  /// No description provided for @ssaNoEmployeesAwaitingLogin.
  ///
  /// In en, this message translates to:
  /// **'No employees awaiting login'**
  String get ssaNoEmployeesAwaitingLogin;

  /// No description provided for @ssaAllHrRecordsLinked.
  ///
  /// In en, this message translates to:
  /// **'All HR records are linked.'**
  String get ssaAllHrRecordsLinked;

  /// No description provided for @hrwReportHeadcount.
  ///
  /// In en, this message translates to:
  /// **'Headcount'**
  String get hrwReportHeadcount;

  /// No description provided for @hrwReportLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get hrwReportLeave;

  /// No description provided for @hrwReportAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get hrwReportAttendance;

  /// No description provided for @hrwReportPayroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get hrwReportPayroll;

  /// No description provided for @hrwReportDepartments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get hrwReportDepartments;

  /// No description provided for @hrwSelfServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Self service'**
  String get hrwSelfServiceTitle;

  /// No description provided for @hrwSelfServiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'My payslips, leave balances, and requests'**
  String get hrwSelfServiceSubtitle;

  /// No description provided for @hrwCouldNotLoadPortal.
  ///
  /// In en, this message translates to:
  /// **'Could not load portal'**
  String get hrwCouldNotLoadPortal;

  /// No description provided for @hrwNoEmployeeProfileLinked.
  ///
  /// In en, this message translates to:
  /// **'No employee profile linked'**
  String get hrwNoEmployeeProfileLinked;

  /// No description provided for @hrwAskHrLinkAccount.
  ///
  /// In en, this message translates to:
  /// **'Ask HR to link your user account to an employee record.'**
  String get hrwAskHrLinkAccount;

  /// No description provided for @hrwViewEmployees.
  ///
  /// In en, this message translates to:
  /// **'View employees'**
  String get hrwViewEmployees;

  /// No description provided for @hrwMyProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get hrwMyProfile;

  /// No description provided for @hrwLeaveBalanceLine.
  ///
  /// In en, this message translates to:
  /// **'{leaveType}: {remaining} / {entitled} days'**
  String hrwLeaveBalanceLine(
      String leaveType, String remaining, String entitled);

  /// No description provided for @hrwRecentPayslips.
  ///
  /// In en, this message translates to:
  /// **'Recent payslips'**
  String get hrwRecentPayslips;

  /// No description provided for @hrwAllPayroll.
  ///
  /// In en, this message translates to:
  /// **'All payroll'**
  String get hrwAllPayroll;

  /// No description provided for @hrwNoPayslipsYet.
  ///
  /// In en, this message translates to:
  /// **'No payslips yet.'**
  String get hrwNoPayslipsYet;

  /// No description provided for @hrwPayslip.
  ///
  /// In en, this message translates to:
  /// **'Payslip'**
  String get hrwPayslip;

  /// No description provided for @hrwNetLine.
  ///
  /// In en, this message translates to:
  /// **'Net: {amount}'**
  String hrwNetLine(String amount);

  /// No description provided for @hrwMyLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'My leave requests'**
  String get hrwMyLeaveRequests;

  /// No description provided for @hrwPerformanceReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance reviews'**
  String get hrwPerformanceReviewsTitle;

  /// No description provided for @hrwPerformanceReviewsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Appraisals and staff development'**
  String get hrwPerformanceReviewsSubtitle;

  /// No description provided for @hrwReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get hrwReview;

  /// No description provided for @hrwReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{period} · Rating {rating}'**
  String hrwReviewSubtitle(String period, String rating);

  /// No description provided for @hrwDisciplinaryRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Disciplinary records'**
  String get hrwDisciplinaryRecordsTitle;

  /// No description provided for @hrwDisciplinaryRecordsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Conduct cases and outcomes'**
  String get hrwDisciplinaryRecordsSubtitle;

  /// No description provided for @hrwCase.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get hrwCase;

  /// No description provided for @hrwTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get hrwTrainingTitle;

  /// No description provided for @hrwTrainingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Courses, certifications, and CPD'**
  String get hrwTrainingSubtitle;

  /// No description provided for @hrwTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get hrwTraining;

  /// No description provided for @hrwAddRecord.
  ///
  /// In en, this message translates to:
  /// **'Add record'**
  String get hrwAddRecord;

  /// No description provided for @hrwCouldNotLoadRecords.
  ///
  /// In en, this message translates to:
  /// **'Could not load records'**
  String get hrwCouldNotLoadRecords;

  /// No description provided for @hrwNoRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get hrwNoRecordsYet;

  /// No description provided for @hrwAddReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add review'**
  String get hrwAddReviewTitle;

  /// No description provided for @hrwAddDisciplinaryCaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Add disciplinary case'**
  String get hrwAddDisciplinaryCaseTitle;

  /// No description provided for @hrwAddTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Add training'**
  String get hrwAddTrainingTitle;

  /// No description provided for @hrwReviewPeriod.
  ///
  /// In en, this message translates to:
  /// **'Review period'**
  String get hrwReviewPeriod;

  /// No description provided for @hrwIncidentSummary.
  ///
  /// In en, this message translates to:
  /// **'Incident summary'**
  String get hrwIncidentSummary;

  /// No description provided for @hrwCourseName.
  ///
  /// In en, this message translates to:
  /// **'Course name'**
  String get hrwCourseName;

  /// No description provided for @hrwRating15.
  ///
  /// In en, this message translates to:
  /// **'Rating (1-5)'**
  String get hrwRating15;

  /// No description provided for @hrfProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get hrfProfileTitle;

  /// No description provided for @hrfPersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get hrfPersonalTitle;

  /// No description provided for @hrfEmploymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Employment'**
  String get hrfEmploymentTitle;

  /// No description provided for @hrfContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get hrfContactTitle;

  /// No description provided for @hrfStatutoryPayrollTitle.
  ///
  /// In en, this message translates to:
  /// **'Statutory & payroll'**
  String get hrfStatutoryPayrollTitle;

  /// No description provided for @hrfAcademicTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get hrfAcademicTitle;

  /// No description provided for @hrfGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get hrfGenderLabel;

  /// No description provided for @hrfDateOfBirthLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get hrfDateOfBirthLabel;

  /// No description provided for @hrfNationalityLabel.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get hrfNationalityLabel;

  /// No description provided for @hrfMaritalStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Marital status'**
  String get hrfMaritalStatusLabel;

  /// No description provided for @hrfNationalIdLabel.
  ///
  /// In en, this message translates to:
  /// **'National ID (NIDA)'**
  String get hrfNationalIdLabel;

  /// No description provided for @hrfAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get hrfAddressLabel;

  /// No description provided for @hrfRegionLabel.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get hrfRegionLabel;

  /// No description provided for @hrfDistrictLabel.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get hrfDistrictLabel;

  /// No description provided for @hrfWardLabel.
  ///
  /// In en, this message translates to:
  /// **'Ward'**
  String get hrfWardLabel;

  /// No description provided for @hrfDepartmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get hrfDepartmentLabel;

  /// No description provided for @hrfDesignationLabel.
  ///
  /// In en, this message translates to:
  /// **'Designation'**
  String get hrfDesignationLabel;

  /// No description provided for @hrfStaffRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Staff role'**
  String get hrfStaffRoleLabel;

  /// No description provided for @hrfEmploymentTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Employment type'**
  String get hrfEmploymentTypeLabel;

  /// No description provided for @hrfHireDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Hire date'**
  String get hrfHireDateLabel;

  /// No description provided for @hrfStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get hrfStatusLabel;

  /// No description provided for @hrfBasicSalaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Basic salary (TZS)'**
  String get hrfBasicSalaryLabel;

  /// No description provided for @hrfPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get hrfPhoneLabel;

  /// No description provided for @hrfEmergencyContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact'**
  String get hrfEmergencyContactLabel;

  /// No description provided for @hrfEmergencyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency name'**
  String get hrfEmergencyNameLabel;

  /// No description provided for @hrfEmergencyPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency phone'**
  String get hrfEmergencyPhoneLabel;

  /// No description provided for @hrfRelationshipLabel.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get hrfRelationshipLabel;

  /// No description provided for @hrfTinLabel.
  ///
  /// In en, this message translates to:
  /// **'TIN'**
  String get hrfTinLabel;

  /// No description provided for @hrfNssfLabel.
  ///
  /// In en, this message translates to:
  /// **'NSSF'**
  String get hrfNssfLabel;

  /// No description provided for @hrfPensionLabel.
  ///
  /// In en, this message translates to:
  /// **'Pension'**
  String get hrfPensionLabel;

  /// No description provided for @hrfSchoolLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'School level'**
  String get hrfSchoolLevelLabel;

  /// No description provided for @hrfTeachingExperienceYearsLabel.
  ///
  /// In en, this message translates to:
  /// **'Teaching experience (years)'**
  String get hrfTeachingExperienceYearsLabel;

  /// No description provided for @hrfQualifiedSubjectsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Qualified subjects (count)'**
  String get hrfQualifiedSubjectsCountLabel;

  /// No description provided for @hrfSubjectNamesLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject names'**
  String get hrfSubjectNamesLabel;

  /// No description provided for @hrfClassesAssignedLabel.
  ///
  /// In en, this message translates to:
  /// **'Classes assigned'**
  String get hrfClassesAssignedLabel;

  /// No description provided for @hrfProfessionalRegistrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Professional registration'**
  String get hrfProfessionalRegistrationLabel;

  /// No description provided for @hrfTeachingLicenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Teaching license'**
  String get hrfTeachingLicenseLabel;

  /// No description provided for @hrfEmployeeCreatedAddQualifications.
  ///
  /// In en, this message translates to:
  /// **'Employee created. Add teacher qualifications on the Academic tab.'**
  String get hrfEmployeeCreatedAddQualifications;

  /// No description provided for @hrfEmployeeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Employee updated'**
  String get hrfEmployeeUpdated;

  /// No description provided for @hrfEmployeeCreated.
  ///
  /// In en, this message translates to:
  /// **'Employee created'**
  String get hrfEmployeeCreated;

  /// No description provided for @hrfEditEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit employee'**
  String get hrfEditEmployeeTitle;

  /// No description provided for @hrfAddEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Add employee'**
  String get hrfAddEmployeeTitle;

  /// No description provided for @hrfAddEmployeeQualificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add employee — qualifications'**
  String get hrfAddEmployeeQualificationsTitle;

  /// No description provided for @hrfTeachingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete all tabs, then create the record to add qualified subjects on Academic.'**
  String get hrfTeachingSubtitle;

  /// No description provided for @hrfDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'HR registers staff after the school administrator creates system accounts.'**
  String get hrfDefaultSubtitle;

  /// No description provided for @hrfTabBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get hrfTabBasic;

  /// No description provided for @hrfTabContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get hrfTabContact;

  /// No description provided for @hrfTabEmployment.
  ///
  /// In en, this message translates to:
  /// **'Employment'**
  String get hrfTabEmployment;

  /// No description provided for @hrfTabSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get hrfTabSystem;

  /// No description provided for @hrfTabPayroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get hrfTabPayroll;

  /// No description provided for @hrfTabAcademic.
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get hrfTabAcademic;

  /// No description provided for @hrfTabOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get hrfTabOther;

  /// No description provided for @hrfEmployeeNumberAuto.
  ///
  /// In en, this message translates to:
  /// **'Employee number (auto-generated)'**
  String get hrfEmployeeNumberAuto;

  /// No description provided for @hrfFirstNameRequired.
  ///
  /// In en, this message translates to:
  /// **'First name *'**
  String get hrfFirstNameRequired;

  /// No description provided for @hrfMiddleName.
  ///
  /// In en, this message translates to:
  /// **'Middle name'**
  String get hrfMiddleName;

  /// No description provided for @hrfLastNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Last name *'**
  String get hrfLastNameRequired;

  /// No description provided for @hrfVoterIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Voter ID'**
  String get hrfVoterIdLabel;

  /// No description provided for @hrfDrivingLicenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Driving license (drivers)'**
  String get hrfDrivingLicenseLabel;

  /// No description provided for @drivingLicenseFormatHint.
  ///
  /// In en, this message translates to:
  /// **'Format: DL/TZ/12345678 or DL/TZ/123456789'**
  String get drivingLicenseFormatHint;

  /// No description provided for @drivingLicenseInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Tanzania driving license (DL/TZ/ followed by 8 or 9 digits)'**
  String get drivingLicenseInvalidFormat;

  /// No description provided for @hrfTinNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'TIN number'**
  String get hrfTinNumberLabel;

  /// No description provided for @hrfMobileNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get hrfMobileNumberLabel;

  /// No description provided for @hrfAlternativePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Alternative phone'**
  String get hrfAlternativePhoneLabel;

  /// No description provided for @hrfPhysicalAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Physical address'**
  String get hrfPhysicalAddressLabel;

  /// No description provided for @hrfEmergencyContactNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact name'**
  String get hrfEmergencyContactNameLabel;

  /// No description provided for @hrfEmergencyContactPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact phone'**
  String get hrfEmergencyContactPhoneLabel;

  /// No description provided for @hrfEmergencyRelationshipLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency relationship'**
  String get hrfEmergencyRelationshipLabel;

  /// No description provided for @hrfStaffTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Staff type'**
  String get hrfStaffTypeLabel;

  /// No description provided for @hrfDesignationPositionLabel.
  ///
  /// In en, this message translates to:
  /// **'Designation / position'**
  String get hrfDesignationPositionLabel;

  /// No description provided for @hrfEmploymentStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Employment status'**
  String get hrfEmploymentStatusLabel;

  /// No description provided for @hrfDateHiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Date hired'**
  String get hrfDateHiredLabel;

  /// No description provided for @hrfProbationStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Probation start'**
  String get hrfProbationStartLabel;

  /// No description provided for @hrfProbationEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Probation end'**
  String get hrfProbationEndLabel;

  /// No description provided for @hrfBasicSalaryInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Basic salary (TZS)'**
  String get hrfBasicSalaryInputLabel;

  /// No description provided for @hrfLinkAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Link to a user account created by the school administrator.'**
  String get hrfLinkAccountHint;

  /// No description provided for @hrfUsernameEmailLoginLabel.
  ///
  /// In en, this message translates to:
  /// **'Username / email login'**
  String get hrfUsernameEmailLoginLabel;

  /// No description provided for @hrfSystemRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'System role'**
  String get hrfSystemRoleLabel;

  /// No description provided for @hrfAccountStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Account status'**
  String get hrfAccountStatusLabel;

  /// No description provided for @hrfBankNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get hrfBankNameLabel;

  /// No description provided for @hrfAccountNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get hrfAccountNameLabel;

  /// No description provided for @hrfAccountNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get hrfAccountNumberLabel;

  /// No description provided for @hrfBranchLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get hrfBranchLabel;

  /// No description provided for @hrfMobileMoneyNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile money number'**
  String get hrfMobileMoneyNumberLabel;

  /// No description provided for @hrfNssfNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'NSSF number'**
  String get hrfNssfNumberLabel;

  /// No description provided for @hrfPensionNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Pension number'**
  String get hrfPensionNumberLabel;

  /// No description provided for @hrfPayeNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'PAYE number'**
  String get hrfPayeNumberLabel;

  /// No description provided for @hrfLeaveEntitlementsDays.
  ///
  /// In en, this message translates to:
  /// **'Leave entitlements (days)'**
  String get hrfLeaveEntitlementsDays;

  /// No description provided for @hrfAnnualLeaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Annual leave'**
  String get hrfAnnualLeaveLabel;

  /// No description provided for @hrfSickLeaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Sick leave'**
  String get hrfSickLeaveLabel;

  /// No description provided for @hrfMaternityLeaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Maternity leave'**
  String get hrfMaternityLeaveLabel;

  /// No description provided for @hrfCompassionLeaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Compassion leave'**
  String get hrfCompassionLeaveLabel;

  /// No description provided for @hrfAcademicFieldsTeachingOnly.
  ///
  /// In en, this message translates to:
  /// **'Academic fields apply to teaching staff only. Set staff type to Teaching on the Employment tab.'**
  String get hrfAcademicFieldsTeachingOnly;

  /// No description provided for @hrfSchoolLevelTaughtRequired.
  ///
  /// In en, this message translates to:
  /// **'School level taught *'**
  String get hrfSchoolLevelTaughtRequired;

  /// No description provided for @hrfSchoolLevelTaughtHelper.
  ///
  /// In en, this message translates to:
  /// **'Pre-primary, primary, or secondary'**
  String get hrfSchoolLevelTaughtHelper;

  /// No description provided for @hrfTeachingExperienceInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Teaching experience (years)'**
  String get hrfTeachingExperienceInputLabel;

  /// No description provided for @hrfNumberQualifiedSubjectsLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of qualified subjects'**
  String get hrfNumberQualifiedSubjectsLabel;

  /// No description provided for @hrfNumberQualifiedSubjectsHelper.
  ///
  /// In en, this message translates to:
  /// **'How many subjects this teacher is qualified to teach'**
  String get hrfNumberQualifiedSubjectsHelper;

  /// No description provided for @hrfSubjectNamesInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject names'**
  String get hrfSubjectNamesInputLabel;

  /// No description provided for @hrfSubjectNamesInputHelper.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated, e.g. Mathematics, Physics, Chemistry'**
  String get hrfSubjectNamesInputHelper;

  /// No description provided for @hrfProfessionalRegistrationInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Professional registration number'**
  String get hrfProfessionalRegistrationInputLabel;

  /// No description provided for @hrfTeachingLicenseInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Teaching license number'**
  String get hrfTeachingLicenseInputLabel;

  /// No description provided for @hrfClassesStreamsAssignedLabel.
  ///
  /// In en, this message translates to:
  /// **'Classes / streams assigned'**
  String get hrfClassesStreamsAssignedLabel;

  /// No description provided for @hrfTeacherQualificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher qualifications'**
  String get hrfTeacherQualificationsTitle;

  /// No description provided for @hrfTeacherQualificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Qualified subjects and credentials'**
  String get hrfTeacherQualificationsSubtitle;

  /// No description provided for @hrfSaveRecordFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Save the employee record first (click Create), then add qualified subjects here without leaving enrollment.'**
  String get hrfSaveRecordFirstHint;

  /// No description provided for @hrfCreateEmployeeToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Create employee to unlock'**
  String get hrfCreateEmployeeToUnlock;

  /// No description provided for @hrfMedicalTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get hrfMedicalTitle;

  /// No description provided for @hrfBloodGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get hrfBloodGroupLabel;

  /// No description provided for @hrfAllergiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get hrfAllergiesLabel;

  /// No description provided for @hrfChronicConditionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Chronic conditions'**
  String get hrfChronicConditionsLabel;

  /// No description provided for @hrfMedicalNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Medical notes'**
  String get hrfMedicalNotesLabel;

  /// No description provided for @hrfAttendanceDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance devices'**
  String get hrfAttendanceDevicesTitle;

  /// No description provided for @hrfCheckInMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Check-in method'**
  String get hrfCheckInMethodLabel;

  /// No description provided for @hrfRfidCardNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'RFID card number'**
  String get hrfRfidCardNumberLabel;

  /// No description provided for @hrfFingerprintIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint ID'**
  String get hrfFingerprintIdLabel;

  /// No description provided for @sahAdministratorFallback.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get sahAdministratorFallback;

  /// No description provided for @sahAdminConsoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin console'**
  String get sahAdminConsoleTitle;

  /// No description provided for @sahAdminConsoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Institution monitoring, identity governance, and compliance oversight'**
  String get sahAdminConsoleSubtitle;

  /// No description provided for @sahStaffAccess.
  ///
  /// In en, this message translates to:
  /// **'Staff access'**
  String get sahStaffAccess;

  /// No description provided for @sahCouldNotLoadOverview.
  ///
  /// In en, this message translates to:
  /// **'Could not load monitoring overview'**
  String get sahCouldNotLoadOverview;

  /// No description provided for @sahGoodDay.
  ///
  /// In en, this message translates to:
  /// **'Good day, {name}'**
  String sahGoodDay(String name);

  /// No description provided for @sahWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Monitor this institution from one console — identity integrity, attention queues, and audit posture. Use support access only when helping staff.'**
  String get sahWelcomeMessage;

  /// No description provided for @sahOperationalSignalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Operational signals'**
  String get sahOperationalSignalsTitle;

  /// No description provided for @sahOperationalSignalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cross-module readouts for situational awareness — finance and academics teams own resolution.'**
  String get sahOperationalSignalsSubtitle;

  /// No description provided for @sahInstitutionFallbackName.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get sahInstitutionFallbackName;

  /// No description provided for @sahInstitutionScopeLine.
  ///
  /// In en, this message translates to:
  /// **'Institution admin scope · {active} active logins · {students} students enrolled'**
  String sahInstitutionScopeLine(String active, String students);

  /// No description provided for @sahMonitorMode.
  ///
  /// In en, this message translates to:
  /// **'Monitor mode'**
  String get sahMonitorMode;

  /// No description provided for @sahIdentityIntegrityTitle.
  ///
  /// In en, this message translates to:
  /// **'Identity integrity'**
  String get sahIdentityIntegrityTitle;

  /// No description provided for @sahIdentityIntegritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'IAM posture for staff — inspired by district identity governance consoles'**
  String get sahIdentityIntegritySubtitle;

  /// No description provided for @sahHrLinkageLabel.
  ///
  /// In en, this message translates to:
  /// **'HR linkage'**
  String get sahHrLinkageLabel;

  /// No description provided for @sahLinkedOfEmployees.
  ///
  /// In en, this message translates to:
  /// **'{linked} of {total} employees'**
  String sahLinkedOfEmployees(String linked, String total);

  /// No description provided for @sahAwaitingLoginLabel.
  ///
  /// In en, this message translates to:
  /// **'Awaiting login'**
  String get sahAwaitingLoginLabel;

  /// No description provided for @sahProvisionedInHrOnly.
  ///
  /// In en, this message translates to:
  /// **'Provisioned in HR only'**
  String get sahProvisionedInHrOnly;

  /// No description provided for @sahTempPasswordsLabel.
  ///
  /// In en, this message translates to:
  /// **'Temp passwords'**
  String get sahTempPasswordsLabel;

  /// No description provided for @sahMustChangeOnSignIn.
  ///
  /// In en, this message translates to:
  /// **'Must change on sign-in'**
  String get sahMustChangeOnSignIn;

  /// No description provided for @sahUnlinkedRecordsLabel.
  ///
  /// In en, this message translates to:
  /// **'Unlinked records'**
  String get sahUnlinkedRecordsLabel;

  /// No description provided for @sahNoSystemUserMapped.
  ///
  /// In en, this message translates to:
  /// **'No system user mapped'**
  String get sahNoSystemUserMapped;

  /// No description provided for @sahGovernanceActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Governance actions'**
  String get sahGovernanceActionsTitle;

  /// No description provided for @sahGovernanceActionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Primary admin duties — not operational workflows'**
  String get sahGovernanceActionsSubtitle;

  /// No description provided for @sahAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get sahAuditLog;

  /// No description provided for @sahComplianceReports.
  ///
  /// In en, this message translates to:
  /// **'Compliance reports'**
  String get sahComplianceReports;

  /// No description provided for @sahWorkflowPolicy.
  ///
  /// In en, this message translates to:
  /// **'Workflow policy'**
  String get sahWorkflowPolicy;

  /// No description provided for @sahHrRecords.
  ///
  /// In en, this message translates to:
  /// **'HR records'**
  String get sahHrRecords;

  /// No description provided for @sahActiveLogins.
  ///
  /// In en, this message translates to:
  /// **'Active logins'**
  String get sahActiveLogins;

  /// No description provided for @sahTempPassword.
  ///
  /// In en, this message translates to:
  /// **'Temp password'**
  String get sahTempPassword;

  /// No description provided for @sahAccessLifecycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Access lifecycle'**
  String get sahAccessLifecycleTitle;

  /// No description provided for @sahAccessLifecycleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Staff identity journey — provision, link, activate, secure'**
  String get sahAccessLifecycleSubtitle;

  /// No description provided for @sahIdentityProvisioning.
  ///
  /// In en, this message translates to:
  /// **'Identity provisioning'**
  String get sahIdentityProvisioning;

  /// No description provided for @sahAllHrStaffLinked.
  ///
  /// In en, this message translates to:
  /// **'All HR staff linked'**
  String get sahAllHrStaffLinked;

  /// No description provided for @sahPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String sahPendingCount(String count);

  /// No description provided for @sahPasswordHygiene.
  ///
  /// In en, this message translates to:
  /// **'Password hygiene'**
  String get sahPasswordHygiene;

  /// No description provided for @sahNoTempPasswords.
  ///
  /// In en, this message translates to:
  /// **'No temp passwords'**
  String get sahNoTempPasswords;

  /// No description provided for @sahOutstandingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} outstanding'**
  String sahOutstandingCount(String count);

  /// No description provided for @sahWorkflowSla.
  ///
  /// In en, this message translates to:
  /// **'Workflow SLA'**
  String get sahWorkflowSla;

  /// No description provided for @sahQueueClear.
  ///
  /// In en, this message translates to:
  /// **'Queue clear'**
  String get sahQueueClear;

  /// No description provided for @sahInBacklog.
  ///
  /// In en, this message translates to:
  /// **'{count} in backlog'**
  String sahInBacklog(String count);

  /// No description provided for @sahAuditTrail.
  ///
  /// In en, this message translates to:
  /// **'Audit trail'**
  String get sahAuditTrail;

  /// No description provided for @sahLoggingActive.
  ///
  /// In en, this message translates to:
  /// **'Logging active'**
  String get sahLoggingActive;

  /// No description provided for @sahAllClear.
  ///
  /// In en, this message translates to:
  /// **'All clear'**
  String get sahAllClear;

  /// No description provided for @sahNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get sahNeedsReview;

  /// No description provided for @sahActionRequired.
  ///
  /// In en, this message translates to:
  /// **'Action required'**
  String get sahActionRequired;

  /// No description provided for @sahStaffWithoutLogin.
  ///
  /// In en, this message translates to:
  /// **'{count} staff without system login'**
  String sahStaffWithoutLogin(String count);

  /// No description provided for @sahHrRecordsNoLoginProfile.
  ///
  /// In en, this message translates to:
  /// **'HR records exist but no login profile assigned'**
  String get sahHrRecordsNoLoginProfile;

  /// No description provided for @sahAssignAccess.
  ///
  /// In en, this message translates to:
  /// **'Assign access'**
  String get sahAssignAccess;

  /// No description provided for @sahAccountsOnTempPassword.
  ///
  /// In en, this message translates to:
  /// **'{count} accounts on temporary password'**
  String sahAccountsOnTempPassword(String count);

  /// No description provided for @sahStaffMustChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Staff must change password on first sign-in'**
  String get sahStaffMustChangePassword;

  /// No description provided for @sahReviewAccounts.
  ///
  /// In en, this message translates to:
  /// **'Review accounts'**
  String get sahReviewAccounts;

  /// No description provided for @sahWorkflowItemsPending.
  ///
  /// In en, this message translates to:
  /// **'{count} workflow items pending'**
  String sahWorkflowItemsPending(String count);

  /// No description provided for @sahMonitorApprovalQueues.
  ///
  /// In en, this message translates to:
  /// **'Monitor approval queues — escalate if SLA is at risk'**
  String get sahMonitorApprovalQueues;

  /// No description provided for @sahViewQueue.
  ///
  /// In en, this message translates to:
  /// **'View queue'**
  String get sahViewQueue;

  /// No description provided for @sahStudentLeaveRequestsPending.
  ///
  /// In en, this message translates to:
  /// **'{count} student leave requests pending'**
  String sahStudentLeaveRequestsPending(String count);

  /// No description provided for @sahAwaitingApprovalOperations.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval in operations workflow'**
  String get sahAwaitingApprovalOperations;

  /// No description provided for @sahMonitor.
  ///
  /// In en, this message translates to:
  /// **'Monitor'**
  String get sahMonitor;

  /// No description provided for @sahFeeAccountsOutstanding.
  ///
  /// In en, this message translates to:
  /// **'{count} fee accounts with outstanding balance'**
  String sahFeeAccountsOutstanding(String count);

  /// No description provided for @sahFeeOutstandingDetail.
  ///
  /// In en, this message translates to:
  /// **'{amount} TZS total outstanding — finance team owns collection'**
  String sahFeeOutstandingDetail(String amount);

  /// No description provided for @sahViewReport.
  ///
  /// In en, this message translates to:
  /// **'View report'**
  String get sahViewReport;

  /// No description provided for @sahHrRecordsNotLinked.
  ///
  /// In en, this message translates to:
  /// **'{count} HR records not linked to logins'**
  String sahHrRecordsNotLinked(String count);

  /// No description provided for @sahVerifyEmployeeEmails.
  ///
  /// In en, this message translates to:
  /// **'Verify employee emails and assign profiles when ready'**
  String get sahVerifyEmployeeEmails;

  /// No description provided for @sahAttentionQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Attention queue'**
  String get sahAttentionQueueTitle;

  /// No description provided for @sahNoAttentionItemsMessage.
  ///
  /// In en, this message translates to:
  /// **'No items need your attention. System indicators are within normal range.'**
  String get sahNoAttentionItemsMessage;

  /// No description provided for @sahAttentionQueueCount.
  ///
  /// In en, this message translates to:
  /// **'Attention queue ({count})'**
  String sahAttentionQueueCount(String count);

  /// No description provided for @sahAttentionQueueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Items that may need governance or support intervention'**
  String get sahAttentionQueueSubtitle;

  /// No description provided for @sahEnrolledStudents.
  ///
  /// In en, this message translates to:
  /// **'Enrolled students'**
  String get sahEnrolledStudents;

  /// No description provided for @sahStaffOnSystem.
  ///
  /// In en, this message translates to:
  /// **'Staff on system'**
  String get sahStaffOnSystem;

  /// No description provided for @sahAwaitingLoginCount.
  ///
  /// In en, this message translates to:
  /// **'{count} awaiting login'**
  String sahAwaitingLoginCount(String count);

  /// No description provided for @sahTempPasswordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} temp password'**
  String sahTempPasswordCount(String count);

  /// No description provided for @sahAttendanceToday.
  ///
  /// In en, this message translates to:
  /// **'Attendance today'**
  String get sahAttendanceToday;

  /// No description provided for @sahFeeExposure.
  ///
  /// In en, this message translates to:
  /// **'Fee exposure'**
  String get sahFeeExposure;

  /// No description provided for @sahAccountsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} accounts'**
  String sahAccountsCount(String count);

  /// No description provided for @sahWorkflowBacklog.
  ///
  /// In en, this message translates to:
  /// **'Workflow backlog'**
  String get sahWorkflowBacklog;

  /// No description provided for @sahIdentityAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Identity & access'**
  String get sahIdentityAccessTitle;

  /// No description provided for @sahIdentityAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your core responsibility — staff logins, roles, and module access'**
  String get sahIdentityAccessSubtitle;

  /// No description provided for @sahManageStaffAccounts.
  ///
  /// In en, this message translates to:
  /// **'Manage staff accounts'**
  String get sahManageStaffAccounts;

  /// No description provided for @sahRecentSchoolLogins.
  ///
  /// In en, this message translates to:
  /// **'Recent school logins'**
  String get sahRecentSchoolLogins;

  /// No description provided for @sahTempPwdShort.
  ///
  /// In en, this message translates to:
  /// **'Temp pwd'**
  String get sahTempPwdShort;

  /// No description provided for @sahInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get sahInactive;

  /// No description provided for @sahGovernanceAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Governance & audit'**
  String get sahGovernanceAuditTitle;

  /// No description provided for @sahGovernanceAuditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Oversight tools — configuration and compliance, not daily operations'**
  String get sahGovernanceAuditSubtitle;

  /// No description provided for @sahAuditLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who changed what across the system'**
  String get sahAuditLogSubtitle;

  /// No description provided for @sahReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get sahReports;

  /// No description provided for @sahReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export summaries for board and compliance reviews'**
  String get sahReportsSubtitle;

  /// No description provided for @sahWorkflowPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'SLA timeouts and escalation rules'**
  String get sahWorkflowPolicySubtitle;

  /// No description provided for @sahAutomation.
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get sahAutomation;

  /// No description provided for @sahAutomationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled alerts and workflow triggers'**
  String get sahAutomationSubtitle;

  /// No description provided for @sahCommunicationAudit.
  ///
  /// In en, this message translates to:
  /// **'Communication audit'**
  String get sahCommunicationAudit;

  /// No description provided for @sahCommunicationAuditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notices and broadcast history'**
  String get sahCommunicationAuditSubtitle;

  /// No description provided for @sahModuleSupportAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Module support access'**
  String get sahModuleSupportAccessTitle;

  /// No description provided for @sahModuleSupportAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open operational modules only when assisting staff — not for routine work'**
  String get sahModuleSupportAccessSubtitle;

  /// No description provided for @sahDayToDayOperationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Day-to-day operations belong to headmaster, academic master, finance, and department leads.'**
  String get sahDayToDayOperationsMessage;

  /// No description provided for @sahHideSupportModules.
  ///
  /// In en, this message translates to:
  /// **'Hide support modules'**
  String get sahHideSupportModules;

  /// No description provided for @sahShowSupportModules.
  ///
  /// In en, this message translates to:
  /// **'Show support modules'**
  String get sahShowSupportModules;

  /// No description provided for @autoHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Automation & rules'**
  String get autoHubTitle;

  /// No description provided for @autoHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No-code rules across admissions, finance, HR, attendance & more'**
  String get autoHubSubtitle;

  /// No description provided for @autoCreateRule.
  ///
  /// In en, this message translates to:
  /// **'Create rule'**
  String get autoCreateRule;

  /// No description provided for @autoActiveRules.
  ///
  /// In en, this message translates to:
  /// **'Active rules'**
  String get autoActiveRules;

  /// No description provided for @autoFailedRuns.
  ///
  /// In en, this message translates to:
  /// **'Failed runs'**
  String get autoFailedRuns;

  /// No description provided for @autoSuccessRate.
  ///
  /// In en, this message translates to:
  /// **'Success rate'**
  String get autoSuccessRate;

  /// No description provided for @autoAllRules.
  ///
  /// In en, this message translates to:
  /// **'All rules'**
  String get autoAllRules;

  /// No description provided for @autoExecutions.
  ///
  /// In en, this message translates to:
  /// **'Executions'**
  String get autoExecutions;

  /// No description provided for @autoAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get autoAuditLog;

  /// No description provided for @autoRecentExecutions.
  ///
  /// In en, this message translates to:
  /// **'Recent executions'**
  String get autoRecentExecutions;

  /// No description provided for @autoRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Automation rules'**
  String get autoRulesTitle;

  /// No description provided for @autoRuleDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rule details'**
  String get autoRuleDetailsTitle;

  /// No description provided for @autoExecutedStatus.
  ///
  /// In en, this message translates to:
  /// **'Executed: {status}'**
  String autoExecutedStatus(String status);

  /// No description provided for @autoTriggerSchedule.
  ///
  /// In en, this message translates to:
  /// **'Trigger: {trigger} · Schedule: {schedule}'**
  String autoTriggerSchedule(String trigger, String schedule);

  /// No description provided for @autoExecutionsFailures.
  ///
  /// In en, this message translates to:
  /// **'Executions: {executions} · Failures: {failures}'**
  String autoExecutionsFailures(String executions, String failures);

  /// No description provided for @autoConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get autoConditions;

  /// No description provided for @autoActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get autoActions;

  /// No description provided for @autoNewRule.
  ///
  /// In en, this message translates to:
  /// **'New rule'**
  String get autoNewRule;

  /// No description provided for @autoRuleCreated.
  ///
  /// In en, this message translates to:
  /// **'Rule created'**
  String get autoRuleCreated;

  /// No description provided for @autoRuleName.
  ///
  /// In en, this message translates to:
  /// **'Rule name'**
  String get autoRuleName;

  /// No description provided for @autoTrigger.
  ///
  /// In en, this message translates to:
  /// **'Trigger'**
  String get autoTrigger;

  /// No description provided for @autoRealTime.
  ///
  /// In en, this message translates to:
  /// **'Real-time'**
  String get autoRealTime;

  /// No description provided for @autoDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get autoDaily;

  /// No description provided for @autoWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get autoWeekly;

  /// No description provided for @autoSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get autoSchedule;

  /// No description provided for @autoCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get autoCondition;

  /// No description provided for @autoField.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get autoField;

  /// No description provided for @autoGreaterThan.
  ///
  /// In en, this message translates to:
  /// **'Greater than'**
  String get autoGreaterThan;

  /// No description provided for @autoLessThan.
  ///
  /// In en, this message translates to:
  /// **'Less than'**
  String get autoLessThan;

  /// No description provided for @autoEquals.
  ///
  /// In en, this message translates to:
  /// **'Equals'**
  String get autoEquals;

  /// No description provided for @autoOperator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get autoOperator;

  /// No description provided for @autoValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get autoValue;

  /// No description provided for @autoAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get autoAction;

  /// No description provided for @autoSendNotification.
  ///
  /// In en, this message translates to:
  /// **'Send notification'**
  String get autoSendNotification;

  /// No description provided for @autoCreateProcurementRequest.
  ///
  /// In en, this message translates to:
  /// **'Create procurement request'**
  String get autoCreateProcurementRequest;

  /// No description provided for @autoGenerateTask.
  ///
  /// In en, this message translates to:
  /// **'Generate task'**
  String get autoGenerateTask;

  /// No description provided for @autoActionType.
  ///
  /// In en, this message translates to:
  /// **'Action type'**
  String get autoActionType;

  /// No description provided for @autoExecutionLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Execution log'**
  String get autoExecutionLogTitle;

  /// No description provided for @autoAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Automation audit'**
  String get autoAuditTitle;

  /// No description provided for @soSchoolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Schools'**
  String get soSchoolsTitle;

  /// No description provided for @soSchoolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Institutions on this platform'**
  String get soSchoolsSubtitle;

  /// No description provided for @soCreateSchool.
  ///
  /// In en, this message translates to:
  /// **'Create school'**
  String get soCreateSchool;

  /// No description provided for @soActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get soActive;

  /// No description provided for @soSuspendSchool.
  ///
  /// In en, this message translates to:
  /// **'Suspend school'**
  String get soSuspendSchool;

  /// No description provided for @soActivateSchool.
  ///
  /// In en, this message translates to:
  /// **'Activate school'**
  String get soActivateSchool;

  /// No description provided for @soDeleteSchool.
  ///
  /// In en, this message translates to:
  /// **'Delete school'**
  String get soDeleteSchool;

  /// No description provided for @soSuspendSchoolConfirm.
  ///
  /// In en, this message translates to:
  /// **'Suspend {name}? Staff and parents will not be able to sign in to this school until it is activated again.'**
  String soSuspendSchoolConfirm(String name);

  /// No description provided for @soDeleteSchoolConfirm.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete {name}? Schools with no students can be removed immediately. This cannot be undone.'**
  String soDeleteSchoolConfirm(String name);

  /// No description provided for @soDeleteSchoolForceTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete school and all data'**
  String get soDeleteSchoolForceTitle;

  /// No description provided for @soDeleteSchoolForceConfirm.
  ///
  /// In en, this message translates to:
  /// **'This school has students or operational records. Deleting {name} will permanently remove all students, fees, attendance, and other data for this school.'**
  String soDeleteSchoolForceConfirm(String name);

  /// No description provided for @soDeleteSchoolTypeName.
  ///
  /// In en, this message translates to:
  /// **'Type the school name to confirm'**
  String get soDeleteSchoolTypeName;

  /// No description provided for @soSchoolSuspended.
  ///
  /// In en, this message translates to:
  /// **'School suspended'**
  String get soSchoolSuspended;

  /// No description provided for @soSchoolActivated.
  ///
  /// In en, this message translates to:
  /// **'School activated'**
  String get soSchoolActivated;

  /// No description provided for @soSchoolDeleted.
  ///
  /// In en, this message translates to:
  /// **'School deleted'**
  String get soSchoolDeleted;

  /// No description provided for @soSchoolLifecycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Platform access'**
  String get soSchoolLifecycleTitle;

  /// No description provided for @soSchoolLifecycleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Suspend to block sign-in, or delete schools removed from the platform'**
  String get soSchoolLifecycleSubtitle;

  /// No description provided for @soSchoolControlPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'School control panel'**
  String get soSchoolControlPanelTitle;

  /// No description provided for @soSchoolControlPanelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Kimara platform administers this school — profile, administrator, modules, and access'**
  String get soSchoolControlPanelSubtitle;

  /// No description provided for @soOpenSchoolWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Open school workspace'**
  String get soOpenSchoolWorkspace;

  /// No description provided for @soSchoolAdministratorTitle.
  ///
  /// In en, this message translates to:
  /// **'School administrator'**
  String get soSchoolAdministratorTitle;

  /// No description provided for @soSchoolAdministratorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Primary admin login for day-to-day school operations'**
  String get soSchoolAdministratorSubtitle;

  /// No description provided for @soNoSchoolAdministrator.
  ///
  /// In en, this message translates to:
  /// **'No administrator assigned to this school yet.'**
  String get soNoSchoolAdministrator;

  /// No description provided for @soCreateSchoolAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Assign administrator'**
  String get soCreateSchoolAdministrator;

  /// No description provided for @soResetAdminPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get soResetAdminPassword;

  /// No description provided for @soAdminPasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Temporary password issued — share it securely with the administrator.'**
  String get soAdminPasswordReset;

  /// No description provided for @soAdminFullName.
  ///
  /// In en, this message translates to:
  /// **'Administrator full name'**
  String get soAdminFullName;

  /// No description provided for @soAdminEmail.
  ///
  /// In en, this message translates to:
  /// **'Administrator email'**
  String get soAdminEmail;

  /// No description provided for @soAdminAssigned.
  ///
  /// In en, this message translates to:
  /// **'School administrator assigned'**
  String get soAdminAssigned;

  /// No description provided for @soControlProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile & logo'**
  String get soControlProfile;

  /// No description provided for @soControlProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name, contact details, and school logo'**
  String get soControlProfileSubtitle;

  /// No description provided for @soControlStructure.
  ///
  /// In en, this message translates to:
  /// **'Academic structure'**
  String get soControlStructure;

  /// No description provided for @soControlStructureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Levels, bands, and operational modules'**
  String get soControlStructureSubtitle;

  /// No description provided for @soControlStaffAccounts.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts'**
  String get soControlStaffAccounts;

  /// No description provided for @soControlStaffAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create and manage school staff logins'**
  String get soControlStaffAccountsSubtitle;

  /// No description provided for @soControlSchoolAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin console'**
  String get soControlSchoolAdmin;

  /// No description provided for @soControlSchoolAdminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Monitoring, governance, and oversight'**
  String get soControlSchoolAdminSubtitle;

  /// No description provided for @soControlOverview.
  ///
  /// In en, this message translates to:
  /// **'Configuration overview'**
  String get soControlOverview;

  /// No description provided for @soControlOverviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Modules, classes, and school details'**
  String get soControlOverviewSubtitle;

  /// No description provided for @soSchoolCreated.
  ///
  /// In en, this message translates to:
  /// **'School created'**
  String get soSchoolCreated;

  /// No description provided for @soCreateSchoolSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register a school on the platform with its own name, logo, and academic structure'**
  String get soCreateSchoolSubtitle;

  /// No description provided for @soCouldNotLoadStructureTypes.
  ///
  /// In en, this message translates to:
  /// **'Could not load structure types'**
  String get soCouldNotLoadStructureTypes;

  /// No description provided for @soSchoolDetails.
  ///
  /// In en, this message translates to:
  /// **'School details'**
  String get soSchoolDetails;

  /// No description provided for @soSchoolName.
  ///
  /// In en, this message translates to:
  /// **'School name'**
  String get soSchoolName;

  /// No description provided for @soSchoolNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Green Valley Academy'**
  String get soSchoolNameHint;

  /// No description provided for @soSchoolNameRequired.
  ///
  /// In en, this message translates to:
  /// **'School name is required'**
  String get soSchoolNameRequired;

  /// No description provided for @soStructureType.
  ///
  /// In en, this message translates to:
  /// **'Structure type'**
  String get soStructureType;

  /// No description provided for @soType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get soType;

  /// No description provided for @soChooseStructureType.
  ///
  /// In en, this message translates to:
  /// **'Choose a structure type'**
  String get soChooseStructureType;

  /// No description provided for @soTemplatePreview.
  ///
  /// In en, this message translates to:
  /// **'Template preview'**
  String get soTemplatePreview;

  /// No description provided for @soTemplatePreviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Classes generated for this structure'**
  String get soTemplatePreviewSubtitle;

  /// No description provided for @soNoPreviewClasses.
  ///
  /// In en, this message translates to:
  /// **'No preview classes for this template.'**
  String get soNoPreviewClasses;

  /// No description provided for @soCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get soCreating;

  /// No description provided for @soSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get soSchool;

  /// No description provided for @soSchoolSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configuration and modules'**
  String get soSchoolSubtitle;

  /// No description provided for @soStructureSetup.
  ///
  /// In en, this message translates to:
  /// **'Structure setup'**
  String get soStructureSetup;

  /// No description provided for @soCouldNotLoadSchool.
  ///
  /// In en, this message translates to:
  /// **'Could not load school'**
  String get soCouldNotLoadSchool;

  /// No description provided for @soStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get soStatus;

  /// No description provided for @soLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get soLocation;

  /// No description provided for @soPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get soPhone;

  /// No description provided for @soRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get soRegistration;

  /// No description provided for @soStructureModules.
  ///
  /// In en, this message translates to:
  /// **'Structure modules'**
  String get soStructureModules;

  /// No description provided for @soStructureModulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Operational modules enabled for this school'**
  String get soStructureModulesSubtitle;

  /// No description provided for @soLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get soLibrary;

  /// No description provided for @soSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get soSecurity;

  /// No description provided for @soErpModules.
  ///
  /// In en, this message translates to:
  /// **'ERP modules'**
  String get soErpModules;

  /// No description provided for @soClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get soClasses;

  /// No description provided for @soAcademicLevels.
  ///
  /// In en, this message translates to:
  /// **'{count} academic levels'**
  String soAcademicLevels(String count);

  /// No description provided for @soStructureUpdated.
  ///
  /// In en, this message translates to:
  /// **'Structure updated'**
  String get soStructureUpdated;

  /// No description provided for @soStructureSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable operational modules for this school'**
  String get soStructureSetupSubtitle;

  /// No description provided for @soCouldNotLoadSchoolStructure.
  ///
  /// In en, this message translates to:
  /// **'Could not load school structure'**
  String get soCouldNotLoadSchoolStructure;

  /// No description provided for @soBoardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hostel and boarding workflows'**
  String get soBoardingSubtitle;

  /// No description provided for @soTransportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bus routes and transport fees'**
  String get soTransportSubtitle;

  /// No description provided for @soHealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic and nurse workflows'**
  String get soHealthSubtitle;

  /// No description provided for @soDisciplineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline officer and incidents'**
  String get soDisciplineSubtitle;

  /// No description provided for @soLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Library circulation module'**
  String get soLibrarySubtitle;

  /// No description provided for @soSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gate and visitor management'**
  String get soSecuritySubtitle;

  /// No description provided for @soSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get soSaving;

  /// No description provided for @soSaveStructure.
  ///
  /// In en, this message translates to:
  /// **'Save structure'**
  String get soSaveStructure;

  /// No description provided for @hrdCouldNotReadImage.
  ///
  /// In en, this message translates to:
  /// **'Could not read image. Try another file.'**
  String get hrdCouldNotReadImage;

  /// No description provided for @hrdPassportPhotoSizeLimit.
  ///
  /// In en, this message translates to:
  /// **'Passport photo must be 2 MB or smaller.'**
  String get hrdPassportPhotoSizeLimit;

  /// No description provided for @hrdPassportPhotoUploaded.
  ///
  /// In en, this message translates to:
  /// **'Passport photo uploaded'**
  String get hrdPassportPhotoUploaded;

  /// No description provided for @hrdUploadAcademicCertificate.
  ///
  /// In en, this message translates to:
  /// **'Upload academic certificate'**
  String get hrdUploadAcademicCertificate;

  /// No description provided for @hrdCertificateTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate title'**
  String get hrdCertificateTitle;

  /// No description provided for @hrdCertificateTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bachelor of Education'**
  String get hrdCertificateTitleHint;

  /// No description provided for @hrdCertificateType.
  ///
  /// In en, this message translates to:
  /// **'Certificate type'**
  String get hrdCertificateType;

  /// No description provided for @hrdCertTypeDegree.
  ///
  /// In en, this message translates to:
  /// **'Degree'**
  String get hrdCertTypeDegree;

  /// No description provided for @hrdCertTypeDiploma.
  ///
  /// In en, this message translates to:
  /// **'Diploma'**
  String get hrdCertTypeDiploma;

  /// No description provided for @hrdCertTypeMasters.
  ///
  /// In en, this message translates to:
  /// **'Masters'**
  String get hrdCertTypeMasters;

  /// No description provided for @hrdCertTypePgde.
  ///
  /// In en, this message translates to:
  /// **'PGDE / teaching diploma'**
  String get hrdCertTypePgde;

  /// No description provided for @hrdCertTypeProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional qualification'**
  String get hrdCertTypeProfessional;

  /// No description provided for @hrdCertTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get hrdCertTypeOther;

  /// No description provided for @hrdChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get hrdChooseFile;

  /// No description provided for @hrdCertificateSizeLimit.
  ///
  /// In en, this message translates to:
  /// **'Certificate file must be 5 MB or smaller.'**
  String get hrdCertificateSizeLimit;

  /// No description provided for @hrdCertificateUploaded.
  ///
  /// In en, this message translates to:
  /// **'Certificate uploaded'**
  String get hrdCertificateUploaded;

  /// No description provided for @hrdCouldNotReadFile.
  ///
  /// In en, this message translates to:
  /// **'Could not read file. Try another file.'**
  String get hrdCouldNotReadFile;

  /// No description provided for @hrdContractSizeLimit.
  ///
  /// In en, this message translates to:
  /// **'Contract file must be 10 MB or smaller.'**
  String get hrdContractSizeLimit;

  /// No description provided for @hrdContractUploaded.
  ///
  /// In en, this message translates to:
  /// **'Employment contract uploaded'**
  String get hrdContractUploaded;

  /// No description provided for @hrdNoFileAttached.
  ///
  /// In en, this message translates to:
  /// **'No file attached.'**
  String get hrdNoFileAttached;

  /// No description provided for @hrdDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get hrdDownload;

  /// No description provided for @hrdPassportPhoto.
  ///
  /// In en, this message translates to:
  /// **'Passport photo'**
  String get hrdPassportPhoto;

  /// No description provided for @hrdAcademicCertificates.
  ///
  /// In en, this message translates to:
  /// **'Academic certificates'**
  String get hrdAcademicCertificates;

  /// No description provided for @hrdEmploymentContract.
  ///
  /// In en, this message translates to:
  /// **'Employment contract'**
  String get hrdEmploymentContract;

  /// No description provided for @hrdPhotosDocuments.
  ///
  /// In en, this message translates to:
  /// **'Photos & documents'**
  String get hrdPhotosDocuments;

  /// No description provided for @hrdPassportPhotoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Passport-size photo for the employee profile'**
  String get hrdPassportPhotoSubtitle;

  /// No description provided for @hrdAcademicCertificatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Degrees, diplomas, and teaching qualifications'**
  String get hrdAcademicCertificatesSubtitle;

  /// No description provided for @hrdEmploymentContractSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Signed contract or appointment letter'**
  String get hrdEmploymentContractSubtitle;

  /// No description provided for @hrdPhotosDocumentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Passport photo, academic credentials, and employment contract'**
  String get hrdPhotosDocumentsSubtitle;

  /// No description provided for @hrdPassportSizePhoto.
  ///
  /// In en, this message translates to:
  /// **'Passport-size photo'**
  String get hrdPassportSizePhoto;

  /// No description provided for @hrdPassportGuidance.
  ///
  /// In en, this message translates to:
  /// **'Standard passport photo (JPEG/PNG, max 2 MB). Shown on the employee profile.'**
  String get hrdPassportGuidance;

  /// No description provided for @hrdUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get hrdUploaded;

  /// No description provided for @hrdUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload photo'**
  String get hrdUploadPhoto;

  /// No description provided for @hrdReplacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get hrdReplacePhoto;

  /// No description provided for @hrdAddCertificate.
  ///
  /// In en, this message translates to:
  /// **'Add certificate'**
  String get hrdAddCertificate;

  /// No description provided for @hrdNoCertificatesYet.
  ///
  /// In en, this message translates to:
  /// **'No certificates uploaded yet.'**
  String get hrdNoCertificatesYet;

  /// No description provided for @hrdCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get hrdCertificate;

  /// No description provided for @hrdView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get hrdView;

  /// No description provided for @hrdUploadContract.
  ///
  /// In en, this message translates to:
  /// **'Upload contract'**
  String get hrdUploadContract;

  /// No description provided for @hrdReplaceContract.
  ///
  /// In en, this message translates to:
  /// **'Replace contract'**
  String get hrdReplaceContract;

  /// No description provided for @hrdNoContractYet.
  ///
  /// In en, this message translates to:
  /// **'No contract uploaded yet.'**
  String get hrdNoContractYet;

  /// No description provided for @hrePassportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Uploaded when you create the employee'**
  String get hrePassportSubtitle;

  /// No description provided for @hrePassportGuidance.
  ///
  /// In en, this message translates to:
  /// **'JPEG/PNG, max 2 MB. Shown on the employee profile after enrollment.'**
  String get hrePassportGuidance;

  /// No description provided for @hrePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get hrePreview;

  /// No description provided for @hreRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get hreRemove;

  /// No description provided for @hreAddAcademicCertificate.
  ///
  /// In en, this message translates to:
  /// **'Add academic certificate'**
  String get hreAddAcademicCertificate;

  /// No description provided for @hreCertificatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Degrees, diplomas, and teaching qualifications — uploaded when you create the employee'**
  String get hreCertificatesSubtitle;

  /// No description provided for @hreNoCertificatesAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No certificates added yet.'**
  String get hreNoCertificatesAddedYet;

  /// No description provided for @hreContractSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Signed contract or appointment letter — uploaded when you create the employee'**
  String get hreContractSubtitle;

  /// No description provided for @hreContractGuidance.
  ///
  /// In en, this message translates to:
  /// **'PDF or image scan, max 10 MB.'**
  String get hreContractGuidance;

  /// No description provided for @hrecPdfContentMissing.
  ///
  /// In en, this message translates to:
  /// **'PDF content missing'**
  String get hrecPdfContentMissing;

  /// No description provided for @hrecEnrollmentPdfDefaultName.
  ///
  /// In en, this message translates to:
  /// **'enrollment.pdf'**
  String get hrecEnrollmentPdfDefaultName;

  /// No description provided for @hrecDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {fileName}'**
  String hrecDownloaded(String fileName);

  /// No description provided for @hrecEnrollmentConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Enrollment confirmation'**
  String get hrecEnrollmentConfirmationTitle;

  /// No description provided for @hrecPreviewPdf.
  ///
  /// In en, this message translates to:
  /// **'Preview PDF'**
  String get hrecPreviewPdf;

  /// No description provided for @hrecDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get hrecDownloadPdf;

  /// No description provided for @hrecDelloSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get hrecDelloSchool;

  /// No description provided for @hrecEmployeeEnrollmentConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Employee Enrollment Confirmation'**
  String get hrecEmployeeEnrollmentConfirmation;

  /// No description provided for @hrecEmployeeNumber.
  ///
  /// In en, this message translates to:
  /// **'Employee no. {number}'**
  String hrecEmployeeNumber(String number);

  /// No description provided for @hrecEmploymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Employment details'**
  String get hrecEmploymentDetails;

  /// No description provided for @hrecPersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get hrecPersonalInformation;

  /// No description provided for @hrecContactAddress.
  ///
  /// In en, this message translates to:
  /// **'Contact & address'**
  String get hrecContactAddress;

  /// No description provided for @hrecPayrollStatutory.
  ///
  /// In en, this message translates to:
  /// **'Payroll & statutory'**
  String get hrecPayrollStatutory;

  /// No description provided for @hrecAcademicQualifications.
  ///
  /// In en, this message translates to:
  /// **'Academic & qualifications'**
  String get hrecAcademicQualifications;

  /// No description provided for @hrecSubjectsQualified.
  ///
  /// In en, this message translates to:
  /// **'Subjects qualified'**
  String get hrecSubjectsQualified;

  /// No description provided for @hrecClassesTaught.
  ///
  /// In en, this message translates to:
  /// **'Classes taught'**
  String get hrecClassesTaught;

  /// No description provided for @hrecYearsOfExperience.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get hrecYearsOfExperience;

  /// No description provided for @hrecMedicalAttendance.
  ///
  /// In en, this message translates to:
  /// **'Medical & attendance'**
  String get hrecMedicalAttendance;

  /// No description provided for @hrecDocumentsSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Documents submitted'**
  String get hrecDocumentsSubmitted;

  /// No description provided for @hrecNoDocumentsYet.
  ///
  /// In en, this message translates to:
  /// **'No documents on file yet.'**
  String get hrecNoDocumentsYet;

  /// No description provided for @hrecOnboardingWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Onboarding workflow'**
  String get hrecOnboardingWorkflow;

  /// No description provided for @hrecHrRecordCreated.
  ///
  /// In en, this message translates to:
  /// **'HR record created'**
  String get hrecHrRecordCreated;

  /// No description provided for @hrecCreated.
  ///
  /// In en, this message translates to:
  /// **'CREATED'**
  String get hrecCreated;

  /// No description provided for @hrecSubmitted.
  ///
  /// In en, this message translates to:
  /// **'SUBMITTED'**
  String get hrecSubmitted;

  /// No description provided for @hrecPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get hrecPending;

  /// No description provided for @hrecSystemAccount.
  ///
  /// In en, this message translates to:
  /// **'System account'**
  String get hrecSystemAccount;

  /// No description provided for @hrecPayrollSetup.
  ///
  /// In en, this message translates to:
  /// **'Payroll setup'**
  String get hrecPayrollSetup;

  /// No description provided for @hrecReady.
  ///
  /// In en, this message translates to:
  /// **'READY'**
  String get hrecReady;

  /// No description provided for @hrecTeachingQualifications.
  ///
  /// In en, this message translates to:
  /// **'Teaching qualifications'**
  String get hrecTeachingQualifications;

  /// No description provided for @hrecRecorded.
  ///
  /// In en, this message translates to:
  /// **'RECORDED'**
  String get hrecRecorded;

  /// No description provided for @hrecOfficialCopy.
  ///
  /// In en, this message translates to:
  /// **'Official copy'**
  String get hrecOfficialCopy;

  /// No description provided for @hrecOfficialCopySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download or preview the printable enrollment confirmation (PDF)'**
  String get hrecOfficialCopySubtitle;

  /// No description provided for @hrecOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'Open PDF'**
  String get hrecOpenPdf;

  /// No description provided for @hrecViewEmployeeRecord.
  ///
  /// In en, this message translates to:
  /// **'View employee record'**
  String get hrecViewEmployeeRecord;

  /// No description provided for @hrecOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get hrecOnLeave;

  /// No description provided for @hrecSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get hrecSuspended;

  /// No description provided for @hrecTerminated.
  ///
  /// In en, this message translates to:
  /// **'Terminated'**
  String get hrecTerminated;

  /// No description provided for @hrecTeachingStaff.
  ///
  /// In en, this message translates to:
  /// **'Teaching staff'**
  String get hrecTeachingStaff;

  /// No description provided for @hrecNonTeachingStaff.
  ///
  /// In en, this message translates to:
  /// **'Non-teaching staff'**
  String get hrecNonTeachingStaff;

  /// No description provided for @hrecPermanent.
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get hrecPermanent;

  /// No description provided for @hrecContract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get hrecContract;

  /// No description provided for @hrecPartTime.
  ///
  /// In en, this message translates to:
  /// **'Part-time'**
  String get hrecPartTime;

  /// No description provided for @hrecIntern.
  ///
  /// In en, this message translates to:
  /// **'Intern'**
  String get hrecIntern;

  /// No description provided for @hrecDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get hrecDocument;

  /// No description provided for @seEditStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit student'**
  String get seEditStudentTitle;

  /// No description provided for @seSelectClassError.
  ///
  /// In en, this message translates to:
  /// **'Select a class for the student'**
  String get seSelectClassError;

  /// No description provided for @seSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get seSessionExpired;

  /// No description provided for @seStudentProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Student profile updated'**
  String get seStudentProfileUpdated;

  /// No description provided for @seUpdateLearnerProfile.
  ///
  /// In en, this message translates to:
  /// **'Update learner profile — {name}'**
  String seUpdateLearnerProfile(String name);

  /// No description provided for @seDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get seDismiss;

  /// No description provided for @seAdmissionDetails.
  ///
  /// In en, this message translates to:
  /// **'Admission details'**
  String get seAdmissionDetails;

  /// No description provided for @seAdmissionNumber.
  ///
  /// In en, this message translates to:
  /// **'Admission number'**
  String get seAdmissionNumber;

  /// No description provided for @seAcademicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get seAcademicYear;

  /// No description provided for @seClassLabel.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get seClassLabel;

  /// No description provided for @seStudentType.
  ///
  /// In en, this message translates to:
  /// **'Student type'**
  String get seStudentType;

  /// No description provided for @seStudentStatus.
  ///
  /// In en, this message translates to:
  /// **'Student status'**
  String get seStudentStatus;

  /// No description provided for @seStudentDetails.
  ///
  /// In en, this message translates to:
  /// **'Student details'**
  String get seStudentDetails;

  /// No description provided for @seFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get seFirstName;

  /// No description provided for @seMiddleNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Middle name (optional)'**
  String get seMiddleNameOptional;

  /// No description provided for @seLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get seLastName;

  /// No description provided for @seReligion.
  ///
  /// In en, this message translates to:
  /// **'Religion'**
  String get seReligion;

  /// No description provided for @sePreviousSchoolOptional.
  ///
  /// In en, this message translates to:
  /// **'Previous school (optional)'**
  String get sePreviousSchoolOptional;

  /// No description provided for @seParentsGuardian.
  ///
  /// In en, this message translates to:
  /// **'Parents / guardian'**
  String get seParentsGuardian;

  /// No description provided for @seFatherFirstName.
  ///
  /// In en, this message translates to:
  /// **'Father first name'**
  String get seFatherFirstName;

  /// No description provided for @seFatherLastName.
  ///
  /// In en, this message translates to:
  /// **'Father last name'**
  String get seFatherLastName;

  /// No description provided for @seFatherPhone.
  ///
  /// In en, this message translates to:
  /// **'Father phone'**
  String get seFatherPhone;

  /// No description provided for @seFatherEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Father email (optional)'**
  String get seFatherEmailOptional;

  /// No description provided for @seMotherFirstName.
  ///
  /// In en, this message translates to:
  /// **'Mother first name'**
  String get seMotherFirstName;

  /// No description provided for @seMotherLastName.
  ///
  /// In en, this message translates to:
  /// **'Mother last name'**
  String get seMotherLastName;

  /// No description provided for @seMotherPhone.
  ///
  /// In en, this message translates to:
  /// **'Mother phone'**
  String get seMotherPhone;

  /// No description provided for @seGuardianFirstNameIfDifferent.
  ///
  /// In en, this message translates to:
  /// **'Guardian first name (if different)'**
  String get seGuardianFirstNameIfDifferent;

  /// No description provided for @seGuardianLastName.
  ///
  /// In en, this message translates to:
  /// **'Guardian last name'**
  String get seGuardianLastName;

  /// No description provided for @seGuardianPhone.
  ///
  /// In en, this message translates to:
  /// **'Guardian phone'**
  String get seGuardianPhone;

  /// No description provided for @seGuardianRelation.
  ///
  /// In en, this message translates to:
  /// **'Guardian relation'**
  String get seGuardianRelation;

  /// No description provided for @seHealthTransport.
  ///
  /// In en, this message translates to:
  /// **'Health & transport'**
  String get seHealthTransport;

  /// No description provided for @seHealthNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Health notes (optional)'**
  String get seHealthNotesOptional;

  /// No description provided for @seRequiresSchoolTransport.
  ///
  /// In en, this message translates to:
  /// **'Requires school transport'**
  String get seRequiresSchoolTransport;

  /// No description provided for @seRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get seRoute;

  /// No description provided for @sePickupPoint.
  ///
  /// In en, this message translates to:
  /// **'Pickup point'**
  String get sePickupPoint;

  /// No description provided for @seSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get seSaveChanges;

  /// No description provided for @sdocFileSizeLimit.
  ///
  /// In en, this message translates to:
  /// **'File must be 5 MB or smaller.'**
  String get sdocFileSizeLimit;

  /// No description provided for @sdocLabelUploaded.
  ///
  /// In en, this message translates to:
  /// **'{label} uploaded'**
  String sdocLabelUploaded(String label);

  /// No description provided for @sdocDocumentUploaded.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded'**
  String get sdocDocumentUploaded;

  /// No description provided for @sdocDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get sdocDocumentsTitle;

  /// No description provided for @sdocDocumentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Passport photo and admission certificates'**
  String get sdocDocumentsSubtitle;

  /// No description provided for @sdocPassportShownAfterUpload.
  ///
  /// In en, this message translates to:
  /// **'Shown on the student profile after upload.'**
  String get sdocPassportShownAfterUpload;

  /// No description provided for @sdocAdmissionDocuments.
  ///
  /// In en, this message translates to:
  /// **'Admission documents'**
  String get sdocAdmissionDocuments;

  /// No description provided for @sdocBirthCertificate.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate'**
  String get sdocBirthCertificate;

  /// No description provided for @sdocTransferLetter.
  ///
  /// In en, this message translates to:
  /// **'Transfer letter / leaving certificate'**
  String get sdocTransferLetter;

  /// No description provided for @sdocMedicalReport.
  ///
  /// In en, this message translates to:
  /// **'Medical report'**
  String get sdocMedicalReport;

  /// No description provided for @sdocClinicCard.
  ///
  /// In en, this message translates to:
  /// **'Clinic card'**
  String get sdocClinicCard;

  /// No description provided for @sdocFatherPassportNida.
  ///
  /// In en, this message translates to:
  /// **'Father passport / NIDA'**
  String get sdocFatherPassportNida;

  /// No description provided for @sdocMotherPassportNida.
  ///
  /// In en, this message translates to:
  /// **'Mother passport / NIDA'**
  String get sdocMotherPassportNida;

  /// No description provided for @sdocGuardianPassportNida.
  ///
  /// In en, this message translates to:
  /// **'Guardian passport / NIDA'**
  String get sdocGuardianPassportNida;

  /// No description provided for @sdocNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'Not uploaded'**
  String get sdocNotUploaded;

  /// No description provided for @sdocUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get sdocUpload;

  /// No description provided for @sdocReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get sdocReplace;

  /// No description provided for @sadBirthCertificateSizeLimit.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate must be 5 MB or smaller.'**
  String get sadBirthCertificateSizeLimit;

  /// No description provided for @sadStudentDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Student documents'**
  String get sadStudentDocumentsTitle;

  /// No description provided for @sadStudentDocumentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Passport-size photo and birth certificate are required; clinic card is optional if available'**
  String get sadStudentDocumentsSubtitle;

  /// No description provided for @sadPassportSizePhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'Passport-size photo *'**
  String get sadPassportSizePhotoRequired;

  /// No description provided for @sadJpegPng2mb.
  ///
  /// In en, this message translates to:
  /// **'JPEG/PNG, max 2 MB'**
  String get sadJpegPng2mb;

  /// No description provided for @sadUploadPassportPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload passport photo'**
  String get sadUploadPassportPhoto;

  /// No description provided for @sadBirthCertificateRequired.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate *'**
  String get sadBirthCertificateRequired;

  /// No description provided for @sadBirthCertificateHint.
  ///
  /// In en, this message translates to:
  /// **'Scanned copy or photo of RITA birth certificate — PDF or image, max 5 MB'**
  String get sadBirthCertificateHint;

  /// No description provided for @sadClinicCardOptional.
  ///
  /// In en, this message translates to:
  /// **'Clinic card (if available)'**
  String get sadClinicCardOptional;

  /// No description provided for @sadClinicCardHint.
  ///
  /// In en, this message translates to:
  /// **'School or health clinic card — PDF or image, max 5 MB'**
  String get sadClinicCardHint;

  /// No description provided for @sadPassportPhotoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Required — uploaded when you admit the student'**
  String get sadPassportPhotoSubtitle;

  /// No description provided for @sadParentGuardianPassportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent / guardian passports'**
  String get sadParentGuardianPassportsTitle;

  /// No description provided for @sadParentGuardianPassportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — upload passport or NIDA scan when provided'**
  String get sadParentGuardianPassportsSubtitle;

  /// No description provided for @sadPassportNidaHint.
  ///
  /// In en, this message translates to:
  /// **'Passport photo page or NIDA card scan'**
  String get sadPassportNidaHint;

  /// No description provided for @sadTransferDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer documents'**
  String get sadTransferDocumentsTitle;

  /// No description provided for @sadTransferDocumentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Required for students transferring from another school'**
  String get sadTransferDocumentsSubtitle;

  /// No description provided for @sadTransferLetterRequired.
  ///
  /// In en, this message translates to:
  /// **'Transfer letter / leaving certificate *'**
  String get sadTransferLetterRequired;

  /// No description provided for @sadTransferLetterHint.
  ///
  /// In en, this message translates to:
  /// **'Official letter from the previous school'**
  String get sadTransferLetterHint;

  /// No description provided for @sadMedicalReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — recent clinic or school medical examination'**
  String get sadMedicalReportSubtitle;

  /// No description provided for @sadPdfOrImage5mb.
  ///
  /// In en, this message translates to:
  /// **'PDF or image, max 5 MB'**
  String get sadPdfOrImage5mb;

  /// No description provided for @hrxPayrollTitle.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get hrxPayrollTitle;

  /// No description provided for @hrxPayrollSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Salary processing runs'**
  String get hrxPayrollSubtitle;

  /// No description provided for @hrxProcessPayroll.
  ///
  /// In en, this message translates to:
  /// **'Process payroll'**
  String get hrxProcessPayroll;

  /// No description provided for @hrxCouldNotLoadPayroll.
  ///
  /// In en, this message translates to:
  /// **'Could not load payroll'**
  String get hrxCouldNotLoadPayroll;

  /// No description provided for @hrxNoPayrollRuns.
  ///
  /// In en, this message translates to:
  /// **'No payroll runs'**
  String get hrxNoPayrollRuns;

  /// No description provided for @hrxProcessPayrollForCurrentPeriod.
  ///
  /// In en, this message translates to:
  /// **'Process payroll for the current period.'**
  String get hrxProcessPayrollForCurrentPeriod;

  /// No description provided for @hrxPayrollRun.
  ///
  /// In en, this message translates to:
  /// **'Payroll run'**
  String get hrxPayrollRun;

  /// No description provided for @hrxPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period label'**
  String get hrxPeriodLabel;

  /// No description provided for @hrxPeriodLabelHint.
  ///
  /// In en, this message translates to:
  /// **'2026-06'**
  String get hrxPeriodLabelHint;

  /// No description provided for @hrxProcess.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get hrxProcess;

  /// No description provided for @hrxPayrollRunCreated.
  ///
  /// In en, this message translates to:
  /// **'Payroll run created'**
  String get hrxPayrollRunCreated;

  /// No description provided for @hrxPayslipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payslips'**
  String get hrxPayslipsTitle;

  /// No description provided for @hrxCouldNotLoadPayslips.
  ///
  /// In en, this message translates to:
  /// **'Could not load payslips'**
  String get hrxCouldNotLoadPayslips;

  /// No description provided for @hrxNoPayslips.
  ///
  /// In en, this message translates to:
  /// **'No payslips'**
  String get hrxNoPayslips;

  /// No description provided for @hrqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'HR-managed subjects and credentials'**
  String get hrqSubtitle;

  /// No description provided for @hrqQualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get hrqQualification;

  /// No description provided for @hrqMajorSubject.
  ///
  /// In en, this message translates to:
  /// **'Major subject'**
  String get hrqMajorSubject;

  /// No description provided for @hrqLicense.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get hrqLicense;

  /// No description provided for @hrqExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get hrqExperience;

  /// No description provided for @hrqYears.
  ///
  /// In en, this message translates to:
  /// **'{count} years'**
  String hrqYears(String count);

  /// No description provided for @hrqQualifiedSubjects.
  ///
  /// In en, this message translates to:
  /// **'Qualified subjects'**
  String get hrqQualifiedSubjects;

  /// No description provided for @hrqNoQualifiedSubjects.
  ///
  /// In en, this message translates to:
  /// **'No qualified subjects recorded'**
  String get hrqNoQualifiedSubjects;

  /// No description provided for @hrqAddQualifiedSubject.
  ///
  /// In en, this message translates to:
  /// **'Add qualified subject'**
  String get hrqAddQualifiedSubject;

  /// No description provided for @hrqSubjectName.
  ///
  /// In en, this message translates to:
  /// **'Subject name'**
  String get hrqSubjectName;

  /// No description provided for @hrqAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get hrqAdd;

  /// No description provided for @hrdashHumanResources.
  ///
  /// In en, this message translates to:
  /// **'Human resources'**
  String get hrdashHumanResources;

  /// No description provided for @hrdashLoadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading HR overview…'**
  String get hrdashLoadingOverview;

  /// No description provided for @hrdashCouldNotLoadDashboard.
  ///
  /// In en, this message translates to:
  /// **'Could not load dashboard'**
  String get hrdashCouldNotLoadDashboard;

  /// No description provided for @hrdashWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String hrdashWelcome(String name);

  /// No description provided for @hrdashWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Manage employee records, payroll runs, leave approvals, and daily attendance.'**
  String get hrdashWelcomeMessage;

  /// No description provided for @hrdashWorkforceOverview.
  ///
  /// In en, this message translates to:
  /// **'Workforce overview'**
  String get hrdashWorkforceOverview;

  /// No description provided for @hrdashTotalEmployees.
  ///
  /// In en, this message translates to:
  /// **'Total employees'**
  String get hrdashTotalEmployees;

  /// No description provided for @hrdashOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get hrdashOnLeave;

  /// No description provided for @hrdashPendingLeave.
  ///
  /// In en, this message translates to:
  /// **'Pending leave'**
  String get hrdashPendingLeave;

  /// No description provided for @hrdashContractsExpiring.
  ///
  /// In en, this message translates to:
  /// **'Contracts expiring'**
  String get hrdashContractsExpiring;

  /// No description provided for @hrdashToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get hrdashToday;

  /// No description provided for @hrdashAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'Attendance records'**
  String get hrdashAttendanceRecords;

  /// No description provided for @hrdashPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get hrdashPresent;

  /// No description provided for @hrdashLatestPayroll.
  ///
  /// In en, this message translates to:
  /// **'Latest payroll'**
  String get hrdashLatestPayroll;

  /// No description provided for @hrdashQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get hrdashQuickActions;

  /// No description provided for @hrdashReviewLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'Review leave requests'**
  String get hrdashReviewLeaveRequests;

  /// No description provided for @hrdashRecordAttendance.
  ///
  /// In en, this message translates to:
  /// **'Record attendance'**
  String get hrdashRecordAttendance;

  /// No description provided for @hrdashRunPayroll.
  ///
  /// In en, this message translates to:
  /// **'Run payroll'**
  String get hrdashRunPayroll;

  /// No description provided for @exmDefaultClassName.
  ///
  /// In en, this message translates to:
  /// **'Form 3 A'**
  String get exmDefaultClassName;

  /// No description provided for @exmDefaultStartDate.
  ///
  /// In en, this message translates to:
  /// **'2025-06-10'**
  String get exmDefaultStartDate;

  /// No description provided for @exmDefaultEndDate.
  ///
  /// In en, this message translates to:
  /// **'2025-06-14'**
  String get exmDefaultEndDate;

  /// No description provided for @exmDefaultTerm.
  ///
  /// In en, this message translates to:
  /// **'Term II'**
  String get exmDefaultTerm;

  /// No description provided for @exmFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String exmFailedWithError(String error);

  /// No description provided for @ttbDefaultClassName.
  ///
  /// In en, this message translates to:
  /// **'Form 3 A'**
  String get ttbDefaultClassName;

  /// No description provided for @ttbMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get ttbMonday;

  /// No description provided for @ttbTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get ttbTuesday;

  /// No description provided for @ttbWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get ttbWednesday;

  /// No description provided for @ttbThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get ttbThursday;

  /// No description provided for @ttbFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get ttbFriday;

  /// No description provided for @tsvChildTimetableTitle.
  ///
  /// In en, this message translates to:
  /// **'Child timetable'**
  String get tsvChildTimetableTitle;

  /// No description provided for @tsvMyTimetableTitle.
  ///
  /// In en, this message translates to:
  /// **'My timetable'**
  String get tsvMyTimetableTitle;

  /// No description provided for @tsvNoPublishedTimetableYet.
  ///
  /// In en, this message translates to:
  /// **'No published timetable yet.'**
  String get tsvNoPublishedTimetableYet;

  /// No description provided for @tsvPeriodShort.
  ///
  /// In en, this message translates to:
  /// **'P{period}'**
  String tsvPeriodShort(String period);

  /// No description provided for @slrLeaveReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave reports'**
  String get slrLeaveReportsTitle;

  /// No description provided for @slrLeaveReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export-ready summaries (JSON; PDF/Excel via server export service)'**
  String get slrLeaveReportsSubtitle;

  /// No description provided for @slrReportType.
  ///
  /// In en, this message translates to:
  /// **'Report type'**
  String get slrReportType;

  /// No description provided for @slrAllRequests.
  ///
  /// In en, this message translates to:
  /// **'All requests'**
  String get slrAllRequests;

  /// No description provided for @slrMedicalLeave.
  ///
  /// In en, this message translates to:
  /// **'Medical leave'**
  String get slrMedicalLeave;

  /// No description provided for @slrBoardingLeave.
  ///
  /// In en, this message translates to:
  /// **'Boarding leave'**
  String get slrBoardingLeave;

  /// No description provided for @slrRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get slrRejected;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @slrRecordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} records'**
  String slrRecordsCount(String count);

  /// No description provided for @slrApprovedRejectedPending.
  ///
  /// In en, this message translates to:
  /// **'Approved: {approved} · Rejected: {rejected} · Pending: {pending}'**
  String slrApprovedRejectedPending(
      String approved, String rejected, String pending);

  /// No description provided for @slrStudentStatus.
  ///
  /// In en, this message translates to:
  /// **'{student} — {status}'**
  String slrStudentStatus(String student, String status);

  /// No description provided for @sgpGatePassesTitle.
  ///
  /// In en, this message translates to:
  /// **'Gate passes'**
  String get sgpGatePassesTitle;

  /// No description provided for @sgpGatePassesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Active leave exits and returns'**
  String get sgpGatePassesSubtitle;

  /// No description provided for @sgpNoActiveGatePasses.
  ///
  /// In en, this message translates to:
  /// **'No active gate passes.'**
  String get sgpNoActiveGatePasses;

  /// No description provided for @sgpRecordGateExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Record gate exit'**
  String get sgpRecordGateExitTitle;

  /// No description provided for @sgpGuardianVerifiedName.
  ///
  /// In en, this message translates to:
  /// **'Guardian verified (name)'**
  String get sgpGuardianVerifiedName;

  /// No description provided for @sgpExitRecorded.
  ///
  /// In en, this message translates to:
  /// **'Exit recorded'**
  String get sgpExitRecorded;

  /// No description provided for @sgpConfirmExit.
  ///
  /// In en, this message translates to:
  /// **'Confirm exit'**
  String get sgpConfirmExit;

  /// No description provided for @leaveWorkflowStepsAppearAfterSubmission.
  ///
  /// In en, this message translates to:
  /// **'Workflow steps will appear after submission.'**
  String get leaveWorkflowStepsAppearAfterSubmission;

  /// No description provided for @opsServiceHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Service health'**
  String get opsServiceHealthTitle;

  /// No description provided for @opsServiceHealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'API liveness, readiness, and Prometheus metrics'**
  String get opsServiceHealthSubtitle;

  /// No description provided for @opsHealthCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Health check failed: {error}'**
  String opsHealthCheckFailed(String error);

  /// No description provided for @opsLiveness.
  ///
  /// In en, this message translates to:
  /// **'Liveness'**
  String get opsLiveness;

  /// No description provided for @opsReadinessAndDatabase.
  ///
  /// In en, this message translates to:
  /// **'Readiness and database'**
  String get opsReadinessAndDatabase;

  /// No description provided for @opsMysqlStatus.
  ///
  /// In en, this message translates to:
  /// **'MySQL: {status}'**
  String opsMysqlStatus(String status);

  /// No description provided for @opsPrometheusMetricsSample.
  ///
  /// In en, this message translates to:
  /// **'Prometheus metrics (sample)'**
  String get opsPrometheusMetricsSample;

  /// No description provided for @opsMetricsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Metrics unavailable'**
  String get opsMetricsUnavailable;

  /// No description provided for @staffLeavePendingReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending leave reviews'**
  String get staffLeavePendingReviewsTitle;

  /// No description provided for @staffLeavePendingReviewsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approve, reject, or escalate in workflow order'**
  String get staffLeavePendingReviewsSubtitle;

  /// No description provided for @newParentSubmissionsAppearHere.
  ///
  /// In en, this message translates to:
  /// **'New parent submissions will appear here.'**
  String get newParentSubmissionsAppearHere;

  /// No description provided for @requestCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} request(s)'**
  String requestCountLabel(int count);

  /// No description provided for @reportsStudentDirectory.
  ///
  /// In en, this message translates to:
  /// **'Student directory'**
  String get reportsStudentDirectory;

  /// No description provided for @reportsStudentDirectorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Class-wise roster export'**
  String get reportsStudentDirectorySubtitle;

  /// No description provided for @reportsAttendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Attendance summary'**
  String get reportsAttendanceSummary;

  /// No description provided for @reportsAttendanceSummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily and term attendance'**
  String get reportsAttendanceSummarySubtitle;

  /// No description provided for @reportsFeeCollection.
  ///
  /// In en, this message translates to:
  /// **'Fee collection'**
  String get reportsFeeCollection;

  /// No description provided for @reportsFeeCollectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Outstanding and receipts'**
  String get reportsFeeCollectionSubtitle;

  /// No description provided for @reportsReportCards.
  ///
  /// In en, this message translates to:
  /// **'Report cards'**
  String get reportsReportCards;

  /// No description provided for @reportsReportCardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Term grades and comments'**
  String get reportsReportCardsSubtitle;

  /// No description provided for @reportsWorkflowAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Workflow analytics'**
  String get reportsWorkflowAnalytics;

  /// No description provided for @reportsWorkflowAnalyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SLA and approval metrics'**
  String get reportsWorkflowAnalyticsSubtitle;

  /// No description provided for @reportsAuditTrail.
  ///
  /// In en, this message translates to:
  /// **'Audit trail'**
  String get reportsAuditTrail;

  /// No description provided for @reportsAuditTrailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Security and compliance log'**
  String get reportsAuditTrailSubtitle;

  /// No description provided for @reportsCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate and export school reports - Fedena-style report center'**
  String get reportsCenterSubtitle;

  /// No description provided for @reportsEnterpriseReporting.
  ///
  /// In en, this message translates to:
  /// **'Enterprise reporting'**
  String get reportsEnterpriseReporting;

  /// No description provided for @reportsAvailableReports.
  ///
  /// In en, this message translates to:
  /// **'Available reports'**
  String get reportsAvailableReports;

  /// No description provided for @dashletsMyTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get dashletsMyTasksTitle;

  /// No description provided for @dashletsMyTasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pending approvals and requests'**
  String get dashletsMyTasksSubtitle;

  /// No description provided for @dashletsCouldNotLoadTasks.
  ///
  /// In en, this message translates to:
  /// **'Could not load tasks'**
  String get dashletsCouldNotLoadTasks;

  /// No description provided for @dashletsNoPendingTasksUpToDate.
  ///
  /// In en, this message translates to:
  /// **'No pending tasks - you are up to date.'**
  String get dashletsNoPendingTasksUpToDate;

  /// No description provided for @dashletsSchoolWideNotices.
  ///
  /// In en, this message translates to:
  /// **'School-wide notices'**
  String get dashletsSchoolWideNotices;

  /// No description provided for @dashletsCouldNotLoadAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Could not load announcements'**
  String get dashletsCouldNotLoadAnnouncements;

  /// No description provided for @dashletsNoPublishedAnnouncementsYet.
  ///
  /// In en, this message translates to:
  /// **'No published announcements yet.'**
  String get dashletsNoPublishedAnnouncementsYet;

  /// No description provided for @dashletsQuickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick links'**
  String get dashletsQuickLinks;

  /// No description provided for @dashletsAdmitStudent.
  ///
  /// In en, this message translates to:
  /// **'Admit student'**
  String get dashletsAdmitStudent;

  /// No description provided for @dashletsMarkAttendance.
  ///
  /// In en, this message translates to:
  /// **'Mark attendance'**
  String get dashletsMarkAttendance;

  /// No description provided for @dashletsRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get dashletsRecordPayment;

  /// No description provided for @dashletsAtAGlance.
  ///
  /// In en, this message translates to:
  /// **'At a glance'**
  String get dashletsAtAGlance;

  /// No description provided for @dashletsPendingWorkflowNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'{count} pending workflow items need your attention.'**
  String dashletsPendingWorkflowNeedAttention(String count);

  /// No description provided for @soPlatformAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Platform analytics'**
  String get soPlatformAnalyticsTitle;

  /// No description provided for @soPlatformAnalyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Aggregated statistics across all schools'**
  String get soPlatformAnalyticsSubtitle;

  /// No description provided for @soManageSchools.
  ///
  /// In en, this message translates to:
  /// **'Manage schools'**
  String get soManageSchools;

  /// No description provided for @soCouldNotLoadPlatformAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Could not load platform analytics'**
  String get soCouldNotLoadPlatformAnalytics;

  /// No description provided for @soActiveTotalHint.
  ///
  /// In en, this message translates to:
  /// **'active / total'**
  String get soActiveTotalHint;

  /// No description provided for @soFeesCollected.
  ///
  /// In en, this message translates to:
  /// **'Fees collected'**
  String get soFeesCollected;

  /// No description provided for @soCollectionRate.
  ///
  /// In en, this message translates to:
  /// **'Collection rate'**
  String get soCollectionRate;

  /// No description provided for @soOutstandingFeesPlatform.
  ///
  /// In en, this message translates to:
  /// **'Outstanding fees (platform)'**
  String get soOutstandingFeesPlatform;

  /// No description provided for @soOutstandingPendingWorkflows.
  ///
  /// In en, this message translates to:
  /// **'{amount} TZS outstanding · {count} pending workflows'**
  String soOutstandingPendingWorkflows(String amount, String count);

  /// No description provided for @soPerSchoolBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Per-school breakdown'**
  String get soPerSchoolBreakdown;

  /// No description provided for @soSchoolBreakdownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{structure} · {students} students · {passRate}% pass · {fees} TZS collected'**
  String soSchoolBreakdownSubtitle(
      String structure, String students, String passRate, String fees);

  /// No description provided for @soNoSchoolsYet.
  ///
  /// In en, this message translates to:
  /// **'No schools on this platform yet'**
  String get soNoSchoolsYet;

  /// No description provided for @searchFieldHintStudentsModulesApprovalsRisks.
  ///
  /// In en, this message translates to:
  /// **'Students, modules, approvals, risks...'**
  String get searchFieldHintStudentsModulesApprovalsRisks;

  /// No description provided for @searchTypeAcrossEntireErp.
  ///
  /// In en, this message translates to:
  /// **'Type to search across the entire ERP'**
  String get searchTypeAcrossEntireErp;

  /// No description provided for @searchTypeToFindStudentsPagesModules.
  ///
  /// In en, this message translates to:
  /// **'Type to find students, pages, and modules...'**
  String get searchTypeToFindStudentsPagesModules;

  /// No description provided for @searchPaletteHint.
  ///
  /// In en, this message translates to:
  /// **'Search students, parents, invoices, workflows...'**
  String get searchPaletteHint;

  /// No description provided for @searchPaletteShortcut.
  ///
  /// In en, this message translates to:
  /// **'Ctrl+K'**
  String get searchPaletteShortcut;

  /// No description provided for @noMatchesForQuery.
  ///
  /// In en, this message translates to:
  /// **'No matches for \"{query}\"'**
  String noMatchesForQuery(String query);

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @notificationEmergenciesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} emergency'**
  String notificationEmergenciesCount(int count);

  /// No description provided for @notificationNoUnreadAlertsMessage.
  ///
  /// In en, this message translates to:
  /// **'No unread alerts. Approvals and attendance notices appear here.'**
  String get notificationNoUnreadAlertsMessage;

  /// No description provided for @openCommunicationCenter.
  ///
  /// In en, this message translates to:
  /// **'Open communication center'**
  String get openCommunicationCenter;

  /// No description provided for @calendarPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Events, exams, and class timetable'**
  String get calendarPageSubtitle;

  /// No description provided for @calendarTapDaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a day for timetable and events'**
  String get calendarTapDaySubtitle;

  /// No description provided for @mon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get sat;

  /// No description provided for @sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sun;

  /// No description provided for @calendarSampleMidtermExams.
  ///
  /// In en, this message translates to:
  /// **'Form 4 mid-term exams'**
  String get calendarSampleMidtermExams;

  /// No description provided for @calendarSampleMidtermExamsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mon 2 Jun · Academics'**
  String get calendarSampleMidtermExamsSubtitle;

  /// No description provided for @calendarSampleParentTeacherMeetings.
  ///
  /// In en, this message translates to:
  /// **'Parent-teacher meetings'**
  String get calendarSampleParentTeacherMeetings;

  /// No description provided for @calendarSampleParentTeacherMeetingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fri 6 Jun · All classes'**
  String get calendarSampleParentTeacherMeetingsSubtitle;

  /// No description provided for @passwordUpdatedContinueUsingApp.
  ///
  /// In en, this message translates to:
  /// **'Password updated. You can continue using the app.'**
  String get passwordUpdatedContinueUsingApp;

  /// No description provided for @setNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get setNewPassword;

  /// No description provided for @temporaryPasswordChangePrompt.
  ///
  /// In en, this message translates to:
  /// **'Your account uses a temporary password. Choose a new password before continuing.'**
  String get temporaryPasswordChangePrompt;

  /// No description provided for @currentTemporaryPassword.
  ///
  /// In en, this message translates to:
  /// **'Current (temporary) password'**
  String get currentTemporaryPassword;

  /// No description provided for @passwordAtLeastEightChars.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordAtLeastEightChars;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @enrollmentTrend.
  ///
  /// In en, this message translates to:
  /// **'Enrollment trend'**
  String get enrollmentTrend;

  /// No description provided for @lastSixPeriods.
  ///
  /// In en, this message translates to:
  /// **'Last 6 periods'**
  String get lastSixPeriods;

  /// No description provided for @unableToLoadEnrollmentTrend.
  ///
  /// In en, this message translates to:
  /// **'Unable to load enrollment trend: {error}'**
  String unableToLoadEnrollmentTrend(String error);

  /// No description provided for @noEnrollmentHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No enrollment history yet.'**
  String get noEnrollmentHistoryYet;

  /// No description provided for @receivables.
  ///
  /// In en, this message translates to:
  /// **'Receivables'**
  String get receivables;

  /// No description provided for @occupancy.
  ///
  /// In en, this message translates to:
  /// **'Occupancy'**
  String get occupancy;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @enterpriseReportingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Templates · exports · scheduled reports'**
  String get enterpriseReportingSubtitle;

  /// No description provided for @reportCenter.
  ///
  /// In en, this message translates to:
  /// **'Report center'**
  String get reportCenter;

  /// No description provided for @reportCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'PDF · CSV · print · executive exports'**
  String get reportCenterSubtitle;

  /// No description provided for @savedReports.
  ///
  /// In en, this message translates to:
  /// **'Saved reports'**
  String get savedReports;

  /// No description provided for @headmasterReports.
  ///
  /// In en, this message translates to:
  /// **'Headmaster reports'**
  String get headmasterReports;

  /// No description provided for @auditExport.
  ///
  /// In en, this message translates to:
  /// **'Audit export'**
  String get auditExport;

  /// No description provided for @workflowPrint.
  ///
  /// In en, this message translates to:
  /// **'Workflow print'**
  String get workflowPrint;

  /// No description provided for @recentReportHistory.
  ///
  /// In en, this message translates to:
  /// **'Recent report history'**
  String get recentReportHistory;

  /// No description provided for @recentReportHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exports use existing director and HR APIs'**
  String get recentReportHistorySubtitle;

  /// No description provided for @scheduledReports.
  ///
  /// In en, this message translates to:
  /// **'Scheduled reports'**
  String get scheduledReports;

  /// No description provided for @scheduledReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure recurring exports via executive saved reports (director role)'**
  String get scheduledReportsSubtitle;

  /// No description provided for @formatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Formats: {formats}'**
  String formatsLabel(String formats);

  /// No description provided for @exportFormat.
  ///
  /// In en, this message translates to:
  /// **'Export {format}'**
  String exportFormat(String format);

  /// No description provided for @fileCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'{file} copied to clipboard'**
  String fileCopiedToClipboard(String file);

  /// No description provided for @exportedFile.
  ///
  /// In en, this message translates to:
  /// **'Exported {file}'**
  String exportedFile(String file);

  /// No description provided for @exportFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailedWithError(String error);

  /// No description provided for @studentWorkflowHistoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Leave requests, medical workflows, and gate clearances will appear here.'**
  String get studentWorkflowHistoryEmptyMessage;

  /// No description provided for @workflowRequest.
  ///
  /// In en, this message translates to:
  /// **'Workflow request'**
  String get workflowRequest;

  /// No description provided for @leaveTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'{type} leave'**
  String leaveTypeLabel(String type);

  /// No description provided for @studentLeaveRequest.
  ///
  /// In en, this message translates to:
  /// **'Student leave request'**
  String get studentLeaveRequest;

  /// No description provided for @securityGatePass.
  ///
  /// In en, this message translates to:
  /// **'Security gate pass'**
  String get securityGatePass;

  /// No description provided for @openFullTimeline.
  ///
  /// In en, this message translates to:
  /// **'Open full timeline'**
  String get openFullTimeline;

  /// No description provided for @workflowActivity.
  ///
  /// In en, this message translates to:
  /// **'Workflow activity'**
  String get workflowActivity;

  /// No description provided for @workflowActivitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Requests, approvals, and gate clearances'**
  String get workflowActivitySubtitle;

  /// No description provided for @leaveMedical.
  ///
  /// In en, this message translates to:
  /// **'Leave / medical'**
  String get leaveMedical;

  /// No description provided for @batchTemplateDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Template downloaded'**
  String get batchTemplateDownloaded;

  /// No description provided for @downloadFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String downloadFailedWithError(String error);

  /// No description provided for @couldNotReadSelectedFile.
  ///
  /// In en, this message translates to:
  /// **'Could not read the selected file'**
  String get couldNotReadSelectedFile;

  /// No description provided for @batchImportFinished.
  ///
  /// In en, this message translates to:
  /// **'Batch import finished: {created} created, {failed} failed'**
  String batchImportFinished(int created, int failed);

  /// No description provided for @uploadFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {error}'**
  String uploadFailedWithError(String error);

  /// No description provided for @batchRegistration.
  ///
  /// In en, this message translates to:
  /// **'Batch registration'**
  String get batchRegistration;

  /// No description provided for @batchRegistrationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download the Excel template, fill in student rows, then upload to register in bulk.'**
  String get batchRegistrationSubtitle;

  /// No description provided for @batchStepDownloadTemplate.
  ///
  /// In en, this message translates to:
  /// **'1. Download template'**
  String get batchStepDownloadTemplate;

  /// No description provided for @batchDownloadTemplateHelp.
  ///
  /// In en, this message translates to:
  /// **'Use the system-generated Excel file. It includes column headers, a sample row, and an Instructions sheet with valid values.'**
  String get batchDownloadTemplateHelp;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get downloading;

  /// No description provided for @downloadExcelTemplate.
  ///
  /// In en, this message translates to:
  /// **'Download Excel template'**
  String get downloadExcelTemplate;

  /// No description provided for @batchStepUploadCompletedFile.
  ///
  /// In en, this message translates to:
  /// **'2. Upload completed file'**
  String get batchStepUploadCompletedFile;

  /// No description provided for @batchUploadHelp.
  ///
  /// In en, this message translates to:
  /// **'Remove the sample row before uploading. Each row creates a pending admission that follows the normal approval workflow.'**
  String get batchUploadHelp;

  /// No description provided for @selectedFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected: {name}'**
  String selectedFileLabel(String name);

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploading;

  /// No description provided for @chooseXlsxAndUpload.
  ///
  /// In en, this message translates to:
  /// **'Choose .xlsx and upload'**
  String get chooseXlsxAndUpload;

  /// No description provided for @importSummary.
  ///
  /// In en, this message translates to:
  /// **'Import summary'**
  String get importSummary;

  /// No description provided for @createdCount.
  ///
  /// In en, this message translates to:
  /// **'{count} created'**
  String createdCount(int count);

  /// No description provided for @failedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String failedCount(int count);

  /// No description provided for @skippedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped'**
  String skippedCount(int count);

  /// No description provided for @registeredStudents.
  ///
  /// In en, this message translates to:
  /// **'Registered students'**
  String get registeredStudents;

  /// No description provided for @rowLabel.
  ///
  /// In en, this message translates to:
  /// **'Row {row}'**
  String rowLabel(String row);

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get updatePassword;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get allCaughtUp;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// No description provided for @announcements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcements;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @searchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Search unavailable'**
  String get searchUnavailable;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noMatches;

  /// No description provided for @couldNotLoadRequests.
  ///
  /// In en, this message translates to:
  /// **'Could not load requests'**
  String get couldNotLoadRequests;

  /// No description provided for @noPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get noPendingRequests;

  /// No description provided for @stageLabel.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get stageLabel;

  /// No description provided for @errors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get errors;

  /// No description provided for @noWorkflowHistory.
  ///
  /// In en, this message translates to:
  /// **'No workflow history'**
  String get noWorkflowHistory;

  /// No description provided for @escalated.
  ///
  /// In en, this message translates to:
  /// **'Escalated'**
  String get escalated;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @workflows.
  ///
  /// In en, this message translates to:
  /// **'Workflows'**
  String get workflows;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @schools.
  ///
  /// In en, this message translates to:
  /// **'Schools'**
  String get schools;

  /// No description provided for @staff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get staff;

  /// No description provided for @school.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get school;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @subjectGroupsClassHint.
  ///
  /// In en, this message translates to:
  /// **'Form 4'**
  String get subjectGroupsClassHint;

  /// No description provided for @attendancePresentInitial.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get attendancePresentInitial;

  /// No description provided for @attendanceAbsentInitial.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get attendanceAbsentInitial;

  /// No description provided for @attendanceSickInitial.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get attendanceSickInitial;

  /// No description provided for @attendanceLateInitial.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get attendanceLateInitial;

  /// No description provided for @attendanceExcusedInitial.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get attendanceExcusedInitial;

  /// No description provided for @sfafAssignFees.
  ///
  /// In en, this message translates to:
  /// **'Assign fees'**
  String get sfafAssignFees;

  /// No description provided for @sfafAssignFeesHelp.
  ///
  /// In en, this message translates to:
  /// **'Tuition is usually split into installments. Other costs (development levy, uniform, etc.) can be assigned per term or as one-time charges.'**
  String get sfafAssignFeesHelp;

  /// No description provided for @sfafStructureChip.
  ///
  /// In en, this message translates to:
  /// **'{name} — {amount} TZS'**
  String sfafStructureChip(String name, String amount);

  /// No description provided for @sfafFeeFallback.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get sfafFeeFallback;

  /// No description provided for @sfafAddAnotherCharge.
  ///
  /// In en, this message translates to:
  /// **'Add another charge'**
  String get sfafAddAnotherCharge;

  /// No description provided for @sfafTuition.
  ///
  /// In en, this message translates to:
  /// **'Tuition'**
  String get sfafTuition;

  /// No description provided for @sfafTransportFee.
  ///
  /// In en, this message translates to:
  /// **'Transport fee'**
  String get sfafTransportFee;

  /// No description provided for @sfafTerm1.
  ///
  /// In en, this message translates to:
  /// **'Term 1'**
  String get sfafTerm1;

  /// No description provided for @sfafBoardingFee.
  ///
  /// In en, this message translates to:
  /// **'Boarding fee'**
  String get sfafBoardingFee;

  /// No description provided for @sfafAdmission.
  ///
  /// In en, this message translates to:
  /// **'Admission'**
  String get sfafAdmission;

  /// No description provided for @sfafClassStream.
  ///
  /// In en, this message translates to:
  /// **'Class / stream'**
  String get sfafClassStream;

  /// No description provided for @sfafAcademicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get sfafAcademicYear;

  /// No description provided for @sfafTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get sfafTransport;

  /// No description provided for @sfafRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get sfafRequired;

  /// No description provided for @sfafRoomBed.
  ///
  /// In en, this message translates to:
  /// **'Room / bed'**
  String get sfafRoomBed;

  /// No description provided for @sfafGuardianPhone.
  ///
  /// In en, this message translates to:
  /// **'Guardian phone'**
  String get sfafGuardianPhone;

  /// No description provided for @sfafFatherPhone.
  ///
  /// In en, this message translates to:
  /// **'Father phone'**
  String get sfafFatherPhone;

  /// No description provided for @sfafChargeNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Charge name *'**
  String get sfafChargeNameRequired;

  /// No description provided for @sfafPaymentType.
  ///
  /// In en, this message translates to:
  /// **'Payment type'**
  String get sfafPaymentType;

  /// No description provided for @sfafInstallmentsTuition.
  ///
  /// In en, this message translates to:
  /// **'Installments (tuition)'**
  String get sfafInstallmentsTuition;

  /// No description provided for @sfafTermCharge.
  ///
  /// In en, this message translates to:
  /// **'Term charge'**
  String get sfafTermCharge;

  /// No description provided for @sfafOneTimeCharge.
  ///
  /// In en, this message translates to:
  /// **'One-time charge'**
  String get sfafOneTimeCharge;

  /// No description provided for @sfafTotalAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Total amount (TZS) *'**
  String get sfafTotalAmountRequired;

  /// No description provided for @sfafInstallmentsRequired.
  ///
  /// In en, this message translates to:
  /// **'Installments *'**
  String get sfafInstallmentsRequired;

  /// No description provided for @sfafAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount (TZS) *'**
  String get sfafAmountRequired;

  /// No description provided for @sfafTermRequired.
  ///
  /// In en, this message translates to:
  /// **'Term *'**
  String get sfafTermRequired;

  /// No description provided for @sfafSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get sfafSchedule;

  /// No description provided for @sfafInstallmentLine.
  ///
  /// In en, this message translates to:
  /// **'{label}: {amount} TZS — due {dueDate}'**
  String sfafInstallmentLine(String label, String amount, String dueDate);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'sw'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'sw':
      return AppLocalizationsSw();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
