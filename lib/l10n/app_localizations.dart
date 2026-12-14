import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr')
  ];

  /// Application title shown in MaterialApp
  ///
  /// In en, this message translates to:
  /// **'MediSalud · Medical Appointments'**
  String get appTitle;

  /// Subtitle shown in the main AppBar
  ///
  /// In en, this message translates to:
  /// **'Cross-Platform Medical Appointments'**
  String get appSubtitle;

  /// Badge text on the login brand panel
  ///
  /// In en, this message translates to:
  /// **'MediSalud · Digital Clinic Network'**
  String get brandBadge;

  /// Uppercase small pill in login header
  ///
  /// In en, this message translates to:
  /// **'MEDISALUD · MEDICAL APPOINTMENTS'**
  String get brandTagline;

  /// Main hero headline on wide login panel
  ///
  /// In en, this message translates to:
  /// **'Your health,\nscheduled without waiting.'**
  String get loginHeadline;

  /// Description text on wide login panel
  ///
  /// In en, this message translates to:
  /// **'Book in-person consultations or video visits with verified specialists, automatic holiday checks, and SQLite + Firebase backup.'**
  String get loginDescription;

  /// Feature 1 on login brand panel
  ///
  /// In en, this message translates to:
  /// **'8 medical specialties with immediate time slots'**
  String get loginFeatureSpecialties;

  /// Feature 2 on login brand panel
  ///
  /// In en, this message translates to:
  /// **'Automatic holiday verification & clinic weather'**
  String get loginFeatureWeather;

  /// Feature 3 on login brand panel
  ///
  /// In en, this message translates to:
  /// **'Local SQLite persistence & Firebase cloud sync'**
  String get loginFeatureSync;

  /// Preview card pass code on login panel
  ///
  /// In en, this message translates to:
  /// **'Digital Pass · MS-4821'**
  String get loginPreviewPass;

  /// Preview card specialty and branch
  ///
  /// In en, this message translates to:
  /// **'Cardiology · Miraflores Branch'**
  String get loginPreviewBranch;

  /// Preview card subtitle
  ///
  /// In en, this message translates to:
  /// **'In-person visit or secure video consultation'**
  String get loginPreviewSubtitle;

  /// Title inside login card
  ///
  /// In en, this message translates to:
  /// **'Patient Portal'**
  String get portalTitle;

  /// Subtitle inside login card
  ///
  /// In en, this message translates to:
  /// **'Choose your secure sign-in method'**
  String get portalSubtitle;

  /// Email login tab label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get methodEmail;

  /// SMS login tab label
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get methodSms;

  /// WhatsApp login tab label
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get methodWhatsapp;

  /// Email input label
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// Validation message for email field
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmailError;

  /// Password input label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Validation message for login password
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters.'**
  String get shortPasswordError;

  /// Name input label for WhatsApp login
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// Phone input label with international prefix
  ///
  /// In en, this message translates to:
  /// **'Mobile number with country code'**
  String get phoneIntlLabel;

  /// 6-digit OTP code input label
  ///
  /// In en, this message translates to:
  /// **'6-digit verification code'**
  String get otpCode6Label;

  /// Hint text below SMS fields
  ///
  /// In en, this message translates to:
  /// **'Verification code is sent via TextBee through Apps Script.'**
  String get smsHint;

  /// Hint text below WhatsApp fields
  ///
  /// In en, this message translates to:
  /// **'Verification code is sent automatically from the linked WhatsApp via GREEN-API.'**
  String get whatsappHint;

  /// Primary sign in button
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInBtn;

  /// Button to open registration flow
  ///
  /// In en, this message translates to:
  /// **'No account yet? Register here'**
  String get noAccountRegisterBtn;

  /// Google sign in button
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueGoogleBtn;

  /// Button to verify OTP code
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get verifyCodeBtn;

  /// Button to send SMS code
  ///
  /// In en, this message translates to:
  /// **'Send SMS'**
  String get sendSmsBtn;

  /// Button to send WhatsApp code
  ///
  /// In en, this message translates to:
  /// **'Send code via WhatsApp'**
  String get sendWhatsappBtn;

  /// Button to resend verification code
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCodeBtn;

  /// Button to re-check WhatsApp pending access
  ///
  /// In en, this message translates to:
  /// **'My access was approved · Check now'**
  String get checkApprovalBtn;

  /// Button to reset temporary WhatsApp session
  ///
  /// In en, this message translates to:
  /// **'Switch method / close verification'**
  String get switchMethodBtn;

  /// Default confirm button for floating notice
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get noticeUnderstood;

  /// Title of logout confirmation modal
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get logoutConfirmTitle;

  /// Message of logout confirmation modal
  ///
  /// In en, this message translates to:
  /// **'Your session will be securely closed on this device.'**
  String get logoutConfirmMessage;

  /// Sign out action label
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutBtn;

  /// Cancel sign out action label
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stayBtn;

  /// Title shown after signing out
  ///
  /// In en, this message translates to:
  /// **'See you soon'**
  String get goodbyeTitle;

  /// Message shown after signing out
  ///
  /// In en, this message translates to:
  /// **'Signed out. You can sign in again anytime.'**
  String get goodbyeMessage;

  /// Dialog title when access is pending
  ///
  /// In en, this message translates to:
  /// **'Request under review'**
  String get requestReviewTitle;

  /// Dialog title for general access notice
  ///
  /// In en, this message translates to:
  /// **'Access notice'**
  String get accessNoticeTitle;

  /// Generic error dialog title
  ///
  /// In en, this message translates to:
  /// **'Could not continue'**
  String get couldNotContinueTitle;

  /// Dialog title after completing registration
  ///
  /// In en, this message translates to:
  /// **'Request submitted'**
  String get requestSubmittedTitle;

  /// Dialog message after completing registration
  ///
  /// In en, this message translates to:
  /// **'The principal administrator will review your registration. Keep the password you chose to sign in once approved.'**
  String get requestSubmittedMessage;

  /// Dialog title after sending OTP
  ///
  /// In en, this message translates to:
  /// **'Code sent'**
  String get codeSentTitle;

  /// Dialog message after sending OTP
  ///
  /// In en, this message translates to:
  /// **'Check your messages and enter the code to continue.'**
  String get codeSentMessage;

  /// Phone format validation error
  ///
  /// In en, this message translates to:
  /// **'Write the number in international format, for example +51987654321.'**
  String get phoneIntlError;

  /// 6-digit code validation error
  ///
  /// In en, this message translates to:
  /// **'The code must have 6 digits.'**
  String get code6DigitsError;

  /// Welcome floating notice title
  ///
  /// In en, this message translates to:
  /// **'Welcome to MediSalud'**
  String get welcomeSystemTitle;

  /// Welcome message with user display name
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}. Your session is ready.'**
  String welcomeUserMessage(String name);

  /// Welcome message when display name is unavailable
  ///
  /// In en, this message translates to:
  /// **'Your session is ready. You can continue now.'**
  String get welcomeGuestMessage;

  /// AppBar title on registration flow
  ///
  /// In en, this message translates to:
  /// **'Patient registration'**
  String get regTitle;

  /// Registration step 1 title
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get regStepForm;

  /// Registration step 2 title
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get regStepVerify;

  /// Registration step 3 title
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get regStepPassword;

  /// Registration step 4 title
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get regStepDone;

  /// Instructions for step 1 of registration
  ///
  /// In en, this message translates to:
  /// **'Complete the Google Form. We will send an 8-digit verification code to the email address you provide.'**
  String get regFormInstructions;

  /// Email field label in registration step 1
  ///
  /// In en, this message translates to:
  /// **'Form email address'**
  String get regFormEmailLabel;

  /// Button to launch external registration form
  ///
  /// In en, this message translates to:
  /// **'Open Google Form'**
  String get regOpenFormBtn;

  /// Button to proceed to code verification
  ///
  /// In en, this message translates to:
  /// **'I already submitted the form'**
  String get regAlreadySentBtn;

  /// Notice title when email is invalid in registration
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get regCheckEmailTitle;

  /// Notice message when email is invalid in registration
  ///
  /// In en, this message translates to:
  /// **'Enter the exact same email address you used in the form.'**
  String get regCheckEmailMsg;

  /// Instructions for 8-digit verification code
  ///
  /// In en, this message translates to:
  /// **'Enter the 8-digit code sent to {email}.'**
  String regVerifyInstructions(String email);

  /// Label for 8-digit verification code field
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get regCodeLabel;

  /// Validation error for 8-digit code
  ///
  /// In en, this message translates to:
  /// **'Enter all 8 digits.'**
  String get regCode8DigitsError;

  /// Button to go back to step 1
  ///
  /// In en, this message translates to:
  /// **'Back to form'**
  String get regBackToFormBtn;

  /// Instructions for password step
  ///
  /// In en, this message translates to:
  /// **'Code confirmed for {name}. Keep the generated password or create your own.'**
  String regPasswordInstructions(String name);

  /// Label for confirm password field
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get regConfirmPasswordLabel;

  /// Validation error when passwords differ
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get regPasswordsMismatch;

  /// Button to restore generated password
  ///
  /// In en, this message translates to:
  /// **'Use generated strong password'**
  String get regUseGeneratedBtn;

  /// Button to finalize registration
  ///
  /// In en, this message translates to:
  /// **'Create account & request access'**
  String get regCreateAccountBtn;

  /// Password minimum length error
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get regPasswordLenError;

  /// Password complexity error
  ///
  /// In en, this message translates to:
  /// **'Combine letters and numbers.'**
  String get regPasswordMixError;

  /// Password strength indicator text
  ///
  /// In en, this message translates to:
  /// **'Password strength: {level}'**
  String regPasswordStrengthLabel(String level);

  /// Weak password strength
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get strengthWeak;

  /// Medium password strength
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get strengthMedium;

  /// No description provided for @strengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strengthStrong;

  /// Completion greeting
  ///
  /// In en, this message translates to:
  /// **'Your account is ready, {firstName}.'**
  String regAccountCreatedTitle(String firstName);

  /// Completion explanation
  ///
  /// In en, this message translates to:
  /// **'The principal administrator will review your request. You will be able to sign in once access is approved.'**
  String get regAccountCreatedDesc;

  /// Additional note when email verification link was sent
  ///
  /// In en, this message translates to:
  /// **'We also sent a verification link to your email. Open it before signing in.'**
  String get regEmailLinkSentNote;

  /// Tooltip for copy password button
  ///
  /// In en, this message translates to:
  /// **'Copy password'**
  String get regCopyPasswordTooltip;

  /// Notice title after copying password
  ///
  /// In en, this message translates to:
  /// **'Password copied'**
  String get regPasswordCopiedTitle;

  /// Notice message after copying password
  ///
  /// In en, this message translates to:
  /// **'Save it in a safe place.'**
  String get regPasswordCopiedMsg;

  /// Button to return to login screen
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get regBackToLoginBtn;

  /// Bottom nav Home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom nav Doctors
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get navDoctors;

  /// Bottom nav Appointments
  ///
  /// In en, this message translates to:
  /// **'My Visits'**
  String get navAppointments;

  /// Bottom nav Holidays
  ///
  /// In en, this message translates to:
  /// **'Holidays'**
  String get navHolidays;

  /// Bottom nav Menu
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// AppBar sync pill while syncing
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncStatusSyncing;

  /// AppBar sync pill when records pending
  ///
  /// In en, this message translates to:
  /// **'Sync ({count})'**
  String syncStatusPending(int count);

  /// AppBar sync pill when up to date
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncStatusUpToDate;

  /// Floating action button label
  ///
  /// In en, this message translates to:
  /// **'New visit'**
  String get newAppointmentFab;

  /// Hero greeting on Home tab
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloUser(String name);

  /// Hero subtitle when no upcoming appointments
  ///
  /// In en, this message translates to:
  /// **'Personal medical hub · Book in seconds'**
  String get heroEmptySubtitle;

  /// Hero subtitle when next appointment exists
  ///
  /// In en, this message translates to:
  /// **'Your next visit · {when}'**
  String heroNextAppointment(String when);

  /// Button to open digital pass
  ///
  /// In en, this message translates to:
  /// **'View pass'**
  String get viewPassBtn;

  /// Button to book consultation
  ///
  /// In en, this message translates to:
  /// **'Book visit'**
  String get bookConsultationBtn;

  /// Relative day label for today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get relativeToday;

  /// Relative day label for tomorrow
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get relativeTomorrow;

  /// Pluralized relative days countdown
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{Tomorrow} other{In {days} days}}'**
  String relativeInDays(int days);

  /// Section title on Home tab
  ///
  /// In en, this message translates to:
  /// **'Medical specialties'**
  String get specialtiesTitle;

  /// Section subtitle on Home tab
  ///
  /// In en, this message translates to:
  /// **'Tap a department to view doctors and schedules'**
  String get specialtiesSubtitle;

  /// Button to see all doctors
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAllBtn;

  /// Link label inside specialty card
  ///
  /// In en, this message translates to:
  /// **'View doctors →'**
  String get seeDoctorsArrow;

  /// Weather card title
  ///
  /// In en, this message translates to:
  /// **'Branch weather & prevention'**
  String get weatherTitle;

  /// Weather card subtitle
  ///
  /// In en, this message translates to:
  /// **'Live data via Open-Meteo REST API'**
  String get weatherSubtitle;

  /// Weather refresh icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Refresh weather'**
  String get weatherRefreshTooltip;

  /// Weather humidity text with formatted percentage
  ///
  /// In en, this message translates to:
  /// **'Humidity {percent}'**
  String weatherHumidity(String percent);

  /// Weather timestamp formatted with DateFormat
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String weatherUpdatedAt(String time);

  /// Weather loading text
  ///
  /// In en, this message translates to:
  /// **'Fetching current weather...'**
  String get weatherLoading;

  /// Weather error text
  ///
  /// In en, this message translates to:
  /// **'Offline: unable to refresh weather for {city}.'**
  String weatherError(String city);

  /// No description provided for @weatherCondRain.
  ///
  /// In en, this message translates to:
  /// **'Rainy conditions'**
  String get weatherCondRain;

  /// No description provided for @weatherCondStorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm alert'**
  String get weatherCondStorm;

  /// No description provided for @weatherCondFog.
  ///
  /// In en, this message translates to:
  /// **'Dense fog'**
  String get weatherCondFog;

  /// No description provided for @weatherCondCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get weatherCondCloudy;

  /// No description provided for @weatherCondClear.
  ///
  /// In en, this message translates to:
  /// **'Clear sky'**
  String get weatherCondClear;

  /// No description provided for @weatherAdviceRain.
  ///
  /// In en, this message translates to:
  /// **'Bring an umbrella and consider a video visit if you have respiratory symptoms.'**
  String get weatherAdviceRain;

  /// No description provided for @weatherAdviceStorm.
  ///
  /// In en, this message translates to:
  /// **'Use caution when traveling to the branch; arrive 15 minutes early.'**
  String get weatherAdviceStorm;

  /// No description provided for @weatherAdviceFog.
  ///
  /// In en, this message translates to:
  /// **'High humidity ({percent}). Dress warmly before heading to your visit.'**
  String weatherAdviceFog(String percent);

  /// No description provided for @weatherAdviceCool.
  ///
  /// In en, this message translates to:
  /// **'Cool weather ({temp}°C). Wear a light jacket for your commute.'**
  String weatherAdviceCool(String temp);

  /// No description provided for @weatherAdviceStable.
  ///
  /// In en, this message translates to:
  /// **'Stable weather conditions for arriving on time to your in-person visit.'**
  String get weatherAdviceStable;

  /// No description provided for @weatherAdviceWarm.
  ///
  /// In en, this message translates to:
  /// **'Warm temperature ({temp}°C). Stay hydrated before your appointment.'**
  String weatherAdviceWarm(String temp);

  /// No description provided for @weatherAdviceGreat.
  ///
  /// In en, this message translates to:
  /// **'Great weather to attend your in-person appointment.'**
  String get weatherAdviceGreat;

  /// KPI section title
  ///
  /// In en, this message translates to:
  /// **'Clinic account summary'**
  String get kpiTitle;

  /// KPI section subtitle
  ///
  /// In en, this message translates to:
  /// **'Real-time indicators of your bookings'**
  String get kpiSubtitle;

  /// No description provided for @kpiActiveVisits.
  ///
  /// In en, this message translates to:
  /// **'Active visits'**
  String get kpiActiveVisits;

  /// No description provided for @kpiCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get kpiCompleted;

  /// No description provided for @kpiSpecialists.
  ///
  /// In en, this message translates to:
  /// **'Specialists'**
  String get kpiSpecialists;

  /// No description provided for @kpiPendingSync.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get kpiPendingSync;

  /// No description provided for @upcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming appointments'**
  String get upcomingTitle;

  /// No description provided for @upcomingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to open your digital pass'**
  String get upcomingSubtitle;

  /// No description provided for @historyBtn.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyBtn;

  /// No description provided for @emptyAgendaTitle.
  ///
  /// In en, this message translates to:
  /// **'Your schedule is clear'**
  String get emptyAgendaTitle;

  /// No description provided for @emptyAgendaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a specialty above or tap \"New visit\" to book your consultation.'**
  String get emptyAgendaSubtitle;

  /// No description provided for @bookFirstBtn.
  ///
  /// In en, this message translates to:
  /// **'Book first visit'**
  String get bookFirstBtn;

  /// No description provided for @doctorsDirectoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Specialists directory'**
  String get doctorsDirectoryTitle;

  /// No description provided for @doctorsLiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connected to RandomUser API · SQLite backup'**
  String get doctorsLiveSubtitle;

  /// No description provided for @doctorsCacheSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Loaded from local SQLite cache'**
  String get doctorsCacheSubtitle;

  /// No description provided for @reloadDoctorsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reload doctors'**
  String get reloadDoctorsTooltip;

  /// No description provided for @searchDoctorsHint.
  ///
  /// In en, this message translates to:
  /// **'Doctor name, specialty or city...'**
  String get searchDoctorsHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @searchResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Directory results'**
  String get searchResultsTitle;

  /// No description provided for @noMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get noMatchesTitle;

  /// No description provided for @noMatchesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try clearing your search or choosing another specialty.'**
  String get noMatchesSubtitle;

  /// No description provided for @showAllBtn.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAllBtn;

  /// No description provided for @availableBadge.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availableBadge;

  /// Doctor experience years with pluralization
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{1 yr exp.} other{{years} yrs exp.}}'**
  String yearsExperience(int years);

  /// No description provided for @quickSlotsLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick slots (1 tap to book):'**
  String get quickSlotsLabel;

  /// No description provided for @baseFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Base fee'**
  String get baseFeeLabel;

  /// No description provided for @profileBtn.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileBtn;

  /// No description provided for @bookBtn.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get bookBtn;

  /// No description provided for @doctorContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Clinic contact'**
  String get doctorContactLabel;

  /// No description provided for @slotsTapToBook.
  ///
  /// In en, this message translates to:
  /// **'Available slots (tap one to book)'**
  String get slotsTapToBook;

  /// Button label with localized currency
  ///
  /// In en, this message translates to:
  /// **'Book visit · {price}'**
  String scheduleConsultPrice(String price);

  /// No description provided for @doctorRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'{rating} rating'**
  String doctorRatingLabel(String rating);

  /// No description provided for @myAppointmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'My medical visits'**
  String get myAppointmentsTitle;

  /// No description provided for @myAppointmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Saved in SQLite and synced with Firebase'**
  String get myAppointmentsSubtitle;

  /// No description provided for @syncBtn.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncBtn;

  /// No description provided for @searchApptsHint.
  ///
  /// In en, this message translates to:
  /// **'Search by doctor, code MS-XXXX or reason...'**
  String get searchApptsHint;

  /// No description provided for @allCountLabel.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String allCountLabel(int count);

  /// No description provided for @historySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Visit history'**
  String get historySectionTitle;

  /// No description provided for @emptyApptsTitle.
  ///
  /// In en, this message translates to:
  /// **'No appointments yet'**
  String get emptyApptsTitle;

  /// No description provided for @emptyFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'No visits match this filter'**
  String get emptyFilterTitle;

  /// No description provided for @emptyApptsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Book a visit to save it locally in SQLite and sync it to Firebase.'**
  String get emptyApptsSubtitle;

  /// No description provided for @emptyFilterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the filter to view your full history.'**
  String get emptyFilterSubtitle;

  /// No description provided for @bookVisitBtn.
  ///
  /// In en, this message translates to:
  /// **'Book visit'**
  String get bookVisitBtn;

  /// No description provided for @cloudTag.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get cloudTag;

  /// No description provided for @localTag.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get localTag;

  /// No description provided for @holidayTag.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get holidayTag;

  /// No description provided for @holidaysScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Holiday service hours'**
  String get holidaysScheduleTitle;

  /// No description provided for @holidaysScheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See how our branches operate on public holidays'**
  String get holidaysScheduleSubtitle;

  /// No description provided for @holidaysUrgencyTitle.
  ///
  /// In en, this message translates to:
  /// **'In-person emergency care'**
  String get holidaysUrgencyTitle;

  /// No description provided for @holidaysUrgencyDetail.
  ///
  /// In en, this message translates to:
  /// **'Available 24/7 across all main clinic branches.'**
  String get holidaysUrgencyDetail;

  /// No description provided for @holidaysTeleTitle.
  ///
  /// In en, this message translates to:
  /// **'Continuous medical teleconsultation'**
  String get holidaysTeleTitle;

  /// No description provided for @holidaysTeleDetail.
  ///
  /// In en, this message translates to:
  /// **'Scheduled video consultations from 08:00 to 18:00.'**
  String get holidaysTeleDetail;

  /// No description provided for @holidaysListTitle.
  ///
  /// In en, this message translates to:
  /// **'Peru national holidays ({year})'**
  String holidaysListTitle(int year);

  /// No description provided for @holidaysLiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Official calendar via Nager.Date REST API'**
  String get holidaysLiveSubtitle;

  /// No description provided for @holidaysCacheSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar from local SQLite cache'**
  String get holidaysCacheSubtitle;

  /// No description provided for @refreshHolidaysTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh holidays'**
  String get refreshHolidaysTooltip;

  /// No description provided for @emptyHolidaysTitle.
  ///
  /// In en, this message translates to:
  /// **'No holidays loaded'**
  String get emptyHolidaysTitle;

  /// No description provided for @emptyHolidaysSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet and tap refresh to query Nager.Date API.'**
  String get emptyHolidaysSubtitle;

  /// No description provided for @retryBtn.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryBtn;

  /// No description provided for @holidayItemNote.
  ///
  /// In en, this message translates to:
  /// **'Special schedule: 24h emergencies & video visits.'**
  String get holidayItemNote;

  /// No description provided for @profileCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Patient profile'**
  String get profileCardTitle;

  /// No description provided for @profileCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Authenticated and verified portal account'**
  String get profileCardSubtitle;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Principal administrator'**
  String get roleAdmin;

  /// No description provided for @rolePatient.
  ///
  /// In en, this message translates to:
  /// **'Active patient'**
  String get rolePatient;

  /// Pluralized appointment count in profile
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No registered visits} =1{1 registered visit} other{{count} registered visits}}'**
  String registeredVisitsCount(int count);

  /// No description provided for @adminRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Access & requests'**
  String get adminRequestsTitle;

  /// No description provided for @adminRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Approve or deny accounts registered via form or external login'**
  String get adminRequestsSubtitle;

  /// No description provided for @noPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending access requests.'**
  String get noPendingRequests;

  /// No description provided for @requestsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load requests. Check Firestore rules.'**
  String get requestsLoadError;

  /// No description provided for @denyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get denyTooltip;

  /// No description provided for @allowTooltip.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get allowTooltip;

  /// No description provided for @accessApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Access approved'**
  String get accessApprovedTitle;

  /// No description provided for @accessDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Access denied'**
  String get accessDeniedTitle;

  /// No description provided for @accessApprovedMsg.
  ///
  /// In en, this message translates to:
  /// **'The account can now sign in to the system.'**
  String get accessApprovedMsg;

  /// No description provided for @accessDeniedMsg.
  ///
  /// In en, this message translates to:
  /// **'The request has been denied.'**
  String get accessDeniedMsg;

  /// No description provided for @decisionNotSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Decision not saved'**
  String get decisionNotSavedTitle;

  /// No description provided for @decisionNotSavedMsg.
  ///
  /// In en, this message translates to:
  /// **'Try again. If the issue persists, check administrator permissions.'**
  String get decisionNotSavedMsg;

  /// No description provided for @languageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Language & regional format'**
  String get languageSectionTitle;

  /// No description provided for @languageSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch UI language, dates, numbers, currency & RTL/LTR layout'**
  String get languageSectionSubtitle;

  /// No description provided for @languageSystemOption.
  ///
  /// In en, this message translates to:
  /// **'Device default'**
  String get languageSystemOption;

  /// No description provided for @languagePreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Live locale preview'**
  String get languagePreviewLabel;

  /// No description provided for @clinicPrefsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic preferences'**
  String get clinicPrefsTitle;

  /// No description provided for @clinicPrefsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your default branch for weather and visits'**
  String get clinicPrefsSubtitle;

  /// No description provided for @branchPrefix.
  ///
  /// In en, this message translates to:
  /// **'Branch {city}'**
  String branchPrefix(String city);

  /// No description provided for @monitorTitle.
  ///
  /// In en, this message translates to:
  /// **'APIs & Database Monitor'**
  String get monitorTitle;

  /// No description provided for @monitorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Real-time technical status of app integrations'**
  String get monitorSubtitle;

  /// No description provided for @monitorApi1.
  ///
  /// In en, this message translates to:
  /// **'API 1 · Doctors (RandomUser)'**
  String get monitorApi1;

  /// No description provided for @monitorApi2.
  ///
  /// In en, this message translates to:
  /// **'API 2 · Branch Weather (Open-Meteo)'**
  String get monitorApi2;

  /// No description provided for @monitorApi3.
  ///
  /// In en, this message translates to:
  /// **'API 3 · Peru Holidays (Nager.Date)'**
  String get monitorApi3;

  /// No description provided for @monitorLocalDb.
  ///
  /// In en, this message translates to:
  /// **'Local Persistence'**
  String get monitorLocalDb;

  /// No description provided for @monitorFirestore.
  ///
  /// In en, this message translates to:
  /// **'Firebase Firestore'**
  String get monitorFirestore;

  /// No description provided for @statusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get statusLive;

  /// No description provided for @statusSqliteCache.
  ///
  /// In en, this message translates to:
  /// **'SQLite Cache'**
  String get statusSqliteCache;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get statusSynced;

  /// No description provided for @statusPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pending} other{{count} pending}}'**
  String statusPendingCount(int count);

  /// No description provided for @statusRulesPending.
  ///
  /// In en, this message translates to:
  /// **'Pending / Rules'**
  String get statusRulesPending;

  /// No description provided for @syncFirebaseBtn.
  ///
  /// In en, this message translates to:
  /// **'Sync Firebase'**
  String get syncFirebaseBtn;

  /// No description provided for @refreshApisBtn.
  ///
  /// In en, this message translates to:
  /// **'Refresh APIs'**
  String get refreshApisBtn;

  /// No description provided for @securitySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Session & security'**
  String get securitySectionTitle;

  /// No description provided for @securitySectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Safely sign out on this device'**
  String get securitySectionSubtitle;

  /// No description provided for @securitySectionDesc.
  ///
  /// In en, this message translates to:
  /// **'Your locally saved appointments stay safe in SQLite and backed up in Firebase when synced.'**
  String get securitySectionDesc;

  /// No description provided for @syncCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync complete'**
  String get syncCompleteTitle;

  /// No description provided for @syncPartialTitle.
  ///
  /// In en, this message translates to:
  /// **'Partial sync'**
  String get syncPartialTitle;

  /// No description provided for @syncSummaryMsg.
  ///
  /// In en, this message translates to:
  /// **'SQLite & Firebase up to date. Uploaded: {uploaded} · Downloaded: {downloaded}.'**
  String syncSummaryMsg(int uploaded, int downloaded);

  /// No description provided for @apisUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'APIs updated'**
  String get apisUpdatedTitle;

  /// No description provided for @apisUpdatedMsg.
  ///
  /// In en, this message translates to:
  /// **'Specialists, branch weather and holiday calendar have been refreshed.'**
  String get apisUpdatedMsg;

  /// No description provided for @loadingSpecialistsTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading specialists'**
  String get loadingSpecialistsTitle;

  /// No description provided for @loadingSpecialistsMsg.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment while we fetch the medical directory.'**
  String get loadingSpecialistsMsg;

  /// No description provided for @apptConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Visit confirmed · {code}'**
  String apptConfirmedTitle(String code);

  /// No description provided for @savedDualMsg.
  ///
  /// In en, this message translates to:
  /// **'Saved in SQLite and synced with Firebase.'**
  String get savedDualMsg;

  /// No description provided for @savedLocalPendingMsg.
  ///
  /// In en, this message translates to:
  /// **'Saved locally in SQLite. Pending cloud sync.'**
  String get savedLocalPendingMsg;

  /// No description provided for @bookTitleNew.
  ///
  /// In en, this message translates to:
  /// **'Book consultation'**
  String get bookTitleNew;

  /// No description provided for @bookTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Reschedule visit'**
  String get bookTitleEdit;

  /// No description provided for @step1Title.
  ///
  /// In en, this message translates to:
  /// **'Step 1 · Specialist'**
  String get step1Title;

  /// No description provided for @changeSpecialistLabel.
  ///
  /// In en, this message translates to:
  /// **'Change specialist'**
  String get changeSpecialistLabel;

  /// No description provided for @step2Title.
  ///
  /// In en, this message translates to:
  /// **'Step 2 · Modality, date & time'**
  String get step2Title;

  /// No description provided for @step2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how and when you want to be seen'**
  String get step2Subtitle;

  /// No description provided for @selectedDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected date: {date}'**
  String selectedDateLabel(String date);

  /// No description provided for @calendarBtn.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarBtn;

  /// No description provided for @datePickerHelp.
  ///
  /// In en, this message translates to:
  /// **'Select appointment date'**
  String get datePickerHelp;

  /// No description provided for @cancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelBtn;

  /// No description provided for @chooseBtn.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get chooseBtn;

  /// No description provided for @holidayWarningBanner.
  ///
  /// In en, this message translates to:
  /// **'National holiday ({name}). In-person care subject to emergency schedule or video visit.'**
  String holidayWarningBanner(String name);

  /// No description provided for @availableSlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Available time slots'**
  String get availableSlotsTitle;

  /// No description provided for @step3Title.
  ///
  /// In en, this message translates to:
  /// **'Step 3 · Patient & clinical reason'**
  String get step3Title;

  /// No description provided for @step3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your contact details and coverage'**
  String get step3Subtitle;

  /// No description provided for @coverageTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Coverage type'**
  String get coverageTypeLabel;

  /// No description provided for @patientFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Patient full name'**
  String get patientFullNameLabel;

  /// No description provided for @patientNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter the patient name (at least 3 characters).'**
  String get patientNameError;

  /// No description provided for @patientPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact phone'**
  String get patientPhoneLabel;

  /// No description provided for @patientPhoneError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid contact number.'**
  String get patientPhoneError;

  /// No description provided for @quickReasonsLabel.
  ///
  /// In en, this message translates to:
  /// **'Common reasons (1 tap)'**
  String get quickReasonsLabel;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for visit'**
  String get reasonLabel;

  /// No description provided for @reasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Preventive checkup, blood pressure control'**
  String get reasonHint;

  /// No description provided for @reasonError.
  ///
  /// In en, this message translates to:
  /// **'Briefly describe the reason for your visit.'**
  String get reasonError;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Symptoms, allergies or notes (optional)'**
  String get notesLabel;

  /// No description provided for @estimatedCopayLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated copay ({coverage})'**
  String estimatedCopayLabel(String coverage);

  /// No description provided for @coverageDiscountBadge.
  ///
  /// In en, this message translates to:
  /// **'{discount} off'**
  String coverageDiscountBadge(String discount);

  /// No description provided for @savingDualBtn.
  ///
  /// In en, this message translates to:
  /// **'Saving to SQLite & Firebase...'**
  String get savingDualBtn;

  /// No description provided for @saveChangesBtn.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChangesBtn;

  /// No description provided for @confirmBookingBtn.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBookingBtn;

  /// No description provided for @slotOccupiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Slot unavailable'**
  String get slotOccupiedTitle;

  /// No description provided for @slotOccupiedMsg.
  ///
  /// In en, this message translates to:
  /// **'You already have an active visit with {doctor} on {date} at {slot}. Pick another time.'**
  String slotOccupiedMsg(String doctor, String date, String slot);

  /// No description provided for @couldNotSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not save'**
  String get couldNotSaveTitle;

  /// No description provided for @couldNotSaveMsg.
  ///
  /// In en, this message translates to:
  /// **'A problem occurred while saving the visit. Please try again.'**
  String get couldNotSaveMsg;

  /// No description provided for @quickReason1.
  ///
  /// In en, this message translates to:
  /// **'General checkup'**
  String get quickReason1;

  /// No description provided for @quickReason2.
  ///
  /// In en, this message translates to:
  /// **'Preventive control'**
  String get quickReason2;

  /// No description provided for @quickReason3.
  ///
  /// In en, this message translates to:
  /// **'Pain or discomfort'**
  String get quickReason3;

  /// No description provided for @quickReason4.
  ///
  /// In en, this message translates to:
  /// **'Lab results review'**
  String get quickReason4;

  /// No description provided for @quickReason5.
  ///
  /// In en, this message translates to:
  /// **'Prescription renewal'**
  String get quickReason5;

  /// No description provided for @detailAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical visit pass'**
  String get detailAppBarTitle;

  /// No description provided for @deleteApptTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete visit'**
  String get deleteApptTooltip;

  /// No description provided for @digitalPassHeader.
  ///
  /// In en, this message translates to:
  /// **'Digital pass · {code}'**
  String digitalPassHeader(String code);

  /// No description provided for @codeCopiedMsg.
  ///
  /// In en, this message translates to:
  /// **'Pass code copied to clipboard.'**
  String get codeCopiedMsg;

  /// No description provided for @holidayPillLabel.
  ///
  /// In en, this message translates to:
  /// **'Holiday: {name}'**
  String holidayPillLabel(String name);

  /// No description provided for @clinicalInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinical visit information'**
  String get clinicalInfoTitle;

  /// No description provided for @clinicalInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Details registered for your care'**
  String get clinicalInfoSubtitle;

  /// No description provided for @patientLabel.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get patientLabel;

  /// No description provided for @symptomsNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Symptoms or instructions'**
  String get symptomsNotesLabel;

  /// No description provided for @createdLabel.
  ///
  /// In en, this message translates to:
  /// **'Booked on'**
  String get createdLabel;

  /// No description provided for @dualBackupActive.
  ///
  /// In en, this message translates to:
  /// **'Dual backup active (SQLite + Firebase)'**
  String get dualBackupActive;

  /// No description provided for @pendingFirebaseBackup.
  ///
  /// In en, this message translates to:
  /// **'Saved in SQLite · Pending in Firebase'**
  String get pendingFirebaseBackup;

  /// No description provided for @actionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Available actions'**
  String get actionsTitle;

  /// No description provided for @actionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage or update the status of this visit'**
  String get actionsSubtitle;

  /// No description provided for @rescheduleEditBtn.
  ///
  /// In en, this message translates to:
  /// **'Reschedule / Edit'**
  String get rescheduleEditBtn;

  /// No description provided for @markCompletedBtn.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get markCompletedBtn;

  /// No description provided for @reactivateBtn.
  ///
  /// In en, this message translates to:
  /// **'Reactivate visit'**
  String get reactivateBtn;

  /// No description provided for @cancelVisitBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel visit'**
  String get cancelVisitBtn;

  /// No description provided for @statusUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Status updated'**
  String get statusUpdatedTitle;

  /// No description provided for @statusUpdatedCloudMsg.
  ///
  /// In en, this message translates to:
  /// **'The visit is now \"{status}\" and synced to Firebase.'**
  String statusUpdatedCloudMsg(String status);

  /// No description provided for @statusUpdatedLocalMsg.
  ///
  /// In en, this message translates to:
  /// **'The visit is now \"{status}\" in SQLite.'**
  String statusUpdatedLocalMsg(String status);

  /// No description provided for @apptRescheduledTitle.
  ///
  /// In en, this message translates to:
  /// **'Visit rescheduled'**
  String get apptRescheduledTitle;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete visit?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'This appointment will be removed from local SQLite and Firebase Firestore.'**
  String get deleteConfirmMsg;

  /// No description provided for @deleteBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteBtn;

  /// No description provided for @backBtn.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backBtn;

  /// No description provided for @deletedLocallyTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted locally'**
  String get deletedLocallyTitle;

  /// Localized appointment status using ICU select
  ///
  /// In en, this message translates to:
  /// **'{status, select, confirmada{Confirmed} pendiente{Pending} completada{Completed} cancelada{Cancelled} other{Confirmed}}'**
  String statusSelectLabel(String status);

  /// No description provided for @modalitySelectLabel.
  ///
  /// In en, this message translates to:
  /// **'{modality, select, presencial{In-person} teleconsulta{Video visit} other{In-person}}'**
  String modalitySelectLabel(String modality);

  /// No description provided for @modalitySelectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{modality, select, presencial{Care at clinic office} teleconsulta{Secure medical video call} other{Care at clinic office}}'**
  String modalitySelectSubtitle(String modality);

  /// No description provided for @coverageSelectLabel.
  ///
  /// In en, this message translates to:
  /// **'{coverage, select, particular{Self-pay} eps{EPS Insurance} privado{Private Insurance} other{Self-pay}}'**
  String coverageSelectLabel(String coverage);

  /// No description provided for @specialtySelectLabel.
  ///
  /// In en, this message translates to:
  /// **'{specialty, select, cardiologia{Cardiology} medicina_general{General Medicine} pediatria{Pediatrics} dermatologia{Dermatology} neurologia{Neurology} ginecologia{Gynecology} traumatologia{Orthopedics} oftalmologia{Ophthalmology} other{{specialty}}}'**
  String specialtySelectLabel(String specialty);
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
      <String>['ar', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
