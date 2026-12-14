// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'MediSalud · Citas Médicas';

  @override
  String get appSubtitle => 'Citas Médicas Multiplataforma';

  @override
  String get brandBadge => 'MediSalud · Red Clínica Digital';

  @override
  String get brandTagline => 'MEDISALUD · CITAS MÉDICAS';

  @override
  String get loginHeadline => 'Tu salud,\nagendada sin esperas.';

  @override
  String get loginDescription =>
      'Reserva consultas presenciales o por teleconsulta con especialistas verificados, validación de feriados y respaldo en SQLite + Firebase.';

  @override
  String get loginFeatureSpecialties =>
      '8 especialidades médicas con horarios inmediatos';

  @override
  String get loginFeatureWeather =>
      'Control automático de feriados y clima en sede';

  @override
  String get loginFeatureSync =>
      'Persistencia local SQLite y sincronización Firebase';

  @override
  String get loginPreviewPass => 'Pase digital · MS-4821';

  @override
  String get loginPreviewBranch => 'Cardiología · Sede Miraflores';

  @override
  String get loginPreviewSubtitle => 'Atención presencial o videoconsulta';

  @override
  String get portalTitle => 'Portal del Paciente';

  @override
  String get portalSubtitle => 'Elige tu método seguro de ingreso';

  @override
  String get methodEmail => 'Correo';

  @override
  String get methodSms => 'SMS';

  @override
  String get methodWhatsapp => 'WhatsApp';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get invalidEmailError => 'Escribe un correo válido.';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get shortPasswordError => 'Usa al menos 6 caracteres.';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get phoneIntlLabel => 'Celular con prefijo internacional';

  @override
  String get otpCode6Label => 'Código de 6 dígitos';

  @override
  String get smsHint => 'El código se envía con TextBee mediante Apps Script.';

  @override
  String get whatsappHint =>
      'El código se envía automáticamente desde el WhatsApp vinculado con GREEN-API.';

  @override
  String get signInBtn => 'Iniciar sesión';

  @override
  String get noAccountRegisterBtn => '¿No tienes cuenta? Regístrate aquí';

  @override
  String get continueGoogleBtn => 'Continuar con Google';

  @override
  String get verifyCodeBtn => 'Verificar código';

  @override
  String get sendSmsBtn => 'Enviar SMS';

  @override
  String get sendWhatsappBtn => 'Enviar código por WhatsApp';

  @override
  String get resendCodeBtn => 'Reenviar código';

  @override
  String get checkApprovalBtn => 'Ya aprobaron mi acceso · comprobar';

  @override
  String get switchMethodBtn => 'Cambiar de método / cerrar verificación';

  @override
  String get noticeUnderstood => 'Entendido';

  @override
  String get logoutConfirmTitle => '¿Cerrar sesión?';

  @override
  String get logoutConfirmMessage =>
      'Tu sesión se cerrará de forma segura en este dispositivo.';

  @override
  String get logoutBtn => 'Cerrar sesión';

  @override
  String get stayBtn => 'Quedarme';

  @override
  String get goodbyeTitle => 'Hasta pronto';

  @override
  String get goodbyeMessage =>
      'Sesión cerrada. Ya puedes volver a iniciar sesión.';

  @override
  String get requestReviewTitle => 'Solicitud en revisión';

  @override
  String get accessNoticeTitle => 'Aviso de acceso';

  @override
  String get couldNotContinueTitle => 'No se pudo continuar';

  @override
  String get requestSubmittedTitle => 'Solicitud enviada';

  @override
  String get requestSubmittedMessage =>
      'El administrador principal revisará tu registro. Guarda la contraseña que elegiste para usarla cuando autoricen tu acceso.';

  @override
  String get codeSentTitle => 'Código enviado';

  @override
  String get codeSentMessage =>
      'Revisa tus mensajes e introduce el código para continuar.';

  @override
  String get phoneIntlError =>
      'Escribe el número en formato internacional, por ejemplo +51987654321.';

  @override
  String get code6DigitsError => 'El código debe tener 6 dígitos.';

  @override
  String get welcomeSystemTitle => 'Bienvenido al sistema';

  @override
  String welcomeUserMessage(String name) {
    return 'Hola, $name. Tu sesión está lista.';
  }

  @override
  String get welcomeGuestMessage =>
      'Tu sesión está lista. Ya puedes continuar.';

  @override
  String get regTitle => 'Registro de paciente';

  @override
  String get regStepForm => 'Formulario';

  @override
  String get regStepVerify => 'Verificación';

  @override
  String get regStepPassword => 'Tu contraseña';

  @override
  String get regStepDone => 'Solicitud enviada';

  @override
  String get regFormInstructions =>
      'Completa el formulario de Google. Te enviaremos un código de verificación de 8 dígitos al correo que indiques.';

  @override
  String get regFormEmailLabel => 'Correo del formulario';

  @override
  String get regOpenFormBtn => 'Abrir formulario de Google';

  @override
  String get regAlreadySentBtn => 'Ya envié el formulario';

  @override
  String get regCheckEmailTitle => 'Revisa el correo';

  @override
  String get regCheckEmailMsg =>
      'Escribe el mismo correo que usarás en el formulario.';

  @override
  String regVerifyInstructions(String email) {
    return 'Escribe el código de 8 dígitos que llegó a $email.';
  }

  @override
  String get regCodeLabel => 'Código de verificación';

  @override
  String get regCode8DigitsError => 'Ingresa los 8 dígitos.';

  @override
  String get regBackToFormBtn => 'Volver al formulario';

  @override
  String regPasswordInstructions(String name) {
    return 'Código confirmado para $name. Acepta la contraseña generada o escribe una propia.';
  }

  @override
  String get regConfirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get regPasswordsMismatch => 'Las contraseñas no coinciden.';

  @override
  String get regUseGeneratedBtn => 'Usar contraseña segura generada';

  @override
  String get regCreateAccountBtn => 'Crear cuenta y solicitar acceso';

  @override
  String get regPasswordLenError => 'Usa al menos 8 caracteres.';

  @override
  String get regPasswordMixError => 'Combina letras y números.';

  @override
  String regPasswordStrengthLabel(String level) {
    return 'Seguridad de contraseña: $level';
  }

  @override
  String get strengthWeak => 'Débil';

  @override
  String get strengthMedium => 'Media';

  @override
  String get strengthStrong => 'Fuerte';

  @override
  String regAccountCreatedTitle(String firstName) {
    return 'Tu cuenta está creada, $firstName.';
  }

  @override
  String get regAccountCreatedDesc =>
      'El administrador principal revisará tu solicitud. Podrás iniciar sesión cuando autorice tu acceso.';

  @override
  String get regEmailLinkSentNote =>
      'También enviamos un enlace de verificación al correo. Ábrelo para completar la validación antes de iniciar sesión.';

  @override
  String get regCopyPasswordTooltip => 'Copiar contraseña';

  @override
  String get regPasswordCopiedTitle => 'Contraseña copiada';

  @override
  String get regPasswordCopiedMsg => 'Guárdala en un lugar seguro.';

  @override
  String get regBackToLoginBtn => 'Volver al inicio de sesión';

  @override
  String get navHome => 'Inicio';

  @override
  String get navDoctors => 'Médicos';

  @override
  String get navAppointments => 'Mis Citas';

  @override
  String get navHolidays => 'Feriados';

  @override
  String get navMenu => 'Menú';

  @override
  String get syncStatusSyncing => 'Sync...';

  @override
  String syncStatusPending(int count) {
    return 'Sync ($count)';
  }

  @override
  String get syncStatusUpToDate => 'Al día';

  @override
  String get newAppointmentFab => 'Nueva cita';

  @override
  String helloUser(String name) {
    return 'Hola, $name';
  }

  @override
  String get heroEmptySubtitle => 'Panel médico personal · Reserva en segundos';

  @override
  String heroNextAppointment(String when) {
    return 'Tu próxima consulta · $when';
  }

  @override
  String get viewPassBtn => 'Ver pase';

  @override
  String get bookConsultationBtn => 'Agendar consulta';

  @override
  String get relativeToday => 'Hoy';

  @override
  String get relativeTomorrow => 'Mañana';

  @override
  String relativeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'En $days días',
      one: 'Mañana',
      zero: 'Hoy',
    );
    return '$_temp0';
  }

  @override
  String get specialtiesTitle => 'Especialidades médicas';

  @override
  String get specialtiesSubtitle => 'Toca un área para ver médicos y horarios';

  @override
  String get seeAllBtn => 'Ver todas';

  @override
  String get seeDoctorsArrow => 'Ver médicos →';

  @override
  String get weatherTitle => 'Clima y prevención en sede';

  @override
  String get weatherSubtitle => 'Datos en vivo vía Open-Meteo REST API';

  @override
  String get weatherRefreshTooltip => 'Actualizar clima';

  @override
  String weatherHumidity(String percent) {
    return 'Humedad $percent';
  }

  @override
  String weatherUpdatedAt(String time) {
    return 'Actualizado $time';
  }

  @override
  String get weatherLoading => 'Consultando clima actual...';

  @override
  String weatherError(String city) {
    return 'Sin conexión para actualizar clima de $city.';
  }

  @override
  String get weatherCondRain => 'Lluvia en curso';

  @override
  String get weatherCondStorm => 'Tormenta eléctrica';

  @override
  String get weatherCondFog => 'Neblina densa';

  @override
  String get weatherCondCloudy => 'Parcialmente nublado';

  @override
  String get weatherCondClear => 'Cielo despejado';

  @override
  String get weatherAdviceRain =>
      'Lleva paraguas y considera teleconsulta si tienes síntomas respiratorios.';

  @override
  String get weatherAdviceStorm =>
      'Precaución al trasladarte a la sede; llega con 15 minutos de margen.';

  @override
  String weatherAdviceFog(String percent) {
    return 'Humedad alta ($percent). Abrígate bien al salir hacia tu consulta.';
  }

  @override
  String weatherAdviceCool(String temp) {
    return 'Clima fresco ($temp°C). Usa abrigo ligero para el traslado.';
  }

  @override
  String get weatherAdviceStable =>
      'Condiciones estables para acudir puntualmente a tu cita presencial.';

  @override
  String weatherAdviceWarm(String temp) {
    return 'Temperatura cálida ($temp°C). Mantente hidratado antes de tu consulta.';
  }

  @override
  String get weatherAdviceGreat =>
      'Excelente clima para asistir a tu cita presencial.';

  @override
  String get kpiTitle => 'Resumen de tu cuenta clínica';

  @override
  String get kpiSubtitle => 'Indicadores en tiempo real de tus reservas';

  @override
  String get kpiActiveVisits => 'Citas activas';

  @override
  String get kpiCompleted => 'Completadas';

  @override
  String get kpiSpecialists => 'Especialistas';

  @override
  String get kpiPendingSync => 'Pendientes sync';

  @override
  String get upcomingTitle => 'Próximas citas en tu agenda';

  @override
  String get upcomingSubtitle => 'Toca una tarjeta para abrir tu pase digital';

  @override
  String get historyBtn => 'Historial';

  @override
  String get emptyAgendaTitle => 'Tu agenda está libre';

  @override
  String get emptyAgendaSubtitle =>
      'Elige una especialidad arriba o toca \"Nueva cita\" para reservar tu consulta.';

  @override
  String get bookFirstBtn => 'Agendar primera cita';

  @override
  String get doctorsDirectoryTitle => 'Directorio de especialistas';

  @override
  String get doctorsLiveSubtitle =>
      'Conectado a RandomUser API · Respaldo en SQLite';

  @override
  String get doctorsCacheSubtitle => 'Cargado desde caché local SQLite';

  @override
  String get reloadDoctorsTooltip => 'Recargar médicos';

  @override
  String get searchDoctorsHint => 'Nombre del doctor, especialidad o ciudad...';

  @override
  String get filterAll => 'Todas';

  @override
  String get searchResultsTitle => 'Resultados del directorio';

  @override
  String get noMatchesTitle => 'Sin coincidencias';

  @override
  String get noMatchesSubtitle =>
      'Prueba limpiando la búsqueda o eligiendo otra especialidad.';

  @override
  String get showAllBtn => 'Ver todos';

  @override
  String get availableBadge => 'Disponible';

  @override
  String yearsExperience(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years años exp.',
      one: '1 año exp.',
    );
    return '$_temp0';
  }

  @override
  String get quickSlotsLabel => 'Horarios rápidos (1 toque para agendar):';

  @override
  String get baseFeeLabel => 'Tarifa base';

  @override
  String get profileBtn => 'Perfil';

  @override
  String get bookBtn => 'Reservar';

  @override
  String get doctorContactLabel => 'Contacto de consultorio';

  @override
  String get slotsTapToBook => 'Horarios disponibles (toca uno para reservar)';

  @override
  String scheduleConsultPrice(String price) {
    return 'Agendar consulta · $price';
  }

  @override
  String doctorRatingLabel(String rating) {
    return '$rating valoración';
  }

  @override
  String get myAppointmentsTitle => 'Mis citas médicas';

  @override
  String get myAppointmentsSubtitle =>
      'Guardadas en SQLite y sincronizadas con Firebase';

  @override
  String get syncBtn => 'Sync';

  @override
  String get searchApptsHint => 'Buscar por médico, código MS-XXXX o motivo...';

  @override
  String allCountLabel(int count) {
    return 'Todas ($count)';
  }

  @override
  String get historySectionTitle => 'Historial de consultas';

  @override
  String get emptyApptsTitle => 'Aún no tienes citas registradas';

  @override
  String get emptyFilterTitle => 'Ninguna cita coincide con el filtro';

  @override
  String get emptyApptsSubtitle =>
      'Reserva una cita para guardarla localmente en SQLite y sincronizarla con Firebase.';

  @override
  String get emptyFilterSubtitle =>
      'Limpia el filtro para visualizar todo tu historial.';

  @override
  String get bookVisitBtn => 'Agendar cita';

  @override
  String get cloudTag => 'Nube';

  @override
  String get localTag => 'Local';

  @override
  String get holidayTag => 'Feriado';

  @override
  String get holidaysScheduleTitle => 'Horarios de atención en feriados';

  @override
  String get holidaysScheduleSubtitle =>
      'Consulta cómo operan nuestras sedes en días festivos';

  @override
  String get holidaysUrgencyTitle => 'Atención presencial de urgencias';

  @override
  String get holidaysUrgencyDetail =>
      'Disponible 24 horas en todas las sedes principales.';

  @override
  String get holidaysTeleTitle => 'Teleconsulta médica continua';

  @override
  String get holidaysTeleDetail =>
      'Consultas programadas por videollamada en horario de 08:00 a 18:00.';

  @override
  String holidaysListTitle(int year) {
    return 'Feriados nacionales de Perú ($year)';
  }

  @override
  String get holidaysLiveSubtitle =>
      'Calendario oficial vía Nager.Date REST API';

  @override
  String get holidaysCacheSubtitle => 'Calendario desde caché local SQLite';

  @override
  String get refreshHolidaysTooltip => 'Actualizar feriados';

  @override
  String get emptyHolidaysTitle => 'Sin feriados cargados';

  @override
  String get emptyHolidaysSubtitle =>
      'Conéctate a internet y presiona actualizar para consultar Nager.Date API.';

  @override
  String get retryBtn => 'Reintentar';

  @override
  String get holidayItemNote =>
      'Atención especial: urgencias presenciales y teleconsulta.';

  @override
  String get profileCardTitle => 'Perfil del paciente';

  @override
  String get profileCardSubtitle =>
      'Cuenta autenticada y verificada en el portal';

  @override
  String get roleAdmin => 'Administrador principal';

  @override
  String get rolePatient => 'Paciente activo';

  @override
  String registeredVisitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count citas registradas',
      one: '1 cita registrada',
      zero: 'Sin citas registradas',
    );
    return '$_temp0';
  }

  @override
  String get adminRequestsTitle => 'Accesos y solicitudes';

  @override
  String get adminRequestsSubtitle =>
      'Aprueba o deniega cuentas registradas desde el formulario o acceso externo';

  @override
  String get noPendingRequests => 'No hay solicitudes pendientes.';

  @override
  String get requestsLoadError =>
      'No se pudieron cargar las solicitudes. Revisa las reglas de Firestore.';

  @override
  String get denyTooltip => 'Denegar';

  @override
  String get allowTooltip => 'Permitir';

  @override
  String get accessApprovedTitle => 'Acceso autorizado';

  @override
  String get accessDeniedTitle => 'Acceso denegado';

  @override
  String get accessApprovedMsg => 'La cuenta podrá ingresar al sistema.';

  @override
  String get accessDeniedMsg => 'La solicitud quedó denegada.';

  @override
  String get decisionNotSavedTitle => 'No se guardó la decisión';

  @override
  String get decisionNotSavedMsg =>
      'Vuelve a intentarlo. Si el problema continúa, revisa el acceso del administrador.';

  @override
  String get languageSectionTitle => 'Idioma y formato regional';

  @override
  String get languageSectionSubtitle =>
      'Cambia el idioma, fechas, números, moneda y dirección RTL/LTR';

  @override
  String get languageSystemOption => 'Idioma del dispositivo';

  @override
  String get languagePreviewLabel => 'Vista previa del locale';

  @override
  String get clinicPrefsTitle => 'Preferencias de clínica';

  @override
  String get clinicPrefsSubtitle =>
      'Selecciona tu sede habitual para clima y consultas';

  @override
  String branchPrefix(String city) {
    return 'Sede $city';
  }

  @override
  String get monitorTitle => 'Monitor de APIs y Base de Datos';

  @override
  String get monitorSubtitle =>
      'Estado técnico en tiempo real de las integraciones de la app';

  @override
  String get monitorApi1 => 'API 1 · Médicos (RandomUser)';

  @override
  String get monitorApi2 => 'API 2 · Clima sede (Open-Meteo)';

  @override
  String get monitorApi3 => 'API 3 · Feriados PE (Nager.Date)';

  @override
  String get monitorLocalDb => 'Persistencia Local';

  @override
  String get monitorFirestore => 'Firebase Firestore';

  @override
  String get statusLive => 'En vivo';

  @override
  String get statusSqliteCache => 'Caché SQLite';

  @override
  String get statusOffline => 'Sin conexión';

  @override
  String get statusSynced => 'Sincronizada';

  @override
  String statusPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendientes',
      one: '1 pendiente',
    );
    return '$_temp0';
  }

  @override
  String get statusRulesPending => 'Pendiente / Reglas';

  @override
  String get syncFirebaseBtn => 'Sincronizar Firebase';

  @override
  String get refreshApisBtn => 'Actualizar APIs';

  @override
  String get securitySectionTitle => 'Sesión y seguridad';

  @override
  String get securitySectionSubtitle =>
      'Cierra tu sesión de forma segura en este dispositivo';

  @override
  String get securitySectionDesc =>
      'Tus citas guardadas localmente permanecen seguras en SQLite y respaldadas en Firebase cuando sincronices.';

  @override
  String get syncCompleteTitle => 'Sincronización completa';

  @override
  String get syncPartialTitle => 'Sincronización parcial';

  @override
  String syncSummaryMsg(int uploaded, int downloaded) {
    return 'SQLite y Firebase al día. Subidas: $uploaded · Descargadas: $downloaded.';
  }

  @override
  String get apisUpdatedTitle => 'APIs actualizadas';

  @override
  String get apisUpdatedMsg =>
      'Se actualizaron especialistas, clima en sede y calendario de feriados.';

  @override
  String get loadingSpecialistsTitle => 'Cargando especialistas';

  @override
  String get loadingSpecialistsMsg =>
      'Espera un momento mientras obtenemos el directorio médico.';

  @override
  String apptConfirmedTitle(String code) {
    return 'Cita confirmada · $code';
  }

  @override
  String get savedDualMsg => 'Guardada en SQLite y sincronizada con Firebase.';

  @override
  String get savedLocalPendingMsg =>
      'Guardada localmente en SQLite. Pendiente de sincronización.';

  @override
  String get bookTitleNew => 'Reservar consulta';

  @override
  String get bookTitleEdit => 'Reprogramar cita';

  @override
  String get step1Title => 'Paso 1 · Especialista';

  @override
  String get changeSpecialistLabel => 'Cambiar especialista';

  @override
  String get step2Title => 'Paso 2 · Modalidad, fecha y hora';

  @override
  String get step2Subtitle => 'Elige cómo y cuándo deseas atenderte';

  @override
  String selectedDateLabel(String date) {
    return 'Fecha elegida: $date';
  }

  @override
  String get calendarBtn => 'Calendario';

  @override
  String get datePickerHelp => 'Selecciona fecha de atención';

  @override
  String get cancelBtn => 'Cancelar';

  @override
  String get chooseBtn => 'Elegir';

  @override
  String holidayWarningBanner(String name) {
    return 'Feriado nacional ($name). Atención presencial sujeta a horario de urgencias o teleconsulta.';
  }

  @override
  String get availableSlotsTitle => 'Horarios disponibles';

  @override
  String get step3Title => 'Paso 3 · Paciente y motivo clínico';

  @override
  String get step3Subtitle => 'Completa tus datos de contacto y cobertura';

  @override
  String get coverageTypeLabel => 'Tipo de cobertura';

  @override
  String get patientFullNameLabel => 'Nombre completo del paciente';

  @override
  String get patientNameError =>
      'Ingresa el nombre del paciente (mínimo 3 caracteres).';

  @override
  String get patientPhoneLabel => 'Teléfono de contacto';

  @override
  String get patientPhoneError => 'Ingresa un número de contacto válido.';

  @override
  String get quickReasonsLabel => 'Motivos frecuentes (1 toque)';

  @override
  String get reasonLabel => 'Motivo de consulta';

  @override
  String get reasonHint => 'Ej. Chequeo preventivo, control de presión';

  @override
  String get reasonError => 'Describe brevemente el motivo de la cita.';

  @override
  String get notesLabel => 'Síntomas, alergias o indicaciones (opcional)';

  @override
  String estimatedCopayLabel(String coverage) {
    return 'Copago estimado ($coverage)';
  }

  @override
  String coverageDiscountBadge(String discount) {
    return '$discount desc.';
  }

  @override
  String get savingDualBtn => 'Guardando en SQLite y Firebase...';

  @override
  String get saveChangesBtn => 'Guardar cambios';

  @override
  String get confirmBookingBtn => 'Confirmar reserva';

  @override
  String get slotOccupiedTitle => 'Horario ocupado';

  @override
  String slotOccupiedMsg(String doctor, String date, String slot) {
    return 'Ya tienes una cita activa con $doctor el $date a las $slot. Elige otro horario.';
  }

  @override
  String get couldNotSaveTitle => 'No se pudo guardar';

  @override
  String get couldNotSaveMsg =>
      'Ocurrió un problema al registrar la cita. Inténtalo de nuevo.';

  @override
  String get quickReason1 => 'Chequeo general';

  @override
  String get quickReason2 => 'Control preventivo';

  @override
  String get quickReason3 => 'Dolor o malestar';

  @override
  String get quickReason4 => 'Lectura de análisis';

  @override
  String get quickReason5 => 'Renovación de receta';

  @override
  String get detailAppBarTitle => 'Pase de cita médica';

  @override
  String get deleteApptTooltip => 'Eliminar cita';

  @override
  String digitalPassHeader(String code) {
    return 'Pase digital · $code';
  }

  @override
  String get codeCopiedMsg => 'Código de pase copiado al portapapeles.';

  @override
  String holidayPillLabel(String name) {
    return 'Feriado: $name';
  }

  @override
  String get clinicalInfoTitle => 'Información clínica de la cita';

  @override
  String get clinicalInfoSubtitle => 'Datos registrados para tu atención';

  @override
  String get patientLabel => 'Paciente';

  @override
  String get symptomsNotesLabel => 'Síntomas o indicaciones';

  @override
  String get createdLabel => 'Registrada el';

  @override
  String get dualBackupActive => 'Respaldo dual activo (SQLite + Firebase)';

  @override
  String get pendingFirebaseBackup =>
      'Guardada en SQLite · Pendiente en Firebase';

  @override
  String get actionsTitle => 'Acciones disponibles';

  @override
  String get actionsSubtitle => 'Gestiona o actualiza el estado de esta cita';

  @override
  String get rescheduleEditBtn => 'Reprogramar / Editar';

  @override
  String get markCompletedBtn => 'Marcar completada';

  @override
  String get reactivateBtn => 'Reactivar cita';

  @override
  String get cancelVisitBtn => 'Cancelar cita';

  @override
  String get statusUpdatedTitle => 'Estado actualizado';

  @override
  String statusUpdatedCloudMsg(String status) {
    return 'La cita pasó a \"$status\" y se sincronizó con Firebase.';
  }

  @override
  String statusUpdatedLocalMsg(String status) {
    return 'La cita pasó a \"$status\" en SQLite.';
  }

  @override
  String get apptRescheduledTitle => 'Cita reprogramada';

  @override
  String get deleteConfirmTitle => '¿Eliminar cita?';

  @override
  String get deleteConfirmMsg =>
      'Se borrará esta cita de la base local SQLite y de Firebase Firestore.';

  @override
  String get deleteBtn => 'Eliminar';

  @override
  String get backBtn => 'Volver';

  @override
  String get deletedLocallyTitle => 'Cita eliminada localmente';

  @override
  String statusSelectLabel(String status) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'confirmada': 'Confirmada',
        'pendiente': 'Pendiente',
        'completada': 'Completada',
        'cancelada': 'Cancelada',
        'other': 'Confirmada',
      },
    );
    return '$_temp0';
  }

  @override
  String modalitySelectLabel(String modality) {
    String _temp0 = intl.Intl.selectLogic(
      modality,
      {
        'presencial': 'Presencial',
        'teleconsulta': 'Teleconsulta',
        'other': 'Presencial',
      },
    );
    return '$_temp0';
  }

  @override
  String modalitySelectSubtitle(String modality) {
    String _temp0 = intl.Intl.selectLogic(
      modality,
      {
        'presencial': 'Atención en consultorio clínico',
        'teleconsulta': 'Videoconsulta médica segura',
        'other': 'Atención en consultorio clínico',
      },
    );
    return '$_temp0';
  }

  @override
  String coverageSelectLabel(String coverage) {
    String _temp0 = intl.Intl.selectLogic(
      coverage,
      {
        'particular': 'Particular',
        'eps': 'Seguro EPS',
        'privado': 'Seguro Privado',
        'other': 'Particular',
      },
    );
    return '$_temp0';
  }

  @override
  String specialtySelectLabel(String specialty) {
    String _temp0 = intl.Intl.selectLogic(
      specialty,
      {
        'cardiologia': 'Cardiología',
        'medicina_general': 'Medicina General',
        'pediatria': 'Pediatría',
        'dermatologia': 'Dermatología',
        'neurologia': 'Neurología',
        'ginecologia': 'Ginecología',
        'traumatologia': 'Traumatología',
        'oftalmologia': 'Oftalmología',
        'other': '$specialty',
      },
    );
    return '$_temp0';
  }
}
