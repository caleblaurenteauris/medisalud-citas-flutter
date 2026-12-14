// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'MediSalud · Rendez-vous Médicaux';

  @override
  String get appSubtitle => 'Rendez-vous Médicaux Multiplateforme';

  @override
  String get brandBadge => 'MediSalud · Réseau Clinique Numérique';

  @override
  String get brandTagline => 'MEDISALUD · RENDEZ-VOUS MÉDICAUX';

  @override
  String get loginHeadline => 'Votre santé,\nplanifiée sans attente.';

  @override
  String get loginDescription =>
      'Réservez des consultations en présentiel ou en téléconsultation avec des spécialistes vérifiés, gestion des jours fériés et sauvegarde SQLite + Firebase.';

  @override
  String get loginFeatureSpecialties =>
      '8 spécialités médicales avec créneaux immédiats';

  @override
  String get loginFeatureWeather =>
      'Vérification automatique des jours fériés et météo';

  @override
  String get loginFeatureSync =>
      'Persistance locale SQLite et synchronisation Firebase';

  @override
  String get loginPreviewPass => 'Passe numérique · MS-4821';

  @override
  String get loginPreviewBranch => 'Cardiologie · Centre Miraflores';

  @override
  String get loginPreviewSubtitle =>
      'Consultation sur place ou téléconsultation sécurisée';

  @override
  String get portalTitle => 'Portail Patient';

  @override
  String get portalSubtitle =>
      'Choisissez votre méthode de connexion sécurisée';

  @override
  String get methodEmail => 'E-mail';

  @override
  String get methodSms => 'SMS';

  @override
  String get methodWhatsapp => 'WhatsApp';

  @override
  String get emailLabel => 'Adresse e-mail';

  @override
  String get invalidEmailError => 'Saisissez une adresse e-mail valide.';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get shortPasswordError => 'Utilisez au moins 6 caractères.';

  @override
  String get nameLabel => 'Nom';

  @override
  String get phoneIntlLabel => 'Mobile avec indicatif international';

  @override
  String get otpCode6Label => 'Code à 6 chiffres';

  @override
  String get smsHint => 'Le code est envoyé via TextBee avec Apps Script.';

  @override
  String get whatsappHint =>
      'Le code est envoyé automatiquement depuis WhatsApp lié via GREEN-API.';

  @override
  String get signInBtn => 'Se connecter';

  @override
  String get noAccountRegisterBtn => 'Pas de compte ? Inscrivez-vous ici';

  @override
  String get continueGoogleBtn => 'Continuer avec Google';

  @override
  String get verifyCodeBtn => 'Vérifier le code';

  @override
  String get sendSmsBtn => 'Envoyer SMS';

  @override
  String get sendWhatsappBtn => 'Envoyer le code par WhatsApp';

  @override
  String get resendCodeBtn => 'Renvoyer le code';

  @override
  String get checkApprovalBtn => 'Mon accès est approuvé · vérifier';

  @override
  String get switchMethodBtn => 'Changer de méthode / fermer';

  @override
  String get noticeUnderstood => 'Compris';

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmMessage =>
      'Votre session sera fermée en toute sécurité sur cet appareil.';

  @override
  String get logoutBtn => 'Déconnexion';

  @override
  String get stayBtn => 'Rester';

  @override
  String get goodbyeTitle => 'À bientôt';

  @override
  String get goodbyeMessage =>
      'Déconnecté. Vous pouvez vous reconnecter à tout moment.';

  @override
  String get requestReviewTitle => 'Demande en cours d\'examen';

  @override
  String get accessNoticeTitle => 'Avis d\'accès';

  @override
  String get couldNotContinueTitle => 'Impossible de continuer';

  @override
  String get requestSubmittedTitle => 'Demande envoyée';

  @override
  String get requestSubmittedMessage =>
      'L\'administrateur principal examinera votre inscription. Conservez le mot de passe choisi pour vous connecter après approbation.';

  @override
  String get codeSentTitle => 'Code envoyé';

  @override
  String get codeSentMessage =>
      'Consultez vos messages et saisissez le code pour continuer.';

  @override
  String get phoneIntlError =>
      'Écrivez le numéro au format international, ex. +51987654321.';

  @override
  String get code6DigitsError => 'Le code doit contenir 6 chiffres.';

  @override
  String get welcomeSystemTitle => 'Bienvenue sur MediSalud';

  @override
  String welcomeUserMessage(String name) {
    return 'Bonjour, $name. Votre session est prête.';
  }

  @override
  String get welcomeGuestMessage =>
      'Votre session est prête. Vous pouvez continuer.';

  @override
  String get regTitle => 'Inscription patient';

  @override
  String get regStepForm => 'Formulaire';

  @override
  String get regStepVerify => 'Vérification';

  @override
  String get regStepPassword => 'Mot de passe';

  @override
  String get regStepDone => 'Envoyée';

  @override
  String get regFormInstructions =>
      'Remplissez le formulaire Google. Nous enverrons un code à 8 chiffres à l\'adresse indiquée.';

  @override
  String get regFormEmailLabel => 'E-mail du formulaire';

  @override
  String get regOpenFormBtn => 'Ouvrir le formulaire Google';

  @override
  String get regAlreadySentBtn => 'J\'ai déjà envoyé le formulaire';

  @override
  String get regCheckEmailTitle => 'Vérifiez l\'e-mail';

  @override
  String get regCheckEmailMsg =>
      'Saisissez exactement le même e-mail que dans le formulaire.';

  @override
  String regVerifyInstructions(String email) {
    return 'Saisissez le code à 8 chiffres envoyé à $email.';
  }

  @override
  String get regCodeLabel => 'Code de vérification';

  @override
  String get regCode8DigitsError => 'Saisissez les 8 chiffres.';

  @override
  String get regBackToFormBtn => 'Retour au formulaire';

  @override
  String regPasswordInstructions(String name) {
    return 'Code confirmé pour $name. Conservez le mot de passe généré ou créez le vôtre.';
  }

  @override
  String get regConfirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get regPasswordsMismatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get regUseGeneratedBtn => 'Utiliser le mot de passe sécurisé généré';

  @override
  String get regCreateAccountBtn => 'Créer le compte et demander l\'accès';

  @override
  String get regPasswordLenError => 'Utilisez au moins 8 caractères.';

  @override
  String get regPasswordMixError => 'Combinez lettres et chiffres.';

  @override
  String regPasswordStrengthLabel(String level) {
    return 'Robustesse : $level';
  }

  @override
  String get strengthWeak => 'Faible';

  @override
  String get strengthMedium => 'Moyenne';

  @override
  String get strengthStrong => 'Forte';

  @override
  String regAccountCreatedTitle(String firstName) {
    return 'Votre compte est prêt, $firstName.';
  }

  @override
  String get regAccountCreatedDesc =>
      'L\'administrateur examinera votre demande. Vous pourrez vous connecter dès qu\'elle sera approuvée.';

  @override
  String get regEmailLinkSentNote =>
      'Nous avons aussi envoyé un lien de vérification par e-mail. Ouvrez-le avant de vous connecter.';

  @override
  String get regCopyPasswordTooltip => 'Copier le mot de passe';

  @override
  String get regPasswordCopiedTitle => 'Mot de passe copié';

  @override
  String get regPasswordCopiedMsg => 'Conservez-le en lieu sûr.';

  @override
  String get regBackToLoginBtn => 'Retour à la connexion';

  @override
  String get navHome => 'Accueil';

  @override
  String get navDoctors => 'Médecins';

  @override
  String get navAppointments => 'Mes RDV';

  @override
  String get navHolidays => 'Fériés';

  @override
  String get navMenu => 'Menu';

  @override
  String get syncStatusSyncing => 'Sync...';

  @override
  String syncStatusPending(int count) {
    return 'Sync ($count)';
  }

  @override
  String get syncStatusUpToDate => 'À jour';

  @override
  String get newAppointmentFab => 'Nouveau RDV';

  @override
  String helloUser(String name) {
    return 'Bonjour, $name';
  }

  @override
  String get heroEmptySubtitle =>
      'Espace médical personnel · Réservez en secondes';

  @override
  String heroNextAppointment(String when) {
    return 'Votre prochain rendez-vous · $when';
  }

  @override
  String get viewPassBtn => 'Voir le passe';

  @override
  String get bookConsultationBtn => 'Prendre RDV';

  @override
  String get relativeToday => 'Aujourd\'hui';

  @override
  String get relativeTomorrow => 'Demain';

  @override
  String relativeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dans $days jours',
      one: 'Demain',
      zero: 'Aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get specialtiesTitle => 'Spécialités médicales';

  @override
  String get specialtiesSubtitle =>
      'Touchez un domaine pour voir médecins et créneaux';

  @override
  String get seeAllBtn => 'Tout voir';

  @override
  String get seeDoctorsArrow => 'Voir médecins →';

  @override
  String get weatherTitle => 'Météo et prévention au centre';

  @override
  String get weatherSubtitle => 'Données en direct via Open-Meteo REST API';

  @override
  String get weatherRefreshTooltip => 'Actualiser la météo';

  @override
  String weatherHumidity(String percent) {
    return 'Humidité $percent';
  }

  @override
  String weatherUpdatedAt(String time) {
    return 'Mis à jour à $time';
  }

  @override
  String get weatherLoading => 'Récupération de la météo...';

  @override
  String weatherError(String city) {
    return 'Hors ligne : impossible d\'actualiser $city.';
  }

  @override
  String get weatherCondRain => 'Pluie en cours';

  @override
  String get weatherCondStorm => 'Orage électrique';

  @override
  String get weatherCondFog => 'Brouillard dense';

  @override
  String get weatherCondCloudy => 'Partiellement nuageux';

  @override
  String get weatherCondClear => 'Ciel dégagé';

  @override
  String get weatherAdviceRain =>
      'Prenez un parapluie et envisagez la téléconsultation en cas de symptômes respiratoires.';

  @override
  String get weatherAdviceStorm =>
      'Soyez prudent lors de vos déplacements ; arrivez 15 minutes à l\'avance.';

  @override
  String weatherAdviceFog(String percent) {
    return 'Forte humidité ($percent). Couvrez-vous bien avant de partir.';
  }

  @override
  String weatherAdviceCool(String temp) {
    return 'Temps frais ($temp°C). Portez une veste légère.';
  }

  @override
  String get weatherAdviceStable =>
      'Conditions stables pour arriver à l\'heure à votre consultation.';

  @override
  String weatherAdviceWarm(String temp) {
    return 'Temps chaud ($temp°C). Hydratez-vous bien avant votre rendez-vous.';
  }

  @override
  String get weatherAdviceGreat =>
      'Météo idéale pour votre rendez-vous sur place.';

  @override
  String get kpiTitle => 'Résumé de votre compte clinique';

  @override
  String get kpiSubtitle => 'Indicateurs en temps réel de vos réservations';

  @override
  String get kpiActiveVisits => 'RDV actifs';

  @override
  String get kpiCompleted => 'Terminés';

  @override
  String get kpiSpecialists => 'Spécialistes';

  @override
  String get kpiPendingSync => 'À synchroniser';

  @override
  String get upcomingTitle => 'Prochains rendez-vous';

  @override
  String get upcomingSubtitle =>
      'Touchez une carte pour ouvrir le passe numérique';

  @override
  String get historyBtn => 'Historique';

  @override
  String get emptyAgendaTitle => 'Votre agenda est libre';

  @override
  String get emptyAgendaSubtitle =>
      'Choisissez une spécialité ou touchez « Nouveau RDV » pour réserver.';

  @override
  String get bookFirstBtn => 'Réserver un 1er RDV';

  @override
  String get doctorsDirectoryTitle => 'Annuaire des spécialistes';

  @override
  String get doctorsLiveSubtitle =>
      'Connecté à RandomUser API · Sauvegarde SQLite';

  @override
  String get doctorsCacheSubtitle => 'Chargé depuis le cache local SQLite';

  @override
  String get reloadDoctorsTooltip => 'Recharger les médecins';

  @override
  String get searchDoctorsHint => 'Nom du médecin, spécialité ou ville...';

  @override
  String get filterAll => 'Toutes';

  @override
  String get searchResultsTitle => 'Résultats de l\'annuaire';

  @override
  String get noMatchesTitle => 'Aucun résultat';

  @override
  String get noMatchesSubtitle =>
      'Essayez d\'effacer la recherche ou de choisir une autre spécialité.';

  @override
  String get showAllBtn => 'Tout afficher';

  @override
  String get availableBadge => 'Disponible';

  @override
  String yearsExperience(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years ans d\'exp.',
      one: '1 an d\'exp.',
    );
    return '$_temp0';
  }

  @override
  String get quickSlotsLabel => 'Créneaux rapides (1 touche pour réserver) :';

  @override
  String get baseFeeLabel => 'Tarif de base';

  @override
  String get profileBtn => 'Profil';

  @override
  String get bookBtn => 'Réserver';

  @override
  String get doctorContactLabel => 'Contact du cabinet';

  @override
  String get slotsTapToBook => 'Créneaux disponibles (touchez pour réserver)';

  @override
  String scheduleConsultPrice(String price) {
    return 'Réserver · $price';
  }

  @override
  String doctorRatingLabel(String rating) {
    return '$rating note';
  }

  @override
  String get myAppointmentsTitle => 'Mes rendez-vous médicaux';

  @override
  String get myAppointmentsSubtitle =>
      'Enregistrés dans SQLite et synchronisés avec Firebase';

  @override
  String get syncBtn => 'Sync';

  @override
  String get searchApptsHint => 'Rechercher médecin, code MS-XXXX ou motif...';

  @override
  String allCountLabel(int count) {
    return 'Tous ($count)';
  }

  @override
  String get historySectionTitle => 'Historique des consultations';

  @override
  String get emptyApptsTitle => 'Aucun rendez-vous enregistré';

  @override
  String get emptyFilterTitle => 'Aucun rendez-vous ne correspond';

  @override
  String get emptyApptsSubtitle =>
      'Réservez un rendez-vous pour l\'enregistrer dans SQLite et Firebase.';

  @override
  String get emptyFilterSubtitle =>
      'Effacez le filtre pour voir tout votre historique.';

  @override
  String get bookVisitBtn => 'Prendre RDV';

  @override
  String get cloudTag => 'Cloud';

  @override
  String get localTag => 'Local';

  @override
  String get holidayTag => 'Férié';

  @override
  String get holidaysScheduleTitle => 'Horaires des jours fériés';

  @override
  String get holidaysScheduleSubtitle =>
      'Fonctionnement de nos centres les jours fériés';

  @override
  String get holidaysUrgencyTitle => 'Urgences en présentiel';

  @override
  String get holidaysUrgencyDetail =>
      'Disponible 24h/24 dans tous les centres principaux.';

  @override
  String get holidaysTeleTitle => 'Téléconsultation continue';

  @override
  String get holidaysTeleDetail =>
      'Consultations vidéo programmées de 08h00 à 18h00.';

  @override
  String holidaysListTitle(int year) {
    return 'Jours fériés du Pérou ($year)';
  }

  @override
  String get holidaysLiveSubtitle =>
      'Calendrier officiel via Nager.Date REST API';

  @override
  String get holidaysCacheSubtitle => 'Calendrier depuis le cache local SQLite';

  @override
  String get refreshHolidaysTooltip => 'Actualiser les fériés';

  @override
  String get emptyHolidaysTitle => 'Aucun jour férié chargé';

  @override
  String get emptyHolidaysSubtitle =>
      'Connectez-vous à Internet et actualisez via Nager.Date API.';

  @override
  String get retryBtn => 'Réessayer';

  @override
  String get holidayItemNote =>
      'Service spécial : urgences 24h et téléconsultation.';

  @override
  String get profileCardTitle => 'Profil du patient';

  @override
  String get profileCardSubtitle =>
      'Compte authentifié et vérifié sur le portail';

  @override
  String get roleAdmin => 'Administrateur principal';

  @override
  String get rolePatient => 'Patient actif';

  @override
  String registeredVisitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count RDV enregistrés',
      one: '1 RDV enregistré',
      zero: 'Aucun RDV enregistré',
    );
    return '$_temp0';
  }

  @override
  String get adminRequestsTitle => 'Accès et demandes';

  @override
  String get adminRequestsSubtitle =>
      'Approuvez ou refusez les comptes inscrits';

  @override
  String get noPendingRequests => 'Aucune demande en attente.';

  @override
  String get requestsLoadError =>
      'Impossible de charger les demandes. Vérifiez les règles Firestore.';

  @override
  String get denyTooltip => 'Refuser';

  @override
  String get allowTooltip => 'Autoriser';

  @override
  String get accessApprovedTitle => 'Accès autorisé';

  @override
  String get accessDeniedTitle => 'Accès refusé';

  @override
  String get accessApprovedMsg => 'Le compte peut maintenant se connecter.';

  @override
  String get accessDeniedMsg => 'La demande a été refusée.';

  @override
  String get decisionNotSavedTitle => 'Décision non enregistrée';

  @override
  String get decisionNotSavedMsg =>
      'Réessayez ou vérifiez les droits administrateur.';

  @override
  String get languageSectionTitle => 'Langue et format régional';

  @override
  String get languageSectionSubtitle =>
      'Changez la langue, dates, nombres, devises et sens RTL/LTR';

  @override
  String get languageSystemOption => 'Langue de l\'appareil';

  @override
  String get languagePreviewLabel => 'Aperçu du locale';

  @override
  String get clinicPrefsTitle => 'Préférences cliniques';

  @override
  String get clinicPrefsSubtitle =>
      'Choisissez votre centre habituel pour la météo';

  @override
  String branchPrefix(String city) {
    return 'Centre $city';
  }

  @override
  String get monitorTitle => 'Moniteur d\'APIs et Base de Données';

  @override
  String get monitorSubtitle => 'État technique en temps réel des intégrations';

  @override
  String get monitorApi1 => 'API 1 · Médecins (RandomUser)';

  @override
  String get monitorApi2 => 'API 2 · Météo centre (Open-Meteo)';

  @override
  String get monitorApi3 => 'API 3 · Fériés PE (Nager.Date)';

  @override
  String get monitorLocalDb => 'Persistance Locale';

  @override
  String get monitorFirestore => 'Firebase Firestore';

  @override
  String get statusLive => 'En direct';

  @override
  String get statusSqliteCache => 'Cache SQLite';

  @override
  String get statusOffline => 'Hors ligne';

  @override
  String get statusSynced => 'Synchronisée';

  @override
  String statusPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente',
      one: '1 en attente',
    );
    return '$_temp0';
  }

  @override
  String get statusRulesPending => 'En attente / Règles';

  @override
  String get syncFirebaseBtn => 'Synchroniser Firebase';

  @override
  String get refreshApisBtn => 'Actualiser les APIs';

  @override
  String get securitySectionTitle => 'Session et sécurité';

  @override
  String get securitySectionSubtitle =>
      'Déconnectez-vous en toute sécurité sur cet appareil';

  @override
  String get securitySectionDesc =>
      'Vos rendez-vous locaux restent protégés dans SQLite et sauvegardés dans Firebase.';

  @override
  String get syncCompleteTitle => 'Synchronisation terminée';

  @override
  String get syncPartialTitle => 'Synchronisation partielle';

  @override
  String syncSummaryMsg(int uploaded, int downloaded) {
    return 'SQLite et Firebase à jour. Envoyés : $uploaded · Téléchargés : $downloaded.';
  }

  @override
  String get apisUpdatedTitle => 'APIs actualisées';

  @override
  String get apisUpdatedMsg =>
      'Spécialistes, météo et calendrier des fériés mis à jour.';

  @override
  String get loadingSpecialistsTitle => 'Chargement des spécialistes';

  @override
  String get loadingSpecialistsMsg =>
      'Veuillez patienter pendant la récupération de l\'annuaire.';

  @override
  String apptConfirmedTitle(String code) {
    return 'Rendez-vous confirmé · $code';
  }

  @override
  String get savedDualMsg =>
      'Enregistré dans SQLite et synchronisé avec Firebase.';

  @override
  String get savedLocalPendingMsg =>
      'Enregistré dans SQLite. En attente de synchronisation.';

  @override
  String get bookTitleNew => 'Réserver une consultation';

  @override
  String get bookTitleEdit => 'Reprogrammer le rendez-vous';

  @override
  String get step1Title => 'Étape 1 · Spécialiste';

  @override
  String get changeSpecialistLabel => 'Changer de spécialiste';

  @override
  String get step2Title => 'Étape 2 · Modalité, date et heure';

  @override
  String get step2Subtitle => 'Choisissez comment et quand consulter';

  @override
  String selectedDateLabel(String date) {
    return 'Date choisie : $date';
  }

  @override
  String get calendarBtn => 'Calendrier';

  @override
  String get datePickerHelp => 'Sélectionner la date';

  @override
  String get cancelBtn => 'Annuler';

  @override
  String get chooseBtn => 'Choisir';

  @override
  String holidayWarningBanner(String name) {
    return 'Jour férié ($name). Accueil sur place en horaires d\'urgence ou téléconsultation.';
  }

  @override
  String get availableSlotsTitle => 'Créneaux disponibles';

  @override
  String get step3Title => 'Étape 3 · Patient et motif clinique';

  @override
  String get step3Subtitle => 'Complétez vos coordonnées et votre couverture';

  @override
  String get coverageTypeLabel => 'Type de couverture';

  @override
  String get patientFullNameLabel => 'Nom complet du patient';

  @override
  String get patientNameError =>
      'Saisissez le nom du patient (min. 3 caractères).';

  @override
  String get patientPhoneLabel => 'Téléphone de contact';

  @override
  String get patientPhoneError => 'Saisissez un numéro valide.';

  @override
  String get quickReasonsLabel => 'Motifs fréquents (1 touche)';

  @override
  String get reasonLabel => 'Motif de consultation';

  @override
  String get reasonHint => 'Ex. Bilan préventif, contrôle tension';

  @override
  String get reasonError => 'Décrivez brièvement le motif.';

  @override
  String get notesLabel => 'Symptômes, allergies ou remarques (optionnel)';

  @override
  String estimatedCopayLabel(String coverage) {
    return 'Ticket modérateur ($coverage)';
  }

  @override
  String coverageDiscountBadge(String discount) {
    return '-$discount';
  }

  @override
  String get savingDualBtn => 'Enregistrement SQLite & Firebase...';

  @override
  String get saveChangesBtn => 'Enregistrer';

  @override
  String get confirmBookingBtn => 'Confirmer la réservation';

  @override
  String get slotOccupiedTitle => 'Créneau occupé';

  @override
  String slotOccupiedMsg(String doctor, String date, String slot) {
    return 'Vous avez déjà un RDV actif avec $doctor le $date à $slot.';
  }

  @override
  String get couldNotSaveTitle => 'Échec d\'enregistrement';

  @override
  String get couldNotSaveMsg => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get quickReason1 => 'Bilan général';

  @override
  String get quickReason2 => 'Contrôle préventif';

  @override
  String get quickReason3 => 'Douleur ou malaise';

  @override
  String get quickReason4 => 'Lecture d\'analyses';

  @override
  String get quickReason5 => 'Renouvellement';

  @override
  String get detailAppBarTitle => 'Passe de rendez-vous';

  @override
  String get deleteApptTooltip => 'Supprimer le RDV';

  @override
  String digitalPassHeader(String code) {
    return 'Passe numérique · $code';
  }

  @override
  String get codeCopiedMsg => 'Code copié dans le presse-papiers.';

  @override
  String holidayPillLabel(String name) {
    return 'Férié : $name';
  }

  @override
  String get clinicalInfoTitle => 'Informations cliniques';

  @override
  String get clinicalInfoSubtitle => 'Détails enregistrés pour votre visite';

  @override
  String get patientLabel => 'Patient';

  @override
  String get symptomsNotesLabel => 'Symptômes ou consignes';

  @override
  String get createdLabel => 'Réservé le';

  @override
  String get dualBackupActive => 'Double sauvegarde active (SQLite + Firebase)';

  @override
  String get pendingFirebaseBackup =>
      'Enregistré dans SQLite · En attente Firebase';

  @override
  String get actionsTitle => 'Actions disponibles';

  @override
  String get actionsSubtitle => 'Gérez ou mettez à jour le statut';

  @override
  String get rescheduleEditBtn => 'Reprogrammer / Modifier';

  @override
  String get markCompletedBtn => 'Marquer terminé';

  @override
  String get reactivateBtn => 'Réactiver le RDV';

  @override
  String get cancelVisitBtn => 'Annuler le RDV';

  @override
  String get statusUpdatedTitle => 'Statut mis à jour';

  @override
  String statusUpdatedCloudMsg(String status) {
    return 'Le statut est passé à « $status » sur Firebase.';
  }

  @override
  String statusUpdatedLocalMsg(String status) {
    return 'Le statut est passé à « $status » dans SQLite.';
  }

  @override
  String get apptRescheduledTitle => 'Rendez-vous reprogrammé';

  @override
  String get deleteConfirmTitle => 'Supprimer le rendez-vous ?';

  @override
  String get deleteConfirmMsg =>
      'Ce rendez-vous sera supprimé de SQLite et de Firebase Firestore.';

  @override
  String get deleteBtn => 'Supprimer';

  @override
  String get backBtn => 'Retour';

  @override
  String get deletedLocallyTitle => 'Supprimé localement';

  @override
  String statusSelectLabel(String status) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'confirmada': 'Confirmé',
        'pendiente': 'En attente',
        'completada': 'Terminé',
        'cancelada': 'Annulé',
        'other': 'Confirmé',
      },
    );
    return '$_temp0';
  }

  @override
  String modalitySelectLabel(String modality) {
    String _temp0 = intl.Intl.selectLogic(
      modality,
      {
        'presencial': 'En présentiel',
        'teleconsulta': 'Téléconsultation',
        'other': 'En présentiel',
      },
    );
    return '$_temp0';
  }

  @override
  String modalitySelectSubtitle(String modality) {
    String _temp0 = intl.Intl.selectLogic(
      modality,
      {
        'presencial': 'Consultation au cabinet médical',
        'teleconsulta': 'Appel vidéo médical sécurisé',
        'other': 'Consultation au cabinet médical',
      },
    );
    return '$_temp0';
  }

  @override
  String coverageSelectLabel(String coverage) {
    String _temp0 = intl.Intl.selectLogic(
      coverage,
      {
        'particular': 'Particulier',
        'eps': 'Assurance EPS',
        'privado': 'Assurance Privée',
        'other': 'Particulier',
      },
    );
    return '$_temp0';
  }

  @override
  String specialtySelectLabel(String specialty) {
    String _temp0 = intl.Intl.selectLogic(
      specialty,
      {
        'cardiologia': 'Cardiologie',
        'medicina_general': 'Médecine Générale',
        'pediatria': 'Pédiatrie',
        'dermatologia': 'Dermatologie',
        'neurologia': 'Neurologie',
        'ginecologia': 'Gynécologie',
        'traumatologia': 'Traumatologie',
        'oftalmologia': 'Ophtalmologie',
        'other': '$specialty',
      },
    );
    return '$_temp0';
  }
}
