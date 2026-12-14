// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ميدي سالود · المواعيد الطبية';

  @override
  String get appSubtitle => 'مواعيد طبية متعددة المنصات';

  @override
  String get brandBadge => 'ميدي سالود · الشبكة الطبية الرقمية';

  @override
  String get brandTagline => 'MEDISALUD · المواعيد الطبية';

  @override
  String get loginHeadline => 'صحتك،\nبموعد فوري دون انتظار.';

  @override
  String get loginDescription =>
      'احجز استشارات حضورية أو عن بُعد مع أطباء معتمدين، مع فحص العطلات الرسمية ونسخ احتياطي في SQLite وFirebase.';

  @override
  String get loginFeatureSpecialties => '8 تخصصات طبية بمواعيد فورية';

  @override
  String get loginFeatureWeather => 'تحقق تلقائي من العطلات والطقس في الفرع';

  @override
  String get loginFeatureSync => 'تخزين محلي SQLite ومزامنة Firebase';

  @override
  String get loginPreviewPass => 'بطاقة رقمية · MS-4821';

  @override
  String get loginPreviewBranch => 'أمراض القلب · فرع ميرافلوريس';

  @override
  String get loginPreviewSubtitle => 'زيارة حضورية أو استشارة فيديو آمنة';

  @override
  String get portalTitle => 'بوابة المريض';

  @override
  String get portalSubtitle => 'اختر طريقة تسجيل الدخول الآمنة';

  @override
  String get methodEmail => 'البريد';

  @override
  String get methodSms => 'رسالة SMS';

  @override
  String get methodWhatsapp => 'واتساب';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get invalidEmailError => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get shortPasswordError => 'استخدم 6 أحرف على الأقل.';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get phoneIntlLabel => 'رقم الجوال مع رمز الدولة';

  @override
  String get otpCode6Label => 'رمز التحقق من 6 أرقام';

  @override
  String get smsHint => 'يتم إرسال الرمز عبر TextBee من خلال Apps Script.';

  @override
  String get whatsappHint =>
      'يتم إرسال الرمز تلقائيًا عبر واتساب المرتبط بـ GREEN-API.';

  @override
  String get signInBtn => 'تسجيل الدخول';

  @override
  String get noAccountRegisterBtn => 'ليس لديك حساب؟ سجل هنا';

  @override
  String get continueGoogleBtn => 'المتابعة باستخدام Google';

  @override
  String get verifyCodeBtn => 'تحقق من الرمز';

  @override
  String get sendSmsBtn => 'إرسال رسالة SMS';

  @override
  String get sendWhatsappBtn => 'إرسال الرمز عبر واتساب';

  @override
  String get resendCodeBtn => 'إعادة إرسال الرمز';

  @override
  String get checkApprovalBtn => 'تمت الموافقة على حسابي · تحقق الآن';

  @override
  String get switchMethodBtn => 'تغيير الطريقة / إغلاق التحقق';

  @override
  String get noticeUnderstood => 'حسناً';

  @override
  String get logoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get logoutConfirmMessage => 'سيتم إغلاق جلستك بأمان على هذا الجهاز.';

  @override
  String get logoutBtn => 'تسجيل الخروج';

  @override
  String get stayBtn => 'البقاء';

  @override
  String get goodbyeTitle => 'إلى اللقاء';

  @override
  String get goodbyeMessage =>
      'تم تسجيل الخروج. يمكنك الدخول مرة أخرى في أي وقت.';

  @override
  String get requestReviewTitle => 'الطلب قيد المراجعة';

  @override
  String get accessNoticeTitle => 'إشعار الوصول';

  @override
  String get couldNotContinueTitle => 'تعذر المتابعة';

  @override
  String get requestSubmittedTitle => 'تم إرسال الطلب';

  @override
  String get requestSubmittedMessage =>
      'سيراجع المسؤول الرئيسي تسجيلك. احتفظ بكلمة المرور لتسجيل الدخول بعد الموافقة.';

  @override
  String get codeSentTitle => 'تم إرسال الرمز';

  @override
  String get codeSentMessage => 'تحقق من رسائلك وأدخل الرمز للمتابعة.';

  @override
  String get phoneIntlError => 'أدخل الرقم بالصيغة الدولية، مثل +51987654321.';

  @override
  String get code6DigitsError => 'يجب أن يتكون الرمز من 6 أرقام.';

  @override
  String get welcomeSystemTitle => 'مرحباً بك في MediSalud';

  @override
  String welcomeUserMessage(String name) {
    return 'مرحباً $name. جلستك جاهزة الآن.';
  }

  @override
  String get welcomeGuestMessage => 'جلستك جاهزة. يمكنك المتابعة الآن.';

  @override
  String get regTitle => 'تسجيل المريض';

  @override
  String get regStepForm => 'النموذج';

  @override
  String get regStepVerify => 'التحقق';

  @override
  String get regStepPassword => 'كلمة المرور';

  @override
  String get regStepDone => 'تم الإرسال';

  @override
  String get regFormInstructions =>
      'أكمل نموذج Google. سنرسل رمز تحقق من 8 أرقام إلى البريد الذي تدخله.';

  @override
  String get regFormEmailLabel => 'بريد النموذج';

  @override
  String get regOpenFormBtn => 'فتح نموذج Google';

  @override
  String get regAlreadySentBtn => 'أرسلت النموذج بالفعل';

  @override
  String get regCheckEmailTitle => 'تحقق من البريد';

  @override
  String get regCheckEmailMsg =>
      'أدخل نفس البريد الإلكتروني المستخدم في النموذج.';

  @override
  String regVerifyInstructions(String email) {
    return 'أدخل الرمز المكون من 8 أرقام المرسل إلى $email.';
  }

  @override
  String get regCodeLabel => 'رمز التحقق';

  @override
  String get regCode8DigitsError => 'أدخل الأرقام الثمانية.';

  @override
  String get regBackToFormBtn => 'العودة إلى النموذج';

  @override
  String regPasswordInstructions(String name) {
    return 'تم تأكيد الرمز لـ $name. احتفظ بكلمة المرور المولدة أو أنشئ كلمة خاصة بك.';
  }

  @override
  String get regConfirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get regPasswordsMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get regUseGeneratedBtn => 'استخدام كلمة المرور الآمنة المولدة';

  @override
  String get regCreateAccountBtn => 'إنشاء الحساب وطلب الوصول';

  @override
  String get regPasswordLenError => 'استخدم 8 أحرف على الأقل.';

  @override
  String get regPasswordMixError => 'اجمع بين الحروف والأرقام.';

  @override
  String regPasswordStrengthLabel(String level) {
    return 'قوة كلمة المرور: $level';
  }

  @override
  String get strengthWeak => 'ضعيفة';

  @override
  String get strengthMedium => 'متوسطة';

  @override
  String get strengthStrong => 'قوية';

  @override
  String regAccountCreatedTitle(String firstName) {
    return 'حسابك جاهز، $firstName.';
  }

  @override
  String get regAccountCreatedDesc =>
      'سيراجع المسؤول طلبك. ستتمكن من تسجيل الدخول فور الموافقة.';

  @override
  String get regEmailLinkSentNote =>
      'أرسلنا أيضًا رابط تحقق إلى بريدك الإلكتروني. افتحه قبل تسجيل الدخول.';

  @override
  String get regCopyPasswordTooltip => 'نسخ كلمة المرور';

  @override
  String get regPasswordCopiedTitle => 'تم نسخ كلمة المرور';

  @override
  String get regPasswordCopiedMsg => 'احفظها في مكان آمن.';

  @override
  String get regBackToLoginBtn => 'العودة لتسجيل الدخول';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navDoctors => 'الأطباء';

  @override
  String get navAppointments => 'مواعيدي';

  @override
  String get navHolidays => 'العطلات';

  @override
  String get navMenu => 'القائمة';

  @override
  String get syncStatusSyncing => 'مزامنة...';

  @override
  String syncStatusPending(int count) {
    return 'مزامنة ($count)';
  }

  @override
  String get syncStatusUpToDate => 'مُحدّث';

  @override
  String get newAppointmentFab => 'موعد جديد';

  @override
  String helloUser(String name) {
    return 'مرحباً، $name';
  }

  @override
  String get heroEmptySubtitle => 'لوحتك الطبية الشخصية · احجز في ثوانٍ';

  @override
  String heroNextAppointment(String when) {
    return 'موعدك القادم · $when';
  }

  @override
  String get viewPassBtn => 'عرض البطاقة';

  @override
  String get bookConsultationBtn => 'حجز استشارة';

  @override
  String get relativeToday => 'اليوم';

  @override
  String get relativeTomorrow => 'غداً';

  @override
  String relativeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'خلال $days أيام',
      one: 'غداً',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String get specialtiesTitle => 'التخصصات الطبية';

  @override
  String get specialtiesSubtitle => 'اضغط على قسم لعرض الأطباء والمواعيد';

  @override
  String get seeAllBtn => 'عرض الكل';

  @override
  String get seeDoctorsArrow => 'عرض الأطباء ←';

  @override
  String get weatherTitle => 'الطقس والوقاية في الفرع';

  @override
  String get weatherSubtitle => 'بيانات مباشرة عبر Open-Meteo REST API';

  @override
  String get weatherRefreshTooltip => 'تحديث الطقس';

  @override
  String weatherHumidity(String percent) {
    return 'الرطوبة $percent';
  }

  @override
  String weatherUpdatedAt(String time) {
    return 'تم التحديث $time';
  }

  @override
  String get weatherLoading => 'جاري جلب الطقس الحالي...';

  @override
  String weatherError(String city) {
    return 'غير متصل: تعذر تحديث طقس $city.';
  }

  @override
  String get weatherCondRain => 'أمطار حالية';

  @override
  String get weatherCondStorm => 'عاصفة رعدية';

  @override
  String get weatherCondFog => 'ضباب كثيف';

  @override
  String get weatherCondCloudy => 'غائم جزئياً';

  @override
  String get weatherCondClear => 'سماء صافية';

  @override
  String get weatherAdviceRain =>
      'أحضر مظلة وفكر في الاستشارة عن بُعد إذا كنت تعاني من أعراض تنفسية.';

  @override
  String get weatherAdviceStorm =>
      'توخّ الحذر أثناء التوجه للفرع وصل قبل الموعد بـ 15 دقيقة.';

  @override
  String weatherAdviceFog(String percent) {
    return 'رطوبة مرتفعة ($percent). ارتدِ ملابس دافئة قبل الخروج.';
  }

  @override
  String weatherAdviceCool(String temp) {
    return 'طقس بارد ($temp°C). ارتدِ معطفاً خفيفاً.';
  }

  @override
  String get weatherAdviceStable =>
      'ظروف مستقرة للوصول في الوقت المحدد لموعدك الحضوري.';

  @override
  String weatherAdviceWarm(String temp) {
    return 'طقس دافئ ($temp°C). اشرب كمية كافية من الماء قبل الموعد.';
  }

  @override
  String get weatherAdviceGreat => 'طقس مثالي لحضور موعدك الطبي.';

  @override
  String get kpiTitle => 'ملخص حسابك الطبي';

  @override
  String get kpiSubtitle => 'مؤشرات فورية لحجوزاتك';

  @override
  String get kpiActiveVisits => 'مواعيد نشطة';

  @override
  String get kpiCompleted => 'مكتملة';

  @override
  String get kpiSpecialists => 'أطباء مختصون';

  @override
  String get kpiPendingSync => 'بانتظار المزامنة';

  @override
  String get upcomingTitle => 'المواعيد القادمة';

  @override
  String get upcomingSubtitle => 'اضغط على البطاقة لفتح التذكرة الرقمية';

  @override
  String get historyBtn => 'السجل';

  @override
  String get emptyAgendaTitle => 'جدولك فارغ حالياً';

  @override
  String get emptyAgendaSubtitle =>
      'اختر تخصصاً أعلاه أو اضغط \"موعد جديد\" للحجز.';

  @override
  String get bookFirstBtn => 'احجز أول موعد';

  @override
  String get doctorsDirectoryTitle => 'دليل الأطباء المختصين';

  @override
  String get doctorsLiveSubtitle =>
      'متصل بـ RandomUser API · نسخ احتياطي SQLite';

  @override
  String get doctorsCacheSubtitle => 'محمّل من ذاكرة SQLite المحلية';

  @override
  String get reloadDoctorsTooltip => 'تحديث الأطباء';

  @override
  String get searchDoctorsHint => 'اسم الطبيب أو التخصص أو المدينة...';

  @override
  String get filterAll => 'الكل';

  @override
  String get searchResultsTitle => 'نتائج الدليل';

  @override
  String get noMatchesTitle => 'لا توجد نتائج مطابقة';

  @override
  String get noMatchesSubtitle => 'جرّب مسح البحث أو اختيار تخصص آخر.';

  @override
  String get showAllBtn => 'عرض الكل';

  @override
  String get availableBadge => 'متاح';

  @override
  String yearsExperience(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years سنوات خبرة',
      one: 'سنة خبرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get quickSlotsLabel => 'مواعيد سريعة (لمسة واحدة للحجز):';

  @override
  String get baseFeeLabel => 'التكلفة الأساسية';

  @override
  String get profileBtn => 'الملف';

  @override
  String get bookBtn => 'حجز';

  @override
  String get doctorContactLabel => 'تواصل العيادة';

  @override
  String get slotsTapToBook => 'الأوقات المتاحة (اضغط للحجز)';

  @override
  String scheduleConsultPrice(String price) {
    return 'حجز الموعد · $price';
  }

  @override
  String doctorRatingLabel(String rating) {
    return 'تقييم $rating';
  }

  @override
  String get myAppointmentsTitle => 'مواعيدي الطبية';

  @override
  String get myAppointmentsSubtitle => 'محفوظة في SQLite ومتزامنة مع Firebase';

  @override
  String get syncBtn => 'مزامنة';

  @override
  String get searchApptsHint => 'ابحث بالطبيب أو رمز MS-XXXX أو السبب...';

  @override
  String allCountLabel(int count) {
    return 'الكل ($count)';
  }

  @override
  String get historySectionTitle => 'سجل الاستشارات';

  @override
  String get emptyApptsTitle => 'لا توجد مواعيد مسجلة بعد';

  @override
  String get emptyFilterTitle => 'لا توجد مواعيد تطابق الفلتر';

  @override
  String get emptyApptsSubtitle =>
      'احجز موعداً لحفظه محلياً في SQLite ومزامنته مع Firebase.';

  @override
  String get emptyFilterSubtitle => 'امسح الفلتر لعرض كامل السجل.';

  @override
  String get bookVisitBtn => 'حجز موعد';

  @override
  String get cloudTag => 'سحابي';

  @override
  String get localTag => 'محلي';

  @override
  String get holidayTag => 'عطلة';

  @override
  String get holidaysScheduleTitle => 'ساعات العمل في العطلات';

  @override
  String get holidaysScheduleSubtitle =>
      'تعرّف على أوقات عمل الفروع في الأعياد';

  @override
  String get holidaysUrgencyTitle => 'رعاية الطوارئ الحضورية';

  @override
  String get holidaysUrgencyDetail =>
      'متاحة على مدار 24 ساعة في جميع الفروع الرئيسية.';

  @override
  String get holidaysTeleTitle => 'الاستشارة الطبية عن بُعد';

  @override
  String get holidaysTeleDetail => 'استشارات فيديو مجدولة من 08:00 إلى 18:00.';

  @override
  String holidaysListTitle(int year) {
    return 'العطلات الرسمية في بيرو ($year)';
  }

  @override
  String get holidaysLiveSubtitle => 'التقويم الرسمي عبر Nager.Date REST API';

  @override
  String get holidaysCacheSubtitle => 'التقويم من ذاكرة SQLite المحلية';

  @override
  String get refreshHolidaysTooltip => 'تحديث العطلات';

  @override
  String get emptyHolidaysTitle => 'لا توجد عطلات محمّلة';

  @override
  String get emptyHolidaysSubtitle =>
      'اتصل بالإنترنت واضغط تحديث للاستعلام من Nager.Date API.';

  @override
  String get retryBtn => 'إعادة المحاولة';

  @override
  String get holidayItemNote => 'دوام خاص: طوارئ 24 ساعة واستشارات فيديو.';

  @override
  String get profileCardTitle => 'ملف المريض';

  @override
  String get profileCardSubtitle => 'حساب موثق ومعتمد في البوابة';

  @override
  String get roleAdmin => 'المسؤول الرئيسي';

  @override
  String get rolePatient => 'مريض نشط';

  @override
  String registeredVisitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مواعيد مسجلة',
      one: 'موعد واحد مسجل',
      zero: 'لا توجد مواعيد مسجلة',
    );
    return '$_temp0';
  }

  @override
  String get adminRequestsTitle => 'الصلاحيات والطلبات';

  @override
  String get adminRequestsSubtitle => 'وافق على الحسابات المسجلة أو ارفضها';

  @override
  String get noPendingRequests => 'لا توجد طلبات معلقة.';

  @override
  String get requestsLoadError =>
      'تعذر تحميل الطلبات. تحقق من قواعد Firestore.';

  @override
  String get denyTooltip => 'رفض';

  @override
  String get allowTooltip => 'سماح';

  @override
  String get accessApprovedTitle => 'تمت الموافقة';

  @override
  String get accessDeniedTitle => 'تم رفض الوصول';

  @override
  String get accessApprovedMsg => 'يمكن للحساب الآن تسجيل الدخول إلى النظام.';

  @override
  String get accessDeniedMsg => 'تم رفض الطلب.';

  @override
  String get decisionNotSavedTitle => 'لم يُحفظ القرار';

  @override
  String get decisionNotSavedMsg => 'حاول مجدداً أو تحقق من صلاحيات المسؤول.';

  @override
  String get languageSectionTitle => 'اللغة والتنسيق الإقليمي';

  @override
  String get languageSectionSubtitle =>
      'تبديل لغة الواجهة والتواريخ والأرقام والعملات واتجاه RTL/LTR';

  @override
  String get languageSystemOption => 'لغة الجهاز الافتراضية';

  @override
  String get languagePreviewLabel => 'معاينة حية للتنسيق';

  @override
  String get clinicPrefsTitle => 'تفضيلات العيادة';

  @override
  String get clinicPrefsSubtitle => 'اختر فرعك المفضل للطقس والمواعيد';

  @override
  String branchPrefix(String city) {
    return 'فرع $city';
  }

  @override
  String get monitorTitle => 'مراقب الواجهات وقواعد البيانات';

  @override
  String get monitorSubtitle => 'الحالة التقنية الفورية لتكاملات التطبيق';

  @override
  String get monitorApi1 => 'API 1 · الأطباء (RandomUser)';

  @override
  String get monitorApi2 => 'API 2 · طقس الفرع (Open-Meteo)';

  @override
  String get monitorApi3 => 'API 3 · عطلات بيرو (Nager.Date)';

  @override
  String get monitorLocalDb => 'التخزين المحلي';

  @override
  String get monitorFirestore => 'Firebase Firestore';

  @override
  String get statusLive => 'مباشر';

  @override
  String get statusSqliteCache => 'ذاكرة SQLite';

  @override
  String get statusOffline => 'غير متصل';

  @override
  String get statusSynced => 'متزامن';

  @override
  String statusPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قيد الانتظار',
      one: '1 قيد الانتظار',
    );
    return '$_temp0';
  }

  @override
  String get statusRulesPending => 'معلق / صلاحيات';

  @override
  String get syncFirebaseBtn => 'مزامنة Firebase';

  @override
  String get refreshApisBtn => 'تحديث الواجهات';

  @override
  String get securitySectionTitle => 'الجلسة والأمان';

  @override
  String get securitySectionSubtitle => 'أغلق جلستك بأمان على هذا الجهاز';

  @override
  String get securitySectionDesc =>
      'تظل مواعيدك المحلية محفوظة بأمان في SQLite ومدعومة في Firebase عند المزامنة.';

  @override
  String get syncCompleteTitle => 'اكتملت المزامنة';

  @override
  String get syncPartialTitle => 'مزامنة جزئية';

  @override
  String syncSummaryMsg(int uploaded, int downloaded) {
    return 'SQLite وFirebase محدّثان. المرفوع: $uploaded · المحمّل: $downloaded.';
  }

  @override
  String get apisUpdatedTitle => 'تم تحديث الواجهات';

  @override
  String get apisUpdatedMsg => 'تم تحديث قائمة الأطباء والطقس وتقويم العطلات.';

  @override
  String get loadingSpecialistsTitle => 'جاري تحميل المختصين';

  @override
  String get loadingSpecialistsMsg => 'يرجى الانتظار ريثما نجلب الدليل الطبي.';

  @override
  String apptConfirmedTitle(String code) {
    return 'تم تأكيد الموعد · $code';
  }

  @override
  String get savedDualMsg => 'تم الحفظ في SQLite والمزامنة مع Firebase.';

  @override
  String get savedLocalPendingMsg =>
      'تم الحفظ محلياً في SQLite. بانتظار المزامنة.';

  @override
  String get bookTitleNew => 'حجز استشارة';

  @override
  String get bookTitleEdit => 'إعادة جدولة الموعد';

  @override
  String get step1Title => 'الخطوة 1 · الطبيب المختص';

  @override
  String get changeSpecialistLabel => 'تغيير الطبيب';

  @override
  String get step2Title => 'الخطوة 2 · النوع والتاريخ والوقت';

  @override
  String get step2Subtitle => 'اختر طريقة وموعد الاستشارة';

  @override
  String selectedDateLabel(String date) {
    return 'التاريخ المختار: $date';
  }

  @override
  String get calendarBtn => 'التقويم';

  @override
  String get datePickerHelp => 'اختر تاريخ الموعد';

  @override
  String get cancelBtn => 'إلغاء';

  @override
  String get chooseBtn => 'اختيار';

  @override
  String holidayWarningBanner(String name) {
    return 'عطلة رسمية ($name). تخضع الزيارة الحضورية لجدول الطوارئ أو الاستشارة عن بُعد.';
  }

  @override
  String get availableSlotsTitle => 'الأوقات المتاحة';

  @override
  String get step3Title => 'الخطوة 3 · المريض وسبب الزيارة';

  @override
  String get step3Subtitle => 'أكمل بيانات التواصل والتغطية التأمينية';

  @override
  String get coverageTypeLabel => 'نوع التغطية';

  @override
  String get patientFullNameLabel => 'الاسم الكامل للمريض';

  @override
  String get patientNameError => 'أدخل اسم المريض (3 أحرف على الأقل).';

  @override
  String get patientPhoneLabel => 'هاتف التواصل';

  @override
  String get patientPhoneError => 'أدخل رقم تواصل صحيحاً.';

  @override
  String get quickReasonsLabel => 'أسباب شائعة (لمسة واحدة)';

  @override
  String get reasonLabel => 'سبب الاستشارة';

  @override
  String get reasonHint => 'مثال: فحص وقائي، متابعة الضغط';

  @override
  String get reasonError => 'صف بإيجاز سبب الموعد.';

  @override
  String get notesLabel => 'الأعراض أو الحساسية أو ملاحظات (اختياري)';

  @override
  String estimatedCopayLabel(String coverage) {
    return 'التكلفة التقديرية ($coverage)';
  }

  @override
  String coverageDiscountBadge(String discount) {
    return 'خصم $discount';
  }

  @override
  String get savingDualBtn => 'جاري الحفظ في SQLite وFirebase...';

  @override
  String get saveChangesBtn => 'حفظ التغييرات';

  @override
  String get confirmBookingBtn => 'تأكيد الحجز';

  @override
  String get slotOccupiedTitle => 'الموعد محجوز';

  @override
  String slotOccupiedMsg(String doctor, String date, String slot) {
    return 'لديك بالفعل موعد نشط مع $doctor في $date الساعة $slot. اختر وقتاً آخر.';
  }

  @override
  String get couldNotSaveTitle => 'تعذر الحفظ';

  @override
  String get couldNotSaveMsg => 'حدثت مشكلة أثناء حفظ الموعد. حاول مجدداً.';

  @override
  String get quickReason1 => 'فحص عام';

  @override
  String get quickReason2 => 'متابعة وقائية';

  @override
  String get quickReason3 => 'ألم أو انزعاج';

  @override
  String get quickReason4 => 'قراءة التحاليل';

  @override
  String get quickReason5 => 'تجديد الوصفة';

  @override
  String get detailAppBarTitle => 'بطاقة الموعد الطبي';

  @override
  String get deleteApptTooltip => 'حذف الموعد';

  @override
  String digitalPassHeader(String code) {
    return 'البطاقة الرقمية · $code';
  }

  @override
  String get codeCopiedMsg => 'تم نسخ رمز الموعد.';

  @override
  String holidayPillLabel(String name) {
    return 'عطلة: $name';
  }

  @override
  String get clinicalInfoTitle => 'المعلومات السريرية للموعد';

  @override
  String get clinicalInfoSubtitle => 'البيانات المسجلة لرعايتك';

  @override
  String get patientLabel => 'المريض';

  @override
  String get symptomsNotesLabel => 'الأعراض أو التعليمات';

  @override
  String get createdLabel => 'تاريخ التسجيل';

  @override
  String get dualBackupActive => 'النسخ المزدوج نشط (SQLite + Firebase)';

  @override
  String get pendingFirebaseBackup => 'محفوظ في SQLite · بانتظار Firebase';

  @override
  String get actionsTitle => 'الإجراءات المتاحة';

  @override
  String get actionsSubtitle => 'إدارة أو تحديث حالة هذا الموعد';

  @override
  String get rescheduleEditBtn => 'إعادة جدولة / تعديل';

  @override
  String get markCompletedBtn => 'تحديد كمكتمل';

  @override
  String get reactivateBtn => 'إعادة تفعيل الموعد';

  @override
  String get cancelVisitBtn => 'إلغاء الموعد';

  @override
  String get statusUpdatedTitle => 'تم تحديث الحالة';

  @override
  String statusUpdatedCloudMsg(String status) {
    return 'أصبحت الحالة \"$status\" وتمت مزامنتها مع Firebase.';
  }

  @override
  String statusUpdatedLocalMsg(String status) {
    return 'أصبحت الحالة \"$status\" في SQLite.';
  }

  @override
  String get apptRescheduledTitle => 'تمت إعادة جدولة الموعد';

  @override
  String get deleteConfirmTitle => 'حذف الموعد؟';

  @override
  String get deleteConfirmMsg =>
      'سيتم حذف هذا الموعد من SQLite وFirebase Firestore.';

  @override
  String get deleteBtn => 'حذف';

  @override
  String get backBtn => 'رجوع';

  @override
  String get deletedLocallyTitle => 'تم الحذف محلياً';

  @override
  String statusSelectLabel(String status) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'confirmada': 'مؤكد',
        'pendiente': 'قيد الانتظار',
        'completada': 'مكتمل',
        'cancelada': 'ملغى',
        'other': 'مؤكد',
      },
    );
    return '$_temp0';
  }

  @override
  String modalitySelectLabel(String modality) {
    String _temp0 = intl.Intl.selectLogic(
      modality,
      {
        'presencial': 'حضوري',
        'teleconsulta': 'استشارة عن بُعد',
        'other': 'حضوري',
      },
    );
    return '$_temp0';
  }

  @override
  String modalitySelectSubtitle(String modality) {
    String _temp0 = intl.Intl.selectLogic(
      modality,
      {
        'presencial': 'رعاية في العيادة الطبية',
        'teleconsulta': 'مكالمة فيديو طبية آمنة',
        'other': 'رعاية في العيادة الطبية',
      },
    );
    return '$_temp0';
  }

  @override
  String coverageSelectLabel(String coverage) {
    String _temp0 = intl.Intl.selectLogic(
      coverage,
      {
        'particular': 'حساب خاص',
        'eps': 'تأمين EPS',
        'privado': 'تأمين خاص',
        'other': 'حساب خاص',
      },
    );
    return '$_temp0';
  }

  @override
  String specialtySelectLabel(String specialty) {
    String _temp0 = intl.Intl.selectLogic(
      specialty,
      {
        'cardiologia': 'أمراض القلب',
        'medicina_general': 'الطب العام',
        'pediatria': 'طب الأطفال',
        'dermatologia': 'الأمراض الجلدية',
        'neurologia': 'طب الأعصاب',
        'ginecologia': 'أمراض النساء',
        'traumatologia': 'جراحة العظام',
        'oftalmologia': 'طب العيون',
        'other': '$specialty',
      },
    );
    return '$_temp0';
  }
}
