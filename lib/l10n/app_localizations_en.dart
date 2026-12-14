// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MediSalud · Medical Appointments';

  @override
  String get appSubtitle => 'Cross-Platform Medical Appointments';

  @override
  String get brandBadge => 'MediSalud · Digital Clinic Network';

  @override
  String get brandTagline => 'MEDISALUD · MEDICAL APPOINTMENTS';

  @override
  String get loginHeadline => 'Your health,\nscheduled without waiting.';

  @override
  String get loginDescription =>
      'Book in-person consultations or video visits with verified specialists, automatic holiday checks, and SQLite + Firebase backup.';

  @override
  String get loginFeatureSpecialties =>
      '8 medical specialties with immediate time slots';

  @override
  String get loginFeatureWeather =>
      'Automatic holiday verification & clinic weather';

  @override
  String get loginFeatureSync =>
      'Local SQLite persistence & Firebase cloud sync';

  @override
  String get loginPreviewPass => 'Digital Pass · MS-4821';

  @override
  String get loginPreviewBranch => 'Cardiology · Miraflores Branch';

  @override
  String get loginPreviewSubtitle =>
      'In-person visit or secure video consultation';

  @override
  String get portalTitle => 'Patient Portal';

  @override
  String get portalSubtitle => 'Choose your secure sign-in method';

  @override
  String get methodEmail => 'Email';

  @override
  String get methodSms => 'SMS';

  @override
  String get methodWhatsapp => 'WhatsApp';

  @override
  String get emailLabel => 'Email address';

  @override
  String get invalidEmailError => 'Enter a valid email address.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get shortPasswordError => 'Use at least 6 characters.';

  @override
  String get nameLabel => 'Name';

  @override
  String get phoneIntlLabel => 'Mobile number with country code';

  @override
  String get otpCode6Label => '6-digit verification code';

  @override
  String get smsHint =>
      'Verification code is sent via TextBee through Apps Script.';

  @override
  String get whatsappHint =>
      'Verification code is sent automatically from the linked WhatsApp via GREEN-API.';

  @override
  String get signInBtn => 'Sign in';

  @override
  String get noAccountRegisterBtn => 'No account yet? Register here';

  @override
  String get continueGoogleBtn => 'Continue with Google';

  @override
  String get verifyCodeBtn => 'Verify code';

  @override
  String get sendSmsBtn => 'Send SMS';

  @override
  String get sendWhatsappBtn => 'Send code via WhatsApp';

  @override
  String get resendCodeBtn => 'Resend code';

  @override
  String get checkApprovalBtn => 'My access was approved · Check now';

  @override
  String get switchMethodBtn => 'Switch method / close verification';

  @override
  String get noticeUnderstood => 'Got it';

  @override
  String get logoutConfirmTitle => 'Sign out?';

  @override
  String get logoutConfirmMessage =>
      'Your session will be securely closed on this device.';

  @override
  String get logoutBtn => 'Sign out';

  @override
  String get stayBtn => 'Stay';

  @override
  String get goodbyeTitle => 'See you soon';

  @override
  String get goodbyeMessage => 'Signed out. You can sign in again anytime.';

  @override
  String get requestReviewTitle => 'Request under review';

  @override
  String get accessNoticeTitle => 'Access notice';

  @override
  String get couldNotContinueTitle => 'Could not continue';

  @override
  String get requestSubmittedTitle => 'Request submitted';

  @override
  String get requestSubmittedMessage =>
      'The principal administrator will review your registration. Keep the password you chose to sign in once approved.';

  @override
  String get codeSentTitle => 'Code sent';

  @override
  String get codeSentMessage =>
      'Check your messages and enter the code to continue.';

  @override
  String get phoneIntlError =>
      'Write the number in international format, for example +51987654321.';

  @override
  String get code6DigitsError => 'The code must have 6 digits.';

  @override
  String get welcomeSystemTitle => 'Welcome to MediSalud';

  @override
  String welcomeUserMessage(String name) {
    return 'Hello, $name. Your session is ready.';
  }

  @override
  String get welcomeGuestMessage =>
      'Your session is ready. You can continue now.';

  @override
  String get regTitle => 'Patient registration';

  @override
  String get regStepForm => 'Form';

  @override
  String get regStepVerify => 'Verification';

  @override
  String get regStepPassword => 'Password';

  @override
  String get regStepDone => 'Submitted';

  @override
  String get regFormInstructions =>
      'Complete the Google Form. We will send an 8-digit verification code to the email address you provide.';

  @override
  String get regFormEmailLabel => 'Form email address';

  @override
  String get regOpenFormBtn => 'Open Google Form';

  @override
  String get regAlreadySentBtn => 'I already submitted the form';

  @override
  String get regCheckEmailTitle => 'Check your email';

  @override
  String get regCheckEmailMsg =>
      'Enter the exact same email address you used in the form.';

  @override
  String regVerifyInstructions(String email) {
    return 'Enter the 8-digit code sent to $email.';
  }

  @override
  String get regCodeLabel => 'Verification code';

  @override
  String get regCode8DigitsError => 'Enter all 8 digits.';

  @override
  String get regBackToFormBtn => 'Back to form';

  @override
  String regPasswordInstructions(String name) {
    return 'Code confirmed for $name. Keep the generated password or create your own.';
  }

  @override
  String get regConfirmPasswordLabel => 'Confirm password';

  @override
  String get regPasswordsMismatch => 'Passwords do not match.';

  @override
  String get regUseGeneratedBtn => 'Use generated strong password';

  @override
  String get regCreateAccountBtn => 'Create account & request access';

  @override
  String get regPasswordLenError => 'Use at least 8 characters.';

  @override
  String get regPasswordMixError => 'Combine letters and numbers.';

  @override
  String regPasswordStrengthLabel(String level) {
    return 'Password strength: $level';
  }

  @override
  String get strengthWeak => 'Weak';

  @override
  String get strengthMedium => 'Medium';

  @override
  String get strengthStrong => 'Strong';

  @override
  String regAccountCreatedTitle(String firstName) {
    return 'Your account is ready, $firstName.';
  }

  @override
  String get regAccountCreatedDesc =>
      'The principal administrator will review your request. You will be able to sign in once access is approved.';

  @override
  String get regEmailLinkSentNote =>
      'We also sent a verification link to your email. Open it before signing in.';

  @override
  String get regCopyPasswordTooltip => 'Copy password';

  @override
  String get regPasswordCopiedTitle => 'Password copied';

  @override
  String get regPasswordCopiedMsg => 'Save it in a safe place.';

  @override
  String get regBackToLoginBtn => 'Back to sign in';

  @override
  String get navHome => 'Home';

  @override
  String get navDoctors => 'Doctors';

  @override
  String get navAppointments => 'My Visits';

  @override
  String get navHolidays => 'Holidays';

  @override
  String get navMenu => 'Menu';

  @override
  String get syncStatusSyncing => 'Syncing...';

  @override
  String syncStatusPending(int count) {
    return 'Sync ($count)';
  }

  @override
  String get syncStatusUpToDate => 'Synced';

  @override
  String get newAppointmentFab => 'New visit';

  @override
  String helloUser(String name) {
    return 'Hello, $name';
  }

  @override
  String get heroEmptySubtitle => 'Personal medical hub · Book in seconds';

  @override
  String heroNextAppointment(String when) {
    return 'Your next visit · $when';
  }

  @override
  String get viewPassBtn => 'View pass';

  @override
  String get bookConsultationBtn => 'Book visit';

  @override
  String get relativeToday => 'Today';

  @override
  String get relativeTomorrow => 'Tomorrow';

  @override
  String relativeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get specialtiesTitle => 'Medical specialties';

  @override
  String get specialtiesSubtitle =>
      'Tap a department to view doctors and schedules';

  @override
  String get seeAllBtn => 'See all';

  @override
  String get seeDoctorsArrow => 'View doctors →';

  @override
  String get weatherTitle => 'Branch weather & prevention';

  @override
  String get weatherSubtitle => 'Live data via Open-Meteo REST API';

  @override
  String get weatherRefreshTooltip => 'Refresh weather';

  @override
  String weatherHumidity(String percent) {
    return 'Humidity $percent';
  }

  @override
  String weatherUpdatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String get weatherLoading => 'Fetching current weather...';

  @override
  String weatherError(String city) {
    return 'Offline: unable to refresh weather for $city.';
  }

  @override
  String get weatherCondRain => 'Rainy conditions';

  @override
  String get weatherCondStorm => 'Thunderstorm alert';

  @override
  String get weatherCondFog => 'Dense fog';

  @override
  String get weatherCondCloudy => 'Partly cloudy';

  @override
  String get weatherCondClear => 'Clear sky';

  @override
  String get weatherAdviceRain =>
      'Bring an umbrella and consider a video visit if you have respiratory symptoms.';

  @override
  String get weatherAdviceStorm =>
      'Use caution when traveling to the branch; arrive 15 minutes early.';

  @override
  String weatherAdviceFog(String percent) {
    return 'High humidity ($percent). Dress warmly before heading to your visit.';
  }

  @override
  String weatherAdviceCool(String temp) {
    return 'Cool weather ($temp°C). Wear a light jacket for your commute.';
  }

  @override
  String get weatherAdviceStable =>
      'Stable weather conditions for arriving on time to your in-person visit.';

  @override
  String weatherAdviceWarm(String temp) {
    return 'Warm temperature ($temp°C). Stay hydrated before your appointment.';
  }

  @override
  String get weatherAdviceGreat =>
      'Great weather to attend your in-person appointment.';

  @override
  String get kpiTitle => 'Clinic account summary';

  @override
  String get kpiSubtitle => 'Real-time indicators of your bookings';

  @override
  String get kpiActiveVisits => 'Active visits';

  @override
  String get kpiCompleted => 'Completed';

  @override
  String get kpiSpecialists => 'Specialists';

  @override
  String get kpiPendingSync => 'Pending sync';

  @override
  String get upcomingTitle => 'Upcoming appointments';

  @override
  String get upcomingSubtitle => 'Tap a card to open your digital pass';

  @override
  String get historyBtn => 'History';

  @override
  String get emptyAgendaTitle => 'Your schedule is clear';

  @override
  String get emptyAgendaSubtitle =>
      'Pick a specialty above or tap \"New visit\" to book your consultation.';

  @override
  String get bookFirstBtn => 'Book first visit';

  @override
  String get doctorsDirectoryTitle => 'Specialists directory';

  @override
  String get doctorsLiveSubtitle =>
      'Connected to RandomUser API · SQLite backup';

  @override
  String get doctorsCacheSubtitle => 'Loaded from local SQLite cache';

  @override
  String get reloadDoctorsTooltip => 'Reload doctors';

  @override
  String get searchDoctorsHint => 'Doctor name, specialty or city...';

  @override
  String get filterAll => 'All';

  @override
  String get searchResultsTitle => 'Directory results';

  @override
  String get noMatchesTitle => 'No matches found';

  @override
  String get noMatchesSubtitle =>
      'Try clearing your search or choosing another specialty.';

  @override
  String get showAllBtn => 'Show all';

  @override
  String get availableBadge => 'Available';

  @override
  String yearsExperience(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years yrs exp.',
      one: '1 yr exp.',
    );
    return '$_temp0';
  }

  @override
  String get quickSlotsLabel => 'Quick slots (1 tap to book):';

  @override
  String get baseFeeLabel => 'Base fee';

  @override
  String get profileBtn => 'Profile';

  @override
  String get bookBtn => 'Book';

  @override
  String get doctorContactLabel => 'Clinic contact';

  @override
  String get slotsTapToBook => 'Available slots (tap one to book)';

  @override
  String scheduleConsultPrice(String price) {
    return 'Book visit · $price';
  }

  @override
  String doctorRatingLabel(String rating) {
    return '$rating rating';
  }

  @override
  String get myAppointmentsTitle => 'My medical visits';

  @override
  String get myAppointmentsSubtitle =>
      'Saved in SQLite and synced with Firebase';

  @override
  String get syncBtn => 'Sync';

  @override
  String get searchApptsHint => 'Search by doctor, code MS-XXXX or reason...';

  @override
  String allCountLabel(int count) {
    return 'All ($count)';
  }

  @override
  String get historySectionTitle => 'Visit history';

  @override
  String get emptyApptsTitle => 'No appointments yet';

  @override
  String get emptyFilterTitle => 'No visits match this filter';

  @override
  String get emptyApptsSubtitle =>
      'Book a visit to save it locally in SQLite and sync it to Firebase.';

  @override
  String get emptyFilterSubtitle =>
      'Clear the filter to view your full history.';

  @override
  String get bookVisitBtn => 'Book visit';

  @override
  String get cloudTag => 'Cloud';

  @override
  String get localTag => 'Local';

  @override
  String get holidayTag => 'Holiday';

  @override
  String get holidaysScheduleTitle => 'Holiday service hours';

  @override
  String get holidaysScheduleSubtitle =>
      'See how our branches operate on public holidays';

  @override
  String get holidaysUrgencyTitle => 'In-person emergency care';

  @override
  String get holidaysUrgencyDetail =>
      'Available 24/7 across all main clinic branches.';

  @override
  String get holidaysTeleTitle => 'Continuous medical teleconsultation';

  @override
  String get holidaysTeleDetail =>
      'Scheduled video consultations from 08:00 to 18:00.';

  @override
  String holidaysListTitle(int year) {
    return 'Peru national holidays ($year)';
  }

  @override
  String get holidaysLiveSubtitle =>
      'Official calendar via Nager.Date REST API';

  @override
  String get holidaysCacheSubtitle => 'Calendar from local SQLite cache';

  @override
  String get refreshHolidaysTooltip => 'Refresh holidays';

  @override
  String get emptyHolidaysTitle => 'No holidays loaded';

  @override
  String get emptyHolidaysSubtitle =>
      'Connect to the internet and tap refresh to query Nager.Date API.';

  @override
  String get retryBtn => 'Retry';

  @override
  String get holidayItemNote =>
      'Special schedule: 24h emergencies & video visits.';

  @override
  String get profileCardTitle => 'Patient profile';

  @override
  String get profileCardSubtitle => 'Authenticated and verified portal account';

  @override
  String get roleAdmin => 'Principal administrator';

  @override
  String get rolePatient => 'Active patient';

  @override
  String registeredVisitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registered visits',
      one: '1 registered visit',
      zero: 'No registered visits',
    );
    return '$_temp0';
  }

  @override
  String get adminRequestsTitle => 'Access & requests';

  @override
  String get adminRequestsSubtitle =>
      'Approve or deny accounts registered via form or external login';

  @override
  String get noPendingRequests => 'No pending access requests.';

  @override
  String get requestsLoadError =>
      'Could not load requests. Check Firestore rules.';

  @override
  String get denyTooltip => 'Deny';

  @override
  String get allowTooltip => 'Approve';

  @override
  String get accessApprovedTitle => 'Access approved';

  @override
  String get accessDeniedTitle => 'Access denied';

  @override
  String get accessApprovedMsg => 'The account can now sign in to the system.';

  @override
  String get accessDeniedMsg => 'The request has been denied.';

  @override
  String get decisionNotSavedTitle => 'Decision not saved';

  @override
  String get decisionNotSavedMsg =>
      'Try again. If the issue persists, check administrator permissions.';

  @override
  String get languageSectionTitle => 'Language & regional format';

  @override
  String get languageSectionSubtitle =>
      'Switch UI language, dates, numbers, currency & RTL/LTR layout';

  @override
  String get languageSystemOption => 'Device default';

  @override
  String get languagePreviewLabel => 'Live locale preview';

  @override
  String get clinicPrefsTitle => 'Clinic preferences';

  @override
  String get clinicPrefsSubtitle =>
      'Choose your default branch for weather and visits';

  @override
  String branchPrefix(String city) {
    return 'Branch $city';
  }

  @override
  String get monitorTitle => 'APIs & Database Monitor';

  @override
  String get monitorSubtitle =>
      'Real-time technical status of app integrations';

  @override
  String get monitorApi1 => 'API 1 · Doctors (RandomUser)';

  @override
  String get monitorApi2 => 'API 2 · Branch Weather (Open-Meteo)';

  @override
  String get monitorApi3 => 'API 3 · Peru Holidays (Nager.Date)';

  @override
  String get monitorLocalDb => 'Local Persistence';

  @override
  String get monitorFirestore => 'Firebase Firestore';

  @override
  String get statusLive => 'Live';

  @override
  String get statusSqliteCache => 'SQLite Cache';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusSynced => 'Synced';

  @override
  String statusPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
      one: '1 pending',
    );
    return '$_temp0';
  }

  @override
  String get statusRulesPending => 'Pending / Rules';

  @override
  String get syncFirebaseBtn => 'Sync Firebase';

  @override
  String get refreshApisBtn => 'Refresh APIs';

  @override
  String get securitySectionTitle => 'Session & security';

  @override
  String get securitySectionSubtitle => 'Safely sign out on this device';

  @override
  String get securitySectionDesc =>
      'Your locally saved appointments stay safe in SQLite and backed up in Firebase when synced.';

  @override
  String get syncCompleteTitle => 'Sync complete';

  @override
  String get syncPartialTitle => 'Partial sync';

  @override
  String syncSummaryMsg(int uploaded, int downloaded) {
    return 'SQLite & Firebase up to date. Uploaded: $uploaded · Downloaded: $downloaded.';
  }

  @override
  String get apisUpdatedTitle => 'APIs updated';

  @override
  String get apisUpdatedMsg =>
      'Specialists, branch weather and holiday calendar have been refreshed.';

  @override
  String get loadingSpecialistsTitle => 'Loading specialists';

  @override
  String get loadingSpecialistsMsg =>
      'Please wait a moment while we fetch the medical directory.';

  @override
  String apptConfirmedTitle(String code) {
    return 'Visit confirmed · $code';
  }

  @override
  String get savedDualMsg => 'Saved in SQLite and synced with Firebase.';

  @override
  String get savedLocalPendingMsg =>
      'Saved locally in SQLite. Pending cloud sync.';

  @override
  String get bookTitleNew => 'Book consultation';

  @override
  String get bookTitleEdit => 'Reschedule visit';

  @override
  String get step1Title => 'Step 1 · Specialist';

  @override
  String get changeSpecialistLabel => 'Change specialist';

  @override
  String get step2Title => 'Step 2 · Modality, date & time';

  @override
  String get step2Subtitle => 'Choose how and when you want to be seen';

  @override
  String selectedDateLabel(String date) {
    return 'Selected date: $date';
  }

  @override
  String get calendarBtn => 'Calendar';

  @override
  String get datePickerHelp => 'Select appointment date';

  @override
  String get cancelBtn => 'Cancel';

  @override
  String get chooseBtn => 'Select';

  @override
  String holidayWarningBanner(String name) {
    return 'National holiday ($name). In-person care subject to emergency schedule or video visit.';
  }

  @override
  String get availableSlotsTitle => 'Available time slots';

  @override
  String get step3Title => 'Step 3 · Patient & clinical reason';

  @override
  String get step3Subtitle => 'Complete your contact details and coverage';

  @override
  String get coverageTypeLabel => 'Coverage type';

  @override
  String get patientFullNameLabel => 'Patient full name';

  @override
  String get patientNameError =>
      'Enter the patient name (at least 3 characters).';

  @override
  String get patientPhoneLabel => 'Contact phone';

  @override
  String get patientPhoneError => 'Enter a valid contact number.';

  @override
  String get quickReasonsLabel => 'Common reasons (1 tap)';

  @override
  String get reasonLabel => 'Reason for visit';

  @override
  String get reasonHint => 'e.g. Preventive checkup, blood pressure control';

  @override
  String get reasonError => 'Briefly describe the reason for your visit.';

  @override
  String get notesLabel => 'Symptoms, allergies or notes (optional)';

  @override
  String estimatedCopayLabel(String coverage) {
    return 'Estimated copay ($coverage)';
  }

  @override
  String coverageDiscountBadge(String discount) {
    return '$discount off';
  }

  @override
  String get savingDualBtn => 'Saving to SQLite & Firebase...';

  @override
  String get saveChangesBtn => 'Save changes';

  @override
  String get confirmBookingBtn => 'Confirm booking';

  @override
  String get slotOccupiedTitle => 'Slot unavailable';

  @override
  String slotOccupiedMsg(String doctor, String date, String slot) {
    return 'You already have an active visit with $doctor on $date at $slot. Pick another time.';
  }

  @override
  String get couldNotSaveTitle => 'Could not save';

  @override
  String get couldNotSaveMsg =>
      'A problem occurred while saving the visit. Please try again.';

  @override
  String get quickReason1 => 'General checkup';

  @override
  String get quickReason2 => 'Preventive control';

  @override
  String get quickReason3 => 'Pain or discomfort';

  @override
  String get quickReason4 => 'Lab results review';

  @override
  String get quickReason5 => 'Prescription renewal';

  @override
  String get detailAppBarTitle => 'Medical visit pass';

  @override
  String get deleteApptTooltip => 'Delete visit';

  @override
  String digitalPassHeader(String code) {
    return 'Digital pass · $code';
  }

  @override
  String get codeCopiedMsg => 'Pass code copied to clipboard.';

  @override
  String holidayPillLabel(String name) {
    return 'Holiday: $name';
  }

  @override
  String get clinicalInfoTitle => 'Clinical visit information';

  @override
  String get clinicalInfoSubtitle => 'Details registered for your care';

  @override
  String get patientLabel => 'Patient';

  @override
  String get symptomsNotesLabel => 'Symptoms or instructions';

  @override
  String get createdLabel => 'Booked on';

  @override
  String get dualBackupActive => 'Dual backup active (SQLite + Firebase)';

  @override
  String get pendingFirebaseBackup => 'Saved in SQLite · Pending in Firebase';

  @override
  String get actionsTitle => 'Available actions';

  @override
  String get actionsSubtitle => 'Manage or update the status of this visit';

  @override
  String get rescheduleEditBtn => 'Reschedule / Edit';

  @override
  String get markCompletedBtn => 'Mark completed';

  @override
  String get reactivateBtn => 'Reactivate visit';

  @override
  String get cancelVisitBtn => 'Cancel visit';

  @override
  String get statusUpdatedTitle => 'Status updated';

  @override
  String statusUpdatedCloudMsg(String status) {
    return 'The visit is now \"$status\" and synced to Firebase.';
  }

  @override
  String statusUpdatedLocalMsg(String status) {
    return 'The visit is now \"$status\" in SQLite.';
  }

  @override
  String get apptRescheduledTitle => 'Visit rescheduled';

  @override
  String get deleteConfirmTitle => 'Delete visit?';

  @override
  String get deleteConfirmMsg =>
      'This appointment will be removed from local SQLite and Firebase Firestore.';

  @override
  String get deleteBtn => 'Delete';

  @override
  String get backBtn => 'Back';

  @override
  String get deletedLocallyTitle => 'Deleted locally';

  @override
  String statusSelectLabel(String status) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'confirmada': 'Confirmed',
        'pendiente': 'Pending',
        'completada': 'Completed',
        'cancelada': 'Cancelled',
        'other': 'Confirmed',
      },
    );
    return '$_temp0';
  }

  @override
  String modalitySelectLabel(String modality) {
    String _temp0 = intl.Intl.selectLogic(
      modality,
      {
        'presencial': 'In-person',
        'teleconsulta': 'Video visit',
        'other': 'In-person',
      },
    );
    return '$_temp0';
  }

  @override
  String modalitySelectSubtitle(String modality) {
    String _temp0 = intl.Intl.selectLogic(
      modality,
      {
        'presencial': 'Care at clinic office',
        'teleconsulta': 'Secure medical video call',
        'other': 'Care at clinic office',
      },
    );
    return '$_temp0';
  }

  @override
  String coverageSelectLabel(String coverage) {
    String _temp0 = intl.Intl.selectLogic(
      coverage,
      {
        'particular': 'Self-pay',
        'eps': 'EPS Insurance',
        'privado': 'Private Insurance',
        'other': 'Self-pay',
      },
    );
    return '$_temp0';
  }

  @override
  String specialtySelectLabel(String specialty) {
    String _temp0 = intl.Intl.selectLogic(
      specialty,
      {
        'cardiologia': 'Cardiology',
        'medicina_general': 'General Medicine',
        'pediatria': 'Pediatrics',
        'dermatologia': 'Dermatology',
        'neurologia': 'Neurology',
        'ginecologia': 'Gynecology',
        'traumatologia': 'Orthopedics',
        'oftalmologia': 'Ophthalmology',
        'other': '$specialty',
      },
    );
    return '$_temp0';
  }
}
