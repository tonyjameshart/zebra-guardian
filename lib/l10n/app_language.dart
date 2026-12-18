/// Bilingual support, English and Spanish (Tony, 2026-11-04: the app
/// must be fully bilingual, support disabilities, and make data
/// gathering as low-effort as possible).
///
/// This file is the app's string table and language plumbing:
///
/// - [AppLanguage] is the user's choice, stored in the encrypted
///   store under the `app_language` setting ('en' / 'es'). It
///   defaults to the phone's language on first run and can be
///   changed at first open (onboarding) or any time in Profile.
/// - [AppStrings] holds every user-facing string for the localized
///   surfaces: onboarding, the shell navigation, Today, Log, the
///   flare check-in, Scan (chrome, camera errors, result detail),
///   Pantry (including the safe list), Insights, Care (including
///   backup and the care team), Recipes, the Import surfaces, the
///   medication schedules section, and the Profile
///   language/accessibility sections. Strings with values in them
///   are methods, so interpolation is typed, not templated. The
///   v16 pass completed the set: every user-facing surface is in
///   the tables.
/// - [AppStringsScope] carries the active strings down the tree.
///   Widgets read them with `context.strings`. Outside the app shell
///   (unit tests pumping a page on its own) the scope is absent and
///   the fallback is English, which keeps every existing test
///   pumping pages standalone working unchanged.
///
/// Canonical data rule: the UI may DISPLAY in Spanish, but values
/// saved to the store stay canonical English (pack symptom names,
/// meal types, vitals positions, med status). Patterns, reports, and
/// exports therefore read the same data whichever language the
/// patient logged in. The one exception is the patient's own words:
/// custom symptoms, factors, foods, and notes are saved exactly as
/// typed or dictated.
///
/// The MaterialApp also sets `locale` and the flutter_localizations
/// delegates (see main.dart), so platform widgets (dialogs, date
/// pickers) follow the same language as the app's own strings.
library;

import 'package:flutter/widgets.dart';

import '../core/models/correction_format.dart';
import '../core/models/log_entries.dart';

/// The two launch languages.
enum AppLanguage {
  english('en', 'en_US'),
  spanish('es', 'es_ES');

  const AppLanguage(this.storageKey, this.speechLocaleId);

  /// Value stored in the `app_language` setting.
  final String storageKey;

  /// Locale passed to the speech recognizer, so dictation follows
  /// the app language.
  final String speechLocaleId;

  Locale get locale => Locale(storageKey);

  static AppLanguage fromStorage(String? value) =>
      value == 'es' ? AppLanguage.spanish : AppLanguage.english;

  /// First-run default from the phone's language.
  static AppLanguage fromPlatform(Locale platformLocale) =>
      platformLocale.languageCode == 'es'
      ? AppLanguage.spanish
      : AppLanguage.english;
}

/// Every localized string for the migrated surfaces, in one language.
/// The two instances are [AppStrings.en] and [AppStrings.es]; the
/// parity test asserts both carry real text for every field.
class AppStrings {
  const AppStrings({
    required this.isSpanish,
    required this.navToday,
    required this.navLog,
    required this.navPantry,
    required this.navInsights,
    required this.navCare,
    required this.profileTooltip,
    required this.languageLabel,
    required this.languageBody,
    required this.goodMorning,
    required this.goodAfternoon,
    required this.goodEvening,
    required this.months,
    required this.weekdays,
    required this.noSlipsLogged,
    required this.slipToday,
    required this.todayWelcomeTitle,
    required this.todayWelcomeBody,
    required this.makeFirstLog,
    required this.scanAFood,
    required this.scanAFoodBody,
    required this.mealsToday,
    required this.checkIns,
    required this.pantryItems,
    required this.quickLog,
    required this.mealWord,
    required this.symptomWord,
    required this.medWord,
    required this.moodWord,
    required this.favorites,
    required this.repeatLastMeal,
    required this.logIt,
    required this.noFoodsListed,
    required this.recentVitals,
    required this.medsActionTitle,
    required this.medsNotLoggedYet,
    required this.medsNoDosesScheduled,
    required this.medsAllCaughtUp,
    required this.medsNoDosesToday,
    required this.medsAddSchedule,
    required this.painAction,
    required this.painHubHint,
    required this.bristolAction,
    required this.bristolHubHint,
    required this.painCardTitle,
    required this.bristolCardTitle,
    required this.painLevelLabels,
    required this.painLevelDescriptions,
    required this.bristolTypeLabels,
    required this.bristolTypeDescriptions,
    required this.stoolColorNames,
    required this.bristolColorTitle,
    required this.bristolColorHint,
    required this.bristolFlagNote,
    required this.scaleSaveFailedTitle,
    required this.dailyPainTitle,
    required this.dailyBristolTitle,
    required this.zaraCompanion,
    required this.zaraCelebrating,
    required this.zaraCaution,
    required this.zaraResting,
    required this.zaraMedOnTime,
    required this.zaraMedLate,
    required this.zaraMedMissed,
    required this.takenAction,
    required this.markAllDueTakenAction,
    required this.feelingWellAction,
    required this.feelingWellLogged,
    required this.symptomSavedTitle,
    required this.logResultTitle,
    required this.logResultIntro,
    required this.logResultFromVoice,
    required this.logResultEditTitle,
    required this.logResultRemoveTitle,
    required this.logResultRemoveBody,
    required this.logResultEmpty,
    required this.dailyReportTitle,
    required this.dailySummaryTitle,
    required this.dailyReportEmpty,
    required this.dailyShareAction,
    required this.dailySymptomsTitle,
    required this.dailyMedicationsTitle,
    required this.dailyMealsTitle,
    required this.dailyVitalsTitle,
    required this.symptomSaveFailedTitle,
    required this.viewLogReportAction,
    required this.doneAction,
    required this.symptomReportTitle,
    required this.symptomReportEmpty,
    required this.sourceManualLabel,
    required this.sourceFeelingWellLabel,
    required this.severityNoneWord,
    required this.reportPreviousDay,
    required this.reportNextDay,
    required this.skipAction,
    required this.takenState,
    required this.skippedState,
    required this.patternToWatch,
    required this.loggedToday,
    required this.nothingYet,
    required this.couldNotLoadToday,
    required this.howDoYouFeel,
    required this.howDoYouFeelBody,
    required this.feelingOkay,
    required this.feelingNotGreat,
    required this.feelingBad,
    required this.sameAsYesterday,
    required this.sameAsYesterdayBody,
    required this.anythingToAdd,
    required this.anythingToAddBody,
    required this.addALog,
    required this.onboardingWelcome,
    required this.onboardingBody,
    required this.pickALanguage,
    required this.pickALook,
    required this.pickALookBody,
    required this.guidedMode,
    required this.guidedModeBody,
    required this.getStarted,
    required this.onboardingDisclaimer,
    required this.onboardingPickPacks,
    required this.onboardingPickPacksBody,
    required this.onboardingPickAtLeastOne,
    required this.flareTitle,
    required this.flareWhatSymptom,
    required this.flareSeverity,
    required this.flareTellMe,
    required this.flareTellMeHint,
    required this.flareWhenNow,
    required this.flareWhenEarlier,
    required this.flareSave,
    required this.severityWords,
    required this.favoriteMeals,
    required this.oneTapLogsAgain,
    required this.recentMeals,
    required this.tapToRefill,
    required this.logASymptom,
    required this.logDateLabel,
    required this.logDateToday,
    required this.loggedBefore,
    required this.selectedSymptomsLabel,
    required this.removeAction,
    required this.notListedSymptom,
    required this.symptomSearchLabel,
    required this.notListedHint,
    required this.typedSymptomNote,
    required this.factorsLabel,
    required this.addYourOwnFactor,
    required this.addFactorHint,
    required this.addAction,
    required this.severityLabel,
    required this.notesOptional,
    required this.symptomNotesHint,
    required this.logSymptomAction,
    required this.logAMeal,
    required this.foodsLabel,
    required this.foodsHint,
    required this.mealNotesHint,
    required this.glutenFree,
    required this.ateOut,
    required this.saveAsFavorite,
    required this.logMealAction,
    required this.headsUpPrefix,
    required this.headsUpSuffix,
    required this.logAMedication,
    required this.medName,
    required this.doseOptional,
    required this.medNotesHint,
    required this.takenChip,
    required this.skippedChip,
    required this.logMedicationAction,
    required this.logVitals,
    required this.vitalsBody,
    required this.heartRate,
    required this.systolic,
    required this.diastolic,
    required this.vitalsNotesHint,
    required this.logVitalsAction,
    required this.enterVitalFirst,
    required this.quickNoteTitle,
    required this.quickNoteHint,
    required this.quickNoteUnderstood,
    required this.quickNoteNothingUnderstood,
    required this.quickNoteNeedsReview,
    required this.quickNoteSeverityHint,
    required this.quickNoteMedName,
    required this.quickNoteMedNameNeeded,
    required this.quickNoteFeelingWellChip,
    required this.quickNoteMedWhichOne,
    required this.quickNoteStartDictation,
    required this.quickNoteStopDictation,
    required this.quickNoteVoiceUnavailable,
    required this.quickNoteHeardNothing,
    required this.profileNameTitle,
    required this.profileNameHint,
    required this.quickNoteSave,
    required this.quickNoteNothingToSave,
    required this.quickNoteSaveHint,
    required this.quickNoteUnrecognizedTitle,
    required this.quickNoteSaveAsWrittenAction,
    required this.quickNoteWhen,
    required this.quickNoteMealType,
    required this.quickNoteMedLate,
    required this.quickNoteMedHeld,
    required this.logHubFooterBody,
    required this.logHubSeeReportAction,
    required this.mealTypes,
    required this.vitalsPositions,
    required this.visitPrepTitle,
    required this.visitPrepWhatChanged,
    required this.visitPrepNewSymptoms,
    required this.visitPrepTopSymptoms,
    required this.visitPrepQuestionsTitle,
    required this.visitPrepAddQuestion,
    required this.visitPrepQuestionHint,
    required this.visitPrepShareAction,
    required this.visitPrepNoQuestions,
    required this.guidedStepOf,
    required this.guidedNext,
    required this.guidedBack,
    required this.scanTitle,
    required this.scanInstructions,
    required this.barcodeNumber,
    required this.lookUp,
    required this.tryAnother,
    required this.scanAnother,
    required this.addToPantry,
    required this.logAsMeal,
    required this.saveToFavorites,
    required this.ingredients,
    required this.noIngredients,
    required this.torch,
    required this.barcodeInFrame,
    required this.scanNotFoundTitle,
    required this.scanFailedTitle,
    required this.scanFailedBody,
    required this.loggedAsMealSnack,
    required this.accessibilityLabel,
    required this.accessibilityBody,
    required this.pantryBody,
    required this.scanToAdd,
    required this.addByHand,
    required this.importPackagingPhoto,
    required this.recipesCardSubtitle,
    required this.searchPantryLabel,
    required this.searchPantryHint,
    required this.pantryFacets,
    required this.pantryEmpty,
    required this.pantryNoMatch,
    required this.addItemTitle,
    required this.editItemTitle,
    required this.nameLabel,
    required this.quantityLabel,
    required this.noExpiryDate,
    required this.setDateAction,
    required this.clearAction,
    required this.cancelAction,
    required this.saveAction,
    required this.editTooltip,
    required this.deleteTooltip,
    required this.oneLessTooltip,
    required this.oneMoreTooltip,
    required this.runningLowTitle,
    required this.useFirstTitle,
    required this.useFirstBody,
    required this.expiringSoonLabel,
    required this.shoppingListTitle,
    required this.shoppingListBody,
    required this.shoppingListEmpty,
    required this.boughtAction,
    required this.useAction,
    required this.sortByLabel,
    required this.pantrySorts,
    required this.categoryLabel,
    required this.allCategoriesLabel,
    required this.pantryCategories,
    required this.importReceiptTitle,
    required this.chooseReceiptPhotoAction,
    required this.importReceiptBody,
    required this.receiptReviewBody,
    required this.receiptNoItems,
    required this.receiptConfirmAction,
    required this.includeLabel,
    required this.ingredientStockTitle,
    required this.notInPantryLabel,
    required this.pillContains,
    required this.pillCaution,
    required this.pillLow,
    required this.pillNoListed,
    required this.noLabelDataYet,
    required this.safeListTitle,
    required this.safeListBody,
    required this.safeListEmpty,
    required this.trustedByYou,
    required this.trustThisProduct,
    required this.trustStaleTitle,
    required this.trustStaleBody,
    required this.trustAgainAction,
    required this.removeTrustAction,
    required this.evidencePackTitle,
    required this.symptomClusterTitle,
    required this.patternsFooter,
    required this.yourLast7Days,
    required this.nothingLoggedWeek,
    required this.entriesPerDay,
    required this.weekdayInitials,
    required this.careTitle,
    required this.careBody,
    required this.formatDoctorReport,
    required this.formatFhir,
    required this.formatResearchCsv,
    required this.formatDataQuality,
    required this.segmentReport,
    required this.segmentQuality,
    required this.plusLockedBody,
    required this.seePlusAction,
    required this.copyTooltip,
    required this.printablePdfTooltip,
    required this.reportLanguageLabel,
    required this.reportLanguageBoth,
    required this.reportWindowLabel,
    required this.reportWindowAll,
    required this.reportWindow30,
    required this.reportWindow14,
    required this.reportPacksLabel,
    required this.reportPacksNoneHint,
    required this.careTeamTitle,
    required this.careTeamBody,
    required this.careTeamEmpty,
    required this.appointmentsTitle,
    required this.last24Title,
    required this.last24Empty,
    required this.verify24Body,
    required this.historyTitle,
    required this.historyHint,
    required this.historySearchHint,
    required this.historyEmpty,
    required this.appointmentsEmpty,
    required this.addAppointmentAction,
    required this.appointmentTitleHint,
    required this.appointmentProviderHint,
    required this.appointmentLocationHint,
    required this.appointmentNotesHint,
    required this.appointmentWhenLabel,
    required this.nextAppointmentTitle,
    required this.addProviderAction,
    required this.providerNameHint,
    required this.providerRoleHint,
    required this.providerContactHint,
    required this.backupTitle,
    required this.backupBody,
    required this.exportBackupAction,
    required this.importBackupAction,
    required this.setBackupPasswordTitle,
    required this.backupPasswordTitle,
    required this.passwordLabel,
    required this.typeAgainLabel,
    required this.passwordNoRecovery,
    required this.continueAction,
    required this.passwordsDontMatch,
    required this.replaceEverythingTitle,
    required this.replaceEverythingBody,
    required this.replaceEverythingAction,
    required this.couldNotReadFile,
    required this.backupRestored,
    required this.backupShareSubject,
    required this.backupShareText,
    required this.recipesTitle,
    required this.recipesIntro,
    required this.photoImportAction,
    required this.recipesEmpty,
    required this.addRecipeHeading,
    required this.editRecipeHeading,
    required this.recipeFallbackTitle,
    required this.deleteRecipeTitle,
    required this.keepItAction,
    required this.deleteAction,
    required this.stepsTitle,
    required this.notesTitle,
    required this.recipeGone,
    required this.editRecipeTooltip,
    required this.deleteRecipeTooltip,
    required this.recipeTitleLabel,
    required this.recipeSourceLabel,
    required this.recipeSourceHint,
    required this.recipeIngredientsLabel,
    required this.recipeStepsLabel,
    required this.recipeNotesHint,
    required this.saveRecipeAction,
    required this.reviewRecipeHeading,
    required this.reviewRecipeIntro,
    required this.cookbookPhotoSource,
    required this.chooseMychartPdfAction,
    required this.importFileUnreadable,
    required this.medicationNameLabel,
    required this.doseDirectionsLabel,
    required this.timesOfDayLabel,
    required this.chipAlreadyScheduled,
    required this.chipAsNeeded,
    required this.chipNoDirectionsDoc,
    required this.chipNoDirectionsPhoto,
    required this.importPhotoMedsTitle,
    required this.importPhotoMedsBody,
    required this.chooseSheetPhotoAction,
    required this.photoSheetUnreadable,
    required this.photoNoMedsFound,
    required this.importPantryPhotoTitle,
    required this.importPantryPhotoBody,
    required this.choosePackagingPhotoAction,
    required this.photoPackageUnreadable,
    required this.photoNoTextFound,
    required this.pantryPhotoReviewBody,
    required this.productNameLabel,
    required this.setUseByDateAction,
    required this.linesFromPhotoTitle,
    required this.importRecipePhotoTitle,
    required this.importRecipePhotoBody,
    required this.choosePagePhotoAction,
    required this.photoPageUnreadable,
    required this.photoNoRecipeFound,
    required this.cameraPermissionOff,
    required this.cameraUnsupported,
    required this.verdictDisclaimer,
    required this.sourceAllergensList,
    required this.sourceIngredients,
    required this.importFromMychart,
    required this.importCardBody,
    required this.importReviewTitle,
    required this.importReviewBody,
    required this.importMedicationsHeading,
    required this.importCareTeamHeading,
    required this.roleLabel,
    required this.contactLabel,
    required this.chipAlreadySaved,
    required this.importNothingFound,
    required this.primaryCareRole,
    required this.prescriberRole,
    required this.importFromMychartBody,
    required this.doctorReportPdfTitle,
    required this.medSchedulesTitle,
    required this.medSchedulesBody,
    required this.noSchedulesYet,
    required this.addScheduledMedAction,
    required this.doseExampleLabel,
    required this.glutenStatusLabel,
    required this.scheduleNeedsNameTime,
    required this.removeScheduleTooltip,
    required this.importPharmacyPhotoAction,
    required this.whyThisVerdict,
    required this.provNoIngredients,
    required this.provNoDeclaration,
    required this.provCertificationUnknown,
    required this.refreshDataAction,
    required this.dataRefreshedSnack,
    required this.confidenceStrong,
    required this.confidenceModerate,
    required this.confidenceEarly,
    required this.digestTitle,
    required this.digestNoPattern,
    required this.privacySectionTitle,
    required this.privacySectionBody,
    required this.privacyTitle,
    required this.privacyBody,
    required this.privacyLedgerStarts,
    required this.privacyNoCalls,
    required this.privacyExportAction,
    required this.privacyAllBarcode,
    required this.privacyOutcomeFound,
    required this.privacyOutcomeNotFound,
    required this.privacyOutcomeFailed,
    required this.lastBackupToday,
    required this.lastBackupOneDay,
    required this.noBackupYet,
    required this.backupOldWarning,
    required this.importHubBody,
    required this.importTitle,
    required this.importSourceMychartTitle,
    required this.importSourceMychartBody,
    required this.importSourceBottleTitle,
    required this.importSourceBottleBody,
    required this.importSourcePharmacyTitle,
    required this.importSourcePharmacyBody,
    required this.importSourceDocumentTitle,
    required this.importSourceDocumentBody,
    required this.takePhotoAction,
    required this.choosePdfAction,
    required this.chooseFromGalleryAction,
    required this.addAnotherPhotoAction,
    required this.bottleInstructions,
    required this.chipCheckThis,
    required this.badgeBottle,
    required this.badgePharmacy,
    required this.badgeMychart,
    required this.badgeDocument,
    required this.importSourceReportTitle,
    required this.importSourceReportBody,
    required this.documentReviewTitle,
    required this.documentTitleLabel,
    required this.documentDateLabel,
    required this.heartRateLabel,
    required this.rhythmLabel,
    required this.prIntervalLabel,
    required this.qrsDurationLabel,
    required this.qtcIntervalLabel,
    required this.axisLabel,
    required this.interpretationLabel,
    required this.extractedTextLabel,
    required this.documentReviewNote,
    required this.noTextFoundNote,
    required this.savedDocumentsTitle,
    required this.ekgKindLabel,
    required this.reportKindLabel,
    required this.documentSavedSnack,
    required this.documentSaveFailed,
    required this.deleteDocumentTitle,
    required this.pharmacyRole,
    required this.keepLabelPhotoLabel,
    required this.photoOfBottleAction,
    required this.doseByBottleTitle,
    required this.doseByBottleBody,
    required this.logTakenNowAction,
    required this.doseNoMatchBody,
    required this.reviewAsImportAction,
    required this.cuffPhotoAction,
    required this.cuffPrefillNote,
    required this.addPhotoAction,
    required this.photoAttached,
    required this.removePhotoAction,
    required this.photoReadFailed,
    required this.deleteVitalsEntry,
    required this.deleteSymptomEntry,
    required this.deleteMealEntry,
    required this.deleteMedicationEntry,
    required this.deletePainEntry,
    required this.deleteBristolEntry,
    required this.trustAddedAnnounce,
    required this.trustRemovedAnnounce,
    required this.itemNameRequiredError,
    required this.passwordEmptyError,
    required this.scheduleNameRequiredError,
    required this.scheduleTimesRequiredError,
    required this.plusTitle,
    required this.plusHeadline,
    required this.plusFreeStaysFree,
    required this.plusAddsTitle,
    required this.plusAddsPacks,
    required this.plusAddsFhir,
    required this.plusAddsReports,
    required this.plusAddsSupport,
    required this.plusYearlyTitle,
    required this.plusYearlySubtitle,
    required this.plusLifetimeTitle,
    required this.plusLifetimeSubtitle,
    required this.plusStoreUnavailable,
    required this.plusProductsUnavailable,
    required this.plusPurchaseFailed,
    required this.plusRestoreChecking,
    required this.plusRestoreFailed,
    required this.restorePurchases,
    required this.plusRestoreBody,
    required this.allergyProfileTitle,
    required this.plusCardBody,
    required this.priceYearlyLabel,
    required this.priceLifetimeLabel,
    required this.conditionPacksTitle,
    required this.conditionPacksBody,
    required this.chipActiveLabel,
    required this.chipPlusLabel,
    required this.demoModeTitle,
    required this.demoModeBody,
    required this.demoModeSwitchLabel,
    required this.chipDemoLabel,
    required this.demoClearAllLabel,
    required this.demoDataBannerLabel,
    required this.demoTierTitle,
    required this.demoTierNoneLabel,
    required this.demoResetDataLabel,
    required this.demoResetTitle,
    required this.demoResetBody,
    required this.demoResetDoneSnack,
    required this.plusDemoBannerBody,
    required this.careDemoTierHint,
    required this.backupDemoNotice,
    required this.backupShareSubjectDemo,
    required this.backupShareTextDemo,
    required this.appThemeTitle,
    required this.appThemeBody,
    required this.themeInUse,
    required this.themeTapToUse,
    required this.doctorReportCardTitle,
    required this.doctorReportCardBody,
    required this.backupCardTitle,
    required this.backupCardBody,
    required this.histamineWatchlistTitle,
    required this.histamineWatchlistBody,
    required this.watchAllergensTitle,
    required this.watchAllergensBody,
    required this.customEntriesTitle,
    required this.addAllergenLabel,
    required this.addAllergenHint,
    required this.profilePrivacyNote,
    required this.packPartOfPlusSnack,
    required this.profileSavedSnack,
    required this.widgetScanLabel,
    required this.widgetScanSubtitle,
    required this.widgetLogLabel,
    required this.widgetLogSubtitle,
    required this.widgetSymptomLabel,
    required this.widgetSymptomSubtitle,
    required this.widgetPantrySubtitle,
    required this.widgetTodaySubtitle,
    required this.widgetStreakNone,
    required this.widgetStreakToday,
    required this.widgetStreakOneDay,
    required this.widgetNoMedsLeft,
    required this.episodesInsightsTitle,
    required this.episodesInsightsFactorNonGf,
    required this.episodesInsightsFactorRestaurant,
    required this.episodesInsightsNote,
    required this.episodesTitle,
    required this.episodesSuggestedHeading,
    required this.episodesYoursHeading,
    required this.episodesConfirm,
    required this.episodesFixDates,
    required this.episodesNotAnEpisode,
    required this.episodesAdd,
    required this.episodesEmpty,
    required this.episodesOngoing,
    required this.episodesLoadError,
    required this.episodesRetry,
    required this.episodesDeleteTitle,
    required this.episodesDeleteBody,
    required this.episodesDeleteConfirm,
    required this.episodesCancel,
    required this.episodesEndEpisode,
    required this.episodesReopen,
    required this.episodesReopenBody,
    required this.episodesNotesHint,
    required this.episodesSave,
    required this.episodesStillOngoing,
    required this.episodesPickEndDate,
    required this.episodesNotFound,
    required this.episodesOneDay,
    required this.episodesDayCount,
    required this.episodesAutoGroup,
    required this.episodesAutoGroupBody,
    required this.medTrialTitle,
    required this.medTrialAdd,
    required this.medTrialName,
    required this.medTrialNameHint,
    required this.medTrialDose,
    required this.medTrialDoseHint,
    required this.medTrialVerdict,
    required this.medTrialHelped,
    required this.medTrialNoEffect,
    required this.medTrialWorse,
    required this.medTrialNotes,
    required this.medTrialNotesHint,
    required this.medTrialDate,
    required this.medTrialSave,
    required this.medTrialEmpty,
    required this.medTrialDelete,
    required this.medTrialNameNeeded,
  });

  final bool isSpanish;

  // Shell navigation.
  final String navToday;
  final String navLog;
  final String navPantry;
  final String navInsights;
  final String navCare;
  final String profileTooltip;

  /// Profile language section.
  final String languageLabel;
  final String languageBody;

  // Today.
  final String goodMorning;
  final String goodAfternoon;
  final String goodEvening;
  final List<String> months;
  final List<String> weekdays;
  final String noSlipsLogged;
  final String slipToday;
  final String todayWelcomeTitle;
  final String todayWelcomeBody;
  final String makeFirstLog;
  final String scanAFood;
  final String scanAFoodBody;
  final String mealsToday;
  final String checkIns;
  final String pantryItems;
  final String quickLog;
  final String mealWord;
  final String symptomWord;
  final String medWord;
  final String moodWord;
  final String favorites;
  final String repeatLastMeal;
  final String logIt;
  final String noFoodsListed;
  final String recentVitals;
  final String medsActionTitle;
  final String medsNotLoggedYet;
  final String medsNoDosesScheduled;
  final String medsAllCaughtUp;
  final String medsNoDosesToday;
  final String medsAddSchedule;

  /// Pain and Bristol scale cards (2026-12-06): the Log hub's
  /// one-tap scale buttons. Labels and descriptions come from
  /// the reference charts (Center for Complex Neurology pain
  /// scale; Bristol Stool Scale; stool-color guide) in both
  /// languages; the lists are indexed by level/type, so the
  /// parity test's length checks cover them.
  final String painAction;
  final String painHubHint;
  final String bristolAction;
  final String bristolHubHint;
  final String painCardTitle;
  final String bristolCardTitle;

  /// Pain level labels and descriptions, index 0 = level 1.
  final List<String> painLevelLabels;
  final List<String> painLevelDescriptions;

  /// Bristol type labels and descriptions, index 0 = Type 1.
  final List<String> bristolTypeLabels;
  final List<String> bristolTypeDescriptions;

  /// Stool color names, in [kStoolColorKeys] order.
  final List<String> stoolColorNames;
  final String bristolColorTitle;
  final String bristolColorHint;

  /// The guide's clinical guidance for the three flag colors
  /// (khaki/clay, red/maroon, black), plain language,
  /// reason first — one line per color.
  final String bristolFlagNote;
  final String scaleSaveFailedTitle;
  final String dailyPainTitle;
  final String dailyBristolTitle;
  final String zaraCompanion;
  final String zaraCelebrating;
  final String zaraCaution;
  final String zaraResting;
  final String zaraMedOnTime;
  final String zaraMedLate;
  final String zaraMedMissed;
  final String takenAction;
  final String markAllDueTakenAction;
  final String feelingWellAction;
  final String feelingWellLogged;
  final String symptomSavedTitle;
  final String logResultTitle;
  final String logResultIntro;
  final String logResultFromVoice;
  final String logResultEditTitle;
  final String logResultRemoveTitle;
  final String logResultRemoveBody;
  final String logResultEmpty;
  final String dailyReportTitle;
  final String dailySummaryTitle;
  final String dailyReportEmpty;
  final String dailyShareAction;
  final String dailySymptomsTitle;
  final String dailyMedicationsTitle;
  final String dailyMealsTitle;
  final String dailyVitalsTitle;
  final String symptomSaveFailedTitle;
  final String viewLogReportAction;
  final String doneAction;
  final String symptomReportTitle;
  final String symptomReportEmpty;
  final String sourceManualLabel;
  final String sourceFeelingWellLabel;
  final String severityNoneWord;
  final String reportPreviousDay;
  final String reportNextDay;
  final String skipAction;
  final String takenState;
  final String skippedState;
  final String patternToWatch;
  final String loggedToday;
  final String nothingYet;
  final String couldNotLoadToday;
  final String howDoYouFeel;
  final String howDoYouFeelBody;
  final String feelingOkay;
  final String feelingNotGreat;
  final String feelingBad;
  final String sameAsYesterday;
  final String sameAsYesterdayBody;
  final String anythingToAdd;
  final String anythingToAddBody;
  final String addALog;

  // Onboarding.
  final String onboardingWelcome;
  final String onboardingBody;
  final String pickALanguage;
  final String pickALook;
  final String pickALookBody;
  final String guidedMode;
  final String guidedModeBody;
  final String getStarted;
  final String onboardingDisclaimer;
  final String onboardingPickPacks;
  final String onboardingPickPacksBody;
  final String onboardingPickAtLeastOne;

  // Flare check-in.
  final String flareTitle;
  final String flareWhatSymptom;
  final String flareSeverity;
  final String flareTellMe;
  final String flareTellMeHint;
  final String flareWhenNow;
  final String flareWhenEarlier;
  final String flareSave;

  /// Words for severities 1..5, mild to severe. Faces pair with
  /// these in the UI so severity is never a bare number.
  final List<String> severityWords;

  // Log page.
  final String favoriteMeals;
  final String oneTapLogsAgain;
  final String recentMeals;
  final String tapToRefill;
  final String logASymptom;

  // Backfill (2026-12-07, Flair borrow): the "logged on" date row
  // on the symptom log page.
  final String logDateLabel;
  final String logDateToday;
  final String loggedBefore;
  final String selectedSymptomsLabel;
  final String removeAction;
  final String notListedSymptom;
  final String symptomSearchLabel;
  final String notListedHint;
  final String typedSymptomNote;
  final String factorsLabel;
  final String addYourOwnFactor;
  final String addFactorHint;
  final String addAction;
  final String severityLabel;
  final String notesOptional;
  final String symptomNotesHint;
  final String logSymptomAction;
  final String logAMeal;
  final String foodsLabel;
  final String foodsHint;
  final String mealNotesHint;
  final String glutenFree;
  final String ateOut;
  final String saveAsFavorite;
  final String logMealAction;
  final String headsUpPrefix;
  final String headsUpSuffix;
  final String logAMedication;
  final String medName;
  final String doseOptional;
  final String medNotesHint;
  final String takenChip;
  final String skippedChip;
  final String logMedicationAction;
  final String logVitals;
  final String vitalsBody;
  final String heartRate;
  final String systolic;
  final String diastolic;
  final String vitalsNotesHint;
  final String logVitalsAction;
  final String enterVitalFirst;

  // Quick Note (wired-up conversational capture, Tony 2026-11-21).
  final String quickNoteTitle;
  final String quickNoteHint;
  final String quickNoteUnderstood;
  final String quickNoteNothingUnderstood;
  final String quickNoteNeedsReview;
  final String quickNoteSeverityHint;
  final String quickNoteMedName;
  final String quickNoteMedNameNeeded;
  final String quickNoteFeelingWellChip;
  final String quickNoteMedWhichOne;
  final String quickNoteStartDictation;
  final String quickNoteStopDictation;
  final String quickNoteVoiceUnavailable;
  final String quickNoteHeardNothing;
  final String profileNameTitle;
  final String profileNameHint;
  final String quickNoteSave;
  final String quickNoteNothingToSave;
  final String quickNoteSaveHint;
  final String quickNoteUnrecognizedTitle;
  final String quickNoteSaveAsWrittenAction;
  final String quickNoteWhen;
  final String quickNoteMealType;
  final String quickNoteMedLate;
  final String quickNoteMedHeld;

  // Log hub footer.
  final String logHubFooterBody;
  final String logHubSeeReportAction;

  /// Display names for the four canonical meal types, in the same
  /// order as the stored values (Breakfast, Lunch, Dinner, Snack).
  final List<String> mealTypes;

  /// Display names for the three canonical vitals positions
  /// (Lying, Sitting, Standing). Stored values stay canonical.
  final List<String> vitalsPositions;
  final String visitPrepTitle;
  final String visitPrepWhatChanged;
  final String visitPrepNewSymptoms;
  final String visitPrepTopSymptoms;
  final String visitPrepQuestionsTitle;
  final String visitPrepAddQuestion;
  final String visitPrepQuestionHint;
  final String visitPrepShareAction;
  final String visitPrepNoQuestions;

  /// Guided mode chrome: "Step {a} of {b}" parts.
  final String guidedStepOf;
  final String guidedNext;
  final String guidedBack;

  // Scan chrome.
  final String scanTitle;
  final String scanInstructions;
  final String barcodeNumber;
  final String lookUp;
  final String tryAnother;
  final String scanAnother;
  final String addToPantry;
  final String logAsMeal;
  final String saveToFavorites;
  final String ingredients;
  final String noIngredients;
  final String torch;
  final String barcodeInFrame;
  final String scanNotFoundTitle;
  final String scanFailedTitle;
  final String scanFailedBody;
  final String loggedAsMealSnack;

  String scanNotFoundBody(String barcode) => isSpanish
      ? 'El código $barcode todavía no está en la base de datos de '
            'productos. Aun así puedes registrar la comida a mano en '
            'la pestaña Registrar.'
      : 'Barcode $barcode is not in the product database yet. You '
            'can still log the food manually in the Log tab.';

  /// Profile accessibility section.
  final String accessibilityLabel;
  final String accessibilityBody;

  // Pantry (v16 string pass). Facet display labels pair with the
  // canonical facet keys the page logic switches on, same order.
  final String pantryBody;
  final String scanToAdd;
  final String addByHand;
  final String importPackagingPhoto;
  final String recipesCardSubtitle;
  final String searchPantryLabel;
  final String searchPantryHint;
  final List<String> pantryFacets;
  final String pantryEmpty;
  final String pantryNoMatch;
  final String addItemTitle;
  final String editItemTitle;
  final String nameLabel;
  final String quantityLabel;
  final String noExpiryDate;
  final String setDateAction;
  final String clearAction;
  final String cancelAction;
  final String saveAction;
  final String editTooltip;
  final String deleteTooltip;
  final String oneLessTooltip;
  final String oneMoreTooltip;
  final String runningLowTitle;

  // Pantry improvements (2026-11-20): use-first ordering, the
  // derived shopping list, sort + category controls, one-tap Use,
  // and the receipt import review. pantrySorts and pantryCategories
  // are display labels paired by index with the canonical values
  // the page logic switches on (PantrySort order, kPantryCategories),
  // same pattern as pantryFacets.
  final String useFirstTitle;
  final String useFirstBody;
  final String expiringSoonLabel;
  final String shoppingListTitle;
  final String shoppingListBody;
  final String shoppingListEmpty;
  final String boughtAction;
  final String useAction;
  final String sortByLabel;
  final List<String> pantrySorts;
  final String categoryLabel;
  final String allCategoriesLabel;
  final List<String> pantryCategories;
  final String importReceiptTitle;
  final String chooseReceiptPhotoAction;
  final String importReceiptBody;
  final String receiptReviewBody;
  final String receiptNoItems;
  final String receiptConfirmAction;
  final String includeLabel;
  final String ingredientStockTitle;
  final String notInPantryLabel;
  final String pillContains;
  final String pillCaution;
  final String pillLow;
  final String pillNoListed;
  final String noLabelDataYet;

  // My-safe-foods (v16 change set 2): the household safe list in
  // Pantry and the trust states on the Scan result card.
  final String safeListTitle;
  final String safeListBody;
  final String safeListEmpty;
  final String trustedByYou;
  final String trustThisProduct;
  final String trustStaleTitle;
  final String trustStaleBody;
  final String trustAgainAction;
  final String removeTrustAction;

  // Insights (v16 string pass).
  final String evidencePackTitle;
  final String symptomClusterTitle;
  final String patternsFooter;
  final String yourLast7Days;
  final String nothingLoggedWeek;
  final String entriesPerDay;

  /// Weekday initials Monday..Sunday for the 7-day chart.
  final List<String> weekdayInitials;

  // Care (v16 string pass), including the report language picker
  // labels and the care team section (change set 3).
  final String careTitle;
  final String careBody;
  final String formatDoctorReport;
  final String formatFhir;
  final String formatResearchCsv;
  final String formatDataQuality;
  final String segmentReport;
  final String segmentQuality;
  final String plusLockedBody;
  final String seePlusAction;
  final String copyTooltip;
  final String printablePdfTooltip;
  final String reportLanguageLabel;
  final String reportLanguageBoth;

  // Report scope (2026-12-07, Flair borrow): the window and the
  // condition picker on the Care export and the Visit Prep page.
  final String reportWindowLabel;
  final String reportWindowAll;
  final String reportWindow30;
  final String reportWindow14;
  final String reportPacksLabel;
  final String reportPacksNoneHint;
  final String careTeamTitle;
  final String careTeamBody;
  final String careTeamEmpty;
  final String appointmentsTitle;
  final String last24Title;
  final String last24Empty;
  final String verify24Body;
  final String historyTitle;
  final String historyHint;
  final String historySearchHint;
  final String historyEmpty;
  final String appointmentsEmpty;
  final String addAppointmentAction;
  final String appointmentTitleHint;
  final String appointmentProviderHint;
  final String appointmentLocationHint;
  final String appointmentNotesHint;
  final String appointmentWhenLabel;
  final String nextAppointmentTitle;
  final String addProviderAction;
  final String providerNameHint;
  final String providerRoleHint;
  final String providerContactHint;

  // Backup and restore (Care tab, v16 string pass).
  final String backupTitle;
  final String backupBody;
  final String exportBackupAction;
  final String importBackupAction;
  final String setBackupPasswordTitle;
  final String backupPasswordTitle;
  final String passwordLabel;
  final String typeAgainLabel;
  final String passwordNoRecovery;
  final String continueAction;
  final String passwordsDontMatch;
  final String replaceEverythingTitle;
  final String replaceEverythingBody;
  final String replaceEverythingAction;
  final String couldNotReadFile;
  final String backupRestored;
  final String backupShareSubject;
  final String backupShareText;

  // Recipes (v16 string pass).
  final String recipesTitle;
  final String recipesIntro;
  final String photoImportAction;
  final String recipesEmpty;
  final String addRecipeHeading;
  final String editRecipeHeading;
  final String recipeFallbackTitle;
  final String deleteRecipeTitle;
  final String keepItAction;
  final String deleteAction;
  final String stepsTitle;
  final String notesTitle;
  final String recipeGone;
  final String editRecipeTooltip;
  final String deleteRecipeTooltip;
  final String recipeTitleLabel;
  final String recipeSourceLabel;
  final String recipeSourceHint;
  final String recipeIngredientsLabel;
  final String recipeStepsLabel;
  final String recipeNotesHint;
  final String saveRecipeAction;
  final String reviewRecipeHeading;
  final String reviewRecipeIntro;
  final String cookbookPhotoSource;

  // Import surfaces (v16 string pass): MyChart PDF, pharmacy photo,
  // pantry photo, recipe photo.
  final String chooseMychartPdfAction;
  final String importFileUnreadable;
  final String medicationNameLabel;
  final String doseDirectionsLabel;
  final String timesOfDayLabel;
  final String chipAlreadyScheduled;
  final String chipAsNeeded;
  final String chipNoDirectionsDoc;
  final String chipNoDirectionsPhoto;
  final String importPhotoMedsTitle;
  final String importPhotoMedsBody;
  final String chooseSheetPhotoAction;
  final String photoSheetUnreadable;
  final String photoNoMedsFound;
  final String importPantryPhotoTitle;
  final String importPantryPhotoBody;
  final String choosePackagingPhotoAction;
  final String photoPackageUnreadable;
  final String photoNoTextFound;
  final String pantryPhotoReviewBody;
  final String productNameLabel;
  final String setUseByDateAction;
  final String linesFromPhotoTitle;
  final String importRecipePhotoTitle;
  final String importRecipePhotoBody;
  final String choosePagePhotoAction;
  final String photoPageUnreadable;
  final String photoNoRecipeFound;

  // Scan result detail (v16 string pass): camera errors, match
  // lines, cautions, and the disclaimer, displayed in the app
  // language. The engine's own strings stay canonical English.
  final String cameraPermissionOff;
  final String cameraUnsupported;
  final String verdictDisclaimer;
  final String sourceAllergensList;
  final String sourceIngredients;

  // Unified MyChart import (v16 change set 3).
  final String importFromMychart;
  final String importCardBody;
  final String importReviewTitle;
  final String importReviewBody;
  final String importMedicationsHeading;
  final String importCareTeamHeading;
  final String roleLabel;
  final String contactLabel;
  final String chipAlreadySaved;
  final String importNothingFound;

  /// Display labels for the two canonical care-team roles the
  /// MyChart parser assigns. Stored roles stay canonical English.
  final String primaryCareRole;
  final String prescriberRole;
  final String importFromMychartBody;
  final String doctorReportPdfTitle;

  // Medication schedules section (Log tab; v16 string pass).
  final String medSchedulesTitle;
  final String medSchedulesBody;
  final String noSchedulesYet;
  final String addScheduledMedAction;
  final String doseExampleLabel;
  final String glutenStatusLabel;
  final String scheduleNeedsNameTime;
  final String removeScheduleTooltip;
  final String importPharmacyPhotoAction;

  // Verdict provenance (v17 change set 4).
  final String whyThisVerdict;
  final String provNoIngredients;
  final String provNoDeclaration;
  final String provCertificationUnknown;

  // Cache refresh (v17 change set 3).
  final String refreshDataAction;
  final String dataRefreshedSnack;

  // Shown-work confidence (v17 change set 4).
  final String confidenceStrong;
  final String confidenceModerate;
  final String confidenceEarly;

  // Weekly digest (v17 change set 3).
  final String digestTitle;
  final String digestNoPattern;

  // Privacy receipt (v17 change set 4).
  final String privacySectionTitle;
  final String privacySectionBody;
  final String privacyTitle;
  final String privacyBody;
  final String privacyLedgerStarts;
  final String privacyNoCalls;
  final String privacyExportAction;
  final String privacyAllBarcode;
  final String privacyOutcomeFound;
  final String privacyOutcomeNotFound;
  final String privacyOutcomeFailed;

  // Backup nudge (v17 change set 3).
  final String lastBackupToday;
  final String lastBackupOneDay;
  final String noBackupYet;
  final String backupOldWarning;

  // Universal import (v17 change set 1).
  final String importHubBody;
  final String importTitle;
  final String importSourceMychartTitle;
  final String importSourceMychartBody;
  final String importSourceBottleTitle;
  final String importSourceBottleBody;
  final String importSourcePharmacyTitle;
  final String importSourcePharmacyBody;
  final String importSourceDocumentTitle;
  final String importSourceDocumentBody;
  final String takePhotoAction;
  final String choosePdfAction;
  final String chooseFromGalleryAction;
  final String addAnotherPhotoAction;
  final String bottleInstructions;
  final String chipCheckThis;
  final String badgeBottle;
  final String badgePharmacy;
  final String badgeMychart;
  final String badgeDocument;
  final String importSourceReportTitle;
  final String importSourceReportBody;
  final String documentReviewTitle;
  final String documentTitleLabel;
  final String documentDateLabel;
  final String heartRateLabel;
  final String rhythmLabel;
  final String prIntervalLabel;
  final String qrsDurationLabel;
  final String qtcIntervalLabel;
  final String axisLabel;
  final String interpretationLabel;
  final String extractedTextLabel;
  final String documentReviewNote;
  final String noTextFoundNote;
  final String savedDocumentsTitle;
  final String ekgKindLabel;
  final String reportKindLabel;
  final String documentSavedSnack;
  final String documentSaveFailed;
  final String deleteDocumentTitle;
  final String pharmacyRole;
  final String keepLabelPhotoLabel;

  // Camera capture: dose by bottle, cuff vitals, photo attach (v17
  // change set 2).
  final String photoOfBottleAction;
  final String doseByBottleTitle;
  final String doseByBottleBody;
  final String logTakenNowAction;
  final String doseNoMatchBody;
  final String reviewAsImportAction;
  final String cuffPhotoAction;
  final String cuffPrefillNote;
  final String addPhotoAction;
  final String photoAttached;
  final String removePhotoAction;
  final String photoReadFailed;

  // Accessibility pass strings (2026-11-09): delete tooltips,
  // announcements, field errors, Plus, Profile, widget.
  final String deleteVitalsEntry;
  final String deleteSymptomEntry;
  final String deleteMealEntry;
  final String deleteMedicationEntry;
  final String deletePainEntry;
  final String deleteBristolEntry;
  final String trustAddedAnnounce;
  final String trustRemovedAnnounce;
  final String itemNameRequiredError;
  final String passwordEmptyError;
  final String scheduleNameRequiredError;
  final String scheduleTimesRequiredError;
  final String plusTitle;
  final String plusHeadline;
  final String plusFreeStaysFree;
  final String plusAddsTitle;
  final String plusAddsPacks;
  final String plusAddsFhir;
  final String plusAddsReports;
  final String plusAddsSupport;
  final String plusYearlyTitle;
  final String plusYearlySubtitle;
  final String plusLifetimeTitle;
  final String plusLifetimeSubtitle;
  final String plusStoreUnavailable;
  final String plusProductsUnavailable;
  final String plusPurchaseFailed;
  final String plusRestoreChecking;
  final String plusRestoreFailed;
  final String restorePurchases;
  final String plusRestoreBody;
  final String allergyProfileTitle;
  final String plusCardBody;
  final String priceYearlyLabel;
  final String priceLifetimeLabel;
  final String conditionPacksTitle;
  final String conditionPacksBody;
  final String chipActiveLabel;
  final String chipPlusLabel;
  final String demoModeTitle;
  final String demoModeBody;
  final String demoModeSwitchLabel;
  final String chipDemoLabel;
  final String demoClearAllLabel;
  final String demoDataBannerLabel;
  final String demoTierTitle;
  final String demoTierNoneLabel;
  final String demoResetDataLabel;
  final String demoResetTitle;
  final String demoResetBody;
  final String demoResetDoneSnack;
  final String plusDemoBannerBody;
  final String careDemoTierHint;
  final String backupDemoNotice;
  final String backupShareSubjectDemo;
  final String backupShareTextDemo;
  final String appThemeTitle;
  final String appThemeBody;
  final String themeInUse;
  final String themeTapToUse;
  final String doctorReportCardTitle;
  final String doctorReportCardBody;
  final String backupCardTitle;
  final String backupCardBody;
  final String histamineWatchlistTitle;
  final String histamineWatchlistBody;
  final String watchAllergensTitle;
  final String watchAllergensBody;
  final String customEntriesTitle;
  final String addAllergenLabel;
  final String addAllergenHint;
  final String profilePrivacyNote;
  final String packPartOfPlusSnack;
  final String profileSavedSnack;
  final String widgetScanLabel;
  final String widgetScanSubtitle;
  final String widgetLogLabel;
  final String widgetLogSubtitle;
  final String widgetSymptomLabel;
  final String widgetSymptomSubtitle;
  final String widgetPantrySubtitle;
  final String widgetTodaySubtitle;
  final String widgetStreakNone;
  final String widgetStreakToday;
  final String widgetStreakOneDay;
  final String widgetNoMedsLeft;

  /// The Yao episode layer's card in Insights (v25).
  final String episodesInsightsTitle;
  final String episodesInsightsFactorNonGf;
  final String episodesInsightsFactorRestaurant;
  final String episodesInsightsNote;

  // Episodes (Yao Stripe episode layer, Q12.3, Tony 2026-11-23).
  final String episodesTitle;
  final String episodesSuggestedHeading;
  final String episodesYoursHeading;
  final String episodesConfirm;
  final String episodesFixDates;
  final String episodesNotAnEpisode;
  final String episodesAdd;
  final String episodesEmpty;
  final String episodesOngoing;
  final String episodesLoadError;
  final String episodesRetry;
  final String episodesDeleteTitle;
  final String episodesDeleteBody;
  final String episodesDeleteConfirm;
  final String episodesCancel;
  final String episodesEndEpisode;
  final String episodesReopen;
  final String episodesReopenBody;
  final String episodesNotesHint;
  final String episodesSave;
  final String episodesStillOngoing;
  final String episodesPickEndDate;
  final String episodesNotFound;
  final String episodesOneDay;
  final String episodesDayCount;
  final String episodesAutoGroup;
  final String episodesAutoGroupBody;

  // Medication trials (Q12.4, Tony 2026-11-23). "Trial" here is the
  // person's own trial of a medication — never a Stripe trial period.
  final String medTrialTitle;
  final String medTrialAdd;
  final String medTrialName;
  final String medTrialNameHint;
  final String medTrialDose;
  final String medTrialDoseHint;
  final String medTrialVerdict;
  final String medTrialHelped;
  final String medTrialNoEffect;
  final String medTrialWorse;
  final String medTrialNotes;
  final String medTrialNotesHint;
  final String medTrialDate;
  final String medTrialSave;
  final String medTrialEmpty;
  final String medTrialDelete;
  final String medTrialNameNeeded;

  String scheduleTimeInvalidError(String bad) => isSpanish
      ? '"$bad" no es una hora válida. Usa horas como 08:00.'
      : '"$bad" is not a valid time. Use times like 08:00.';
  String plusHeadlineHas(String label) => isSpanish
      ? 'Tienes Plus: $label. Gracias.'
      : 'You have Plus: $label. Thank you.';
  String buyPlusAction(String title) =>
      isSpanish ? 'Comprar $title' : 'Buy $title';
  String profilePackActive(String packName) =>
      isSpanish ? 'Paquete $packName activo.' : '$packName pack active.';
  String profilePacksActiveCount(int count) =>
      isSpanish ? '$count paquetes activos.' : '$count packs active.';
  String get lastPackGuardMessage => isSpanish
      ? 'Necesitas al menos un paquete activo.'
      : 'You need at least one pack active.';
  String profileWatching(String list) =>
      isSpanish ? 'Vigilando: $list' : 'Watching: $list';
  String profilePlusCustom(int count) =>
      isSpanish ? ', más $count personalizados' : ', plus $count custom';
  String plusCardActive(String label) => isSpanish
      ? 'Plus activo: $label. Gracias.'
      : 'Plus active: $label. Thank you.';
  String demoActiveCountLine(int count) => isSpanish
      ? 'Paquetes de demostración activos: $count'
      : 'Demo packs on: $count';
  String packContentsLine(int symptoms, int factors, bool plus) => isSpanish
      ? '$symptoms síntomas, $factors factores precargados.${plus ? ' Plus.' : ''}'
      : '$symptoms symptoms, $factors factors preloaded.${plus ? ' Plus.' : ''}';
  String currentThemeLine(String name) =>
      isSpanish ? 'Actual: $name' : 'Current: $name';
  String widgetStreakDays(int days) =>
      isSpanish ? 'Sin gluten: $days días' : 'Gluten-free: $days days';
  String widgetNextMed(String time) =>
      isSpanish ? 'Siguiente medicamento: $time' : 'Next med $time';

  // -- Interpolated strings (methods, so values stay typed) ---------

  String daysGlutenFree(int days) =>
      isSpanish ? '$days días sin gluten' : '$days days GF';

  String oneDayGlutenFree() => isSpanish ? '1 día sin gluten' : '1 day GF';

  // Slash form, never "4 of 5": next to a Factors list that
  // read as "4 of 5 factors" (owner report, 2026-12-09).
  String severityOf(int severity) =>
      isSpanish ? 'gravedad $severity/5' : 'severity $severity/5';

  String severityWord(int severity) =>
      severityWords[(severity - 1).clamp(0, severityWords.length - 1)];

  /// Correction audit trail (2026-12-13): the optional note
  /// field in the edit dialogs, and the what-changed lines
  /// shown beside a corrected entry. Methods, like the other
  /// interpolated strings, so the const tables do not change.
  String get correctionNoteLabel => isSpanish
      ? 'Nota de corrección (opcional)'
      : 'Correction note (optional)';

  String get correctionNoteHint => isSpanish
      ? 'Qué estaba mal, en tus palabras'
      : 'What was wrong, in your words';

  /// The entry's correction lines in this language, or '' when
  /// it was never corrected.
  String correctionLines(List<LogCorrection> corrections) =>
      formatCorrections(corrections, spanish: isSpanish);

  /// Pain scale display (2026-12-06): the level's label and
  /// description, and the one-line "Pain 7 · Unmanageable"
  /// form used by Today, the Daily Report, and the log result
  /// card. Levels clamp rather than crash on a bad value.
  String painLevelLabel(int level) =>
      painLevelLabels[(level - 1).clamp(0, painLevelLabels.length - 1)];

  String painLevelDescription(int level) =>
      painLevelDescriptions[(level - 1).clamp(
        0,
        painLevelDescriptions.length - 1,
      )];

  String painLevelLine(int level) =>
      '$painAction $level · ${painLevelLabel(level)}';

  /// Bristol display (2026-12-06): the type's label and
  /// description, and the one-line form with the stool color
  /// when one was picked ("Bristol Type 4 · Classic brown").
  String bristolTypeLabel(int type) =>
      bristolTypeLabels[(type - 1).clamp(0, bristolTypeLabels.length - 1)];

  String bristolTypeDescription(int type) =>
      bristolTypeDescriptions[(type - 1).clamp(
        0,
        bristolTypeDescriptions.length - 1,
      )];

  /// The stored color key's display name; an unknown key shows
  /// as stored rather than crashing the row.
  String stoolColorName(String key) {
    final index = kStoolColorKeys.indexOf(key);
    if (index < 0 || index >= stoolColorNames.length) return key;
    return stoolColorNames[index];
  }

  String bristolTypeLine(int type, String? color) {
    final base = 'Bristol ${bristolTypeLabel(type)}';
    if (color == null) return base;
    return '$base · ${stoolColorName(color)}';
  }

  String latestSymptom(String symptom, int severity) => isSpanish
      ? 'Último síntoma: $symptom (${severityOf(severity)})'
      : 'Latest symptom: $symptom (${severityOf(severity)})';

  String loggedAgain(String label) =>
      isSpanish ? 'Registrado otra vez: $label' : 'Logged again: $label';

  String doseTaken(String label) =>
      isSpanish ? 'Tomada: $label' : 'Taken: $label';

  String doseSkipped(String label) =>
      isSpanish ? 'Omitida: $label' : 'Skipped: $label';

  String dosesTakenBulk(int count) => isSpanish
      ? (count == 1
            ? 'Se registró 1 dosis como tomada'
            : 'Se registraron $count dosis como tomadas')
      : (count == 1
            ? 'Logged 1 dose as taken'
            : 'Logged $count doses as taken');

  /// Med action card (2026-12-06): when meds were last logged.
  String medsLastLoggedToday(String time) =>
      isSpanish ? 'Último registro hoy $time' : 'Last logged today $time';

  String medsLastLoggedYesterday(String time) =>
      isSpanish ? 'Último registro ayer $time' : 'Last logged yesterday $time';

  String medsLastLoggedDate(String dateTime) =>
      isSpanish ? 'Último registro $dateTime' : 'Last logged $dateTime';

  /// Med action card (2026-12-06): the due-now hint.
  String medsDueNow(int count) => isSpanish
      ? (count == 1 ? '1 dosis por tomar' : '$count dosis por tomar')
      : (count == 1 ? '1 dose due now' : '$count doses due now');

  String medsNextDose(String time) =>
      isSpanish ? 'Próxima dosis $time' : 'Next dose $time';

  String containsGlutenNote() =>
      isSpanish ? ' · contiene gluten' : ' · contains gluten';

  String mealLogged(String mealTypeDisplay) =>
      isSpanish ? 'Registrado: $mealTypeDisplay' : 'Logged: $mealTypeDisplay';

  String symptomLogged(String symptom, int severity) => isSpanish
      ? 'Registrado: $symptom, ${severityOf(severity)}'
      : 'Logged: $symptom, ${severityOf(severity)}';

  String quickNoteSaved(int count) => isSpanish
      ? 'Nota rápida guardada: $count registros'
      : 'Quick Note saved: $count entries';

  /// Zara's mirror description: she feels the picked symptoms
  /// with the user. [symptoms] arrives already localized for
  /// display; Zara is a companion here, never a diagnosis.
  String zaraMirroring(String symptoms) => isSpanish
      ? 'Zara lo siente contigo: $symptoms'
      : 'Zara feels it with you: $symptoms';

  String vitalsLogged(String positionDisplay) => isSpanish
      ? 'Signos registrados: $positionDisplay'
      : 'Logged vitals: $positionDisplay';

  String medicationLogged(String name, bool taken) => isSpanish
      ? 'Registrado: $name (${taken ? 'tomada' : 'omitida'})'
      : 'Logged: $name (${taken ? 'taken' : 'skipped'})';

  String headsUp(String labels) => '$headsUpPrefix ($labels). $headsUpSuffix';

  String verdictContains(String names) =>
      isSpanish ? 'Contiene: $names' : 'Contains: $names';

  String get verdictCaution =>
      isSpanish ? 'Precaución: revisa la etiqueta' : 'Caution: check the label';

  String get verdictNoneFound => isSpanish
      ? 'Sin alérgenos registrados en los datos de la etiqueta'
      : 'No listed allergens found on the label data';

  String addedToPantry(String name) =>
      isSpanish ? 'Añadido a la despensa: $name' : 'Added to pantry: $name';

  String get inPantryLabel => isSpanish ? 'En la despensa' : 'In pantry';

  String get savedToFavorites => isSpanish
      ? 'Guardado en favoritos. Encuéntralo en Hoy.'
      : 'Saved to favorites. Find it on Today.';

  String checkInSaved(String feeling) =>
      isSpanish ? 'Registro guardado: $feeling' : 'Check-in saved: $feeling';

  /// The save-failure message (2026-12-04): plain about what
  /// happened, with the app's reported reason attached. Wording
  /// covers a partial multi-entry save too — it says the save did
  /// not finish, never that nothing was saved.
  String symptomSaveFailedMessage(String reason) => isSpanish
      ? 'El guardado no se completó. La aplicación informó: $reason'
      : 'The save did not finish. The app reported: $reason';

  /// The Quick Note never-vanish dialog (2026-12-04): the exact
  /// words heard, and the save-as-written offer.
  String quickNoteUnrecognizedBody(String text) => isSpanish
      ? 'Escuché: "$text". Nada coincidió con un síntoma, una comida '
            'o un medicamento conocidos, así que todavía no se guardó '
            'nada. Puedes guardarlo como un síntoma, exactamente como '
            'está escrito.'
      : 'I heard: "$text". Nothing in it matched a known symptom, '
            'meal, or medication, so nothing has been saved yet. You '
            'can save it as a symptom, exactly as written.';

  /// The symptom log report's day header ("Dec 4, 2026" /
  /// "4 de dic de 2026").
  String reportDayLabel(DateTime day) {
    const monthsEn = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sept',
      'Oct',
      'Nov',
      'Dec',
    ];
    const monthsEs = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sept',
      'oct',
      'nov',
      'dic',
    ];
    return isSpanish
        ? '${day.day} de ${monthsEs[day.month - 1]} de ${day.year}'
        : '${monthsEn[day.month - 1]} ${day.day}, ${day.year}';
  }

  String guidedStep(int step, int total) =>
      isSpanish ? 'Paso $step de $total' : 'Step $step of $total';

  // -- v16 interpolated strings --------------------------------------

  String expiresOn(String date) =>
      isSpanish ? 'Vence el $date' : 'Expires $date';

  String expiredOn(String date) =>
      isSpanish ? 'Venció el $date' : 'Expired $date';

  String removedSnack(String name) =>
      isSpanish ? 'Eliminado: $name' : 'Removed: $name';

  String usedOneSnack(String name) =>
      isSpanish ? 'Usado: $name' : 'Used one: $name';

  String boughtSnack(String name) =>
      isSpanish ? 'Comprado y repuesto: $name' : 'Bought, restocked: $name';

  String receiptAddedSnack(int count) => isSpanish
      ? 'Recibo añadido: $count artículos a la despensa'
      : 'Receipt added: $count items to the pantry';

  String andMore(int count) =>
      isSpanish ? ', y $count más' : ', and $count more';

  String leftCount(String quantity) =>
      isSpanish ? 'quedan $quantity' : '$quantity left';

  String trustedOn(String date) =>
      isSpanish ? 'Marcado el $date' : 'Marked on $date';

  String insightsBasedOn(int symptoms, int meals) => isSpanish
      ? 'Según $symptoms síntomas y $meals comidas registradas hasta ahora.'
      : 'Based on $symptoms symptoms and $meals meals logged so far.';

  String couldNotLoadInsights(String error) => isSpanish
      ? 'No se pudieron cargar los patrones: $error'
      : 'Could not load insights: $error';

  String mostRecentLine(String summary) =>
      isSpanish ? 'Más reciente: $summary' : 'Most recent: $summary';

  String episodeConfidenceTitle(String level) => isSpanish
      ? 'Confianza del último episodio: $level'
      : 'Latest episode confidence: $level';

  // The episode layer in Insights (v25, Q12.6): shown separately
  // from the background detector's findings, never merged with
  // them. "Preceded" language only — this layer never claims a
  // cause.
  String episodesInsightsCount(int count, int open) => isSpanish
      ? '$count episodios confirmados${open > 0 ? ', $open en curso' : ''}.'
      : '$count confirmed episodes${open > 0 ? ', $open still ongoing' : ''}.';

  String episodesInsightsMean(String days) => isSpanish
      ? 'Duración promedio: $days días.'
      : 'Average length: $days days.';

  String episodesInsightsPreceded(String factor, int hits, int of) => isSpanish
      ? '$factor precedieron a $hits de $of episodios '
            '(en las 48 horas previas).'
      : '$factor came before $hits of $of episodes '
            '(in the prior 48 hours).';

  String episodesInsightsMedLine(
    String name,
    int helped,
    int noEffect,
    int worse,
  ) => isSpanish
      ? '$name: ayudó $helped, sin efecto $noEffect, '
            'lo empeoró $worse.'
      : '$name: helped $helped, no effect $noEffect, '
            'made it worse $worse.';

  String exposureScoreBody(String score, String factors) => isSpanish
      ? 'Puntuación $score de 1.00. $factors Una puntuación pesa cómo '
            'coincide el registro; no es prueba de una exposición.'
      : 'Score $score out of 1.00. $factors A score weighs how the '
            'log lines up; it is not proof of an exposure.';

  String noPatternsNeedMore(int minHits, int episodes) => isSpanish
      ? 'Aún no hay patrones. El detector necesita al menos $minHits '
            'episodios importantes (gravedad 3 o más) antes de buscar '
            'patrones. Tienes $episodes. Los primeros patrones suelen '
            'tardar unas semanas de registro: es cuestión de tiempo, '
            'no de que estés haciendo algo mal.'
      : 'No patterns yet. The detector needs at least $minHits '
            'significant episodes (severity 3 or more) before it can '
            'look for patterns. You have $episodes. First patterns '
            'usually take a few weeks of logging: that is a matter '
            'of time, not of doing anything wrong.';

  String get noPatternsKeepLogging => isSpanish
      ? 'Aún no se detectaron patrones posibles. Sigue registrando; '
            'los patrones se basan en episodios importantes '
            '(gravedad 3 o más) y suelen tardar unas semanas de datos.'
      : 'No candidate patterns detected yet. Keep logging; patterns '
            'key on significant episodes (severity 3 or more) and '
            'usually take a few weeks of data.';

  String buildExportAction(String label) =>
      isSpanish ? 'Crear $label' : 'Build $label';

  /// Visit Prep intro (2026-12-07, Flair borrow): the window is a
  /// choice now (14 or 30 days), so the intro carries it.
  String visitPrepIntro(int days) => isSpanish
      ? 'Qué cambió en los últimos $days días y qué preguntar.'
      : 'What changed in the last $days days, and what to ask.';

  String visitPrepEmpty(int days) => isSpanish
      ? 'Nada registrado en los últimos $days días.'
      : 'Nothing logged in the last $days days.';

  String unlockExportAction(String label) =>
      isSpanish ? 'Desbloquear $label con Plus' : 'Unlock $label with Plus';

  String copiedSnack(String label) => isSpanish
      ? '$label copiado al portapapeles.'
      : '$label copied to clipboard.';

  String backupFailed(String error) =>
      isSpanish ? 'La copia falló: $error' : 'Backup failed: $error';

  String backupImportFailed(String error) => isSpanish
      ? 'La importación falló, no se cambió nada: $error'
      : 'Import failed, nothing was changed: $error';

  String recipeIngredientsCount(int count) =>
      isSpanish ? '$count ingredientes' : '$count ingredients';

  String recipeStepsCount(int count) =>
      isSpanish ? '$count pasos' : '$count steps';

  String deleteRecipeBody(String title) => isSpanish
      ? '"$title" se eliminará de tus recetas.'
      : '"$title" will be removed from your recipes.';

  String importMedicationsActionCount(int count) =>
      isSpanish ? 'Importar $count medicamentos' : 'Import $count medications';

  String importFoundPossibleMeds(int count) => isSpanish
      ? 'Se encontraron $count medicamentos posibles. Leer fotos no '
            'es perfecto: compara cada nombre, dosis y hora con la '
            'hoja, desmarca lo que no sea un medicamento y luego importa.'
      : 'Found $count possible medications. Photo reading is '
            'imperfect: check each name, dose and time against the '
            'sheet, uncheck anything that is not a medication, then '
            'import.';

  String alsoKnownAsChip(String name) =>
      isSpanish ? 'También conocido como $name' : 'Also known as $name';

  String genericChip(String name) =>
      isSpanish ? 'Genérico: $name' : 'Generic: $name';

  String importReadError(String error) => isSpanish
      ? 'No se pudo leer el documento ($error). Se queda en tu '
            'dispositivo de todos modos; no se envió nada a ningún lado.'
      : 'The document could not be read ($error). It stays on your '
            'device either way; nothing was sent anywhere.';

  String photoReadError(String error) => isSpanish
      ? 'No se pudo leer la foto ($error). Se queda en tu '
            'dispositivo de todos modos; no se envió nada a ningún lado.'
      : 'The photo could not be read ($error). It stays on your '
            'device either way; nothing was sent anywhere.';

  String useByLabel(String date) =>
      isSpanish ? 'Usar antes del $date' : 'Use by $date';

  String get pantryCapturePrivacy => isSpanish
      ? 'Las fotos y el video se leen en este teléfono (ML Kit), '
            'incluidos todos los códigos de barras de la imagen. '
            'Solo se envían los dígitos si se busca un producto. '
            'Revisa cada artículo antes de guardar.'
      : 'Photos and video are read on this phone (ML Kit), '
            'including every barcode in the picture. Only barcode '
            'digits are sent if a product lookup runs. Review each '
            'item before saving.';
  String get pantryChoosePhotosAction => isSpanish
      ? 'Elegir fotos (estante, etiquetas, recibo)'
      : 'Choose photos (shelf, labels, receipt)';
  String get pantryChooseVideoAction =>
      isSpanish ? 'Elegir video del estante' : 'Choose a shelf video';
  String pantrySaveAllAction(int n) =>
      isSpanish ? 'Guardar todo ($n)' : 'Save all ($n)';
  String get pantryVideoUnavailable => isSpanish
      ? 'No se pudieron leer fotogramas de ese video en este '
            'dispositivo. Prueba con fotos del estante.'
      : 'Could not read frames from that video on this device. '
            'Try shelf photos instead.';
  String get pantryAllergenHintLabel =>
      isSpanish ? 'Posible alérgeno' : 'Possible allergen';
  String get pantryGlutenFreeClaimLabel =>
      isSpanish ? 'Dice sin gluten' : 'Label says gluten-free';
  String get pantryGlutenRiskLabel =>
      isSpanish ? 'Posible gluten' : 'Possible gluten';

  String cameraProblem(String code) => isSpanish
      ? 'La cámara tuvo un problema ($code). Escribe el número del '
            'código de barras abajo, o sal y vuelve a abrir esta pestaña.'
      : 'The camera hit a problem ($code). Type the barcode number '
            'below, or leave and reopen this tab.';

  String matchListedLine(String label, String source) => isSpanish
      ? '$label: aparece en los datos de la etiqueta ($source).'
      : '$label: listed on the label data ($source).';

  String matchFoundLine(String label, String terms) => isSpanish
      ? '$label: encontrado en los ingredientes ($terms).'
      : '$label: found in the ingredients ($terms).';

  String cautionTraces(String name) => isSpanish
      ? 'Los datos de la etiqueta indican posibles trazas de $name.'
      : 'The label data lists possible traces of $name.';

  String get cautionNoIngredients => isSpanish
      ? 'La fuente de datos no lista ingredientes para este producto.'
      : 'The data source lists no ingredients for this product.';

  String get cautionNoDeclaration => isSpanish
      ? 'La fuente de datos no da ninguna declaración de alérgenos.'
      : 'The data source gives no allergen declaration.';

  String barcodeLine(String barcode) =>
      isSpanish ? 'Código de barras $barcode' : 'Barcode $barcode';

  String sourceLine(bool fromCache) => isSpanish
      ? 'Fuente: Open Food Facts'
            '${fromCache ? ' (guardado en este dispositivo)' : ''}.'
      : 'Source: Open Food Facts'
            '${fromCache ? ' (saved on this device)' : ''}.';

  /// Source line for a Brave backup result: a web-search name guess,
  /// not label data. The user must check the physical label.
  String get sourceBraveLine => isSpanish
      ? 'Fuente: búsqueda web de Brave (solo el nombre; verifique la etiqueta).'
      : 'Source: Brave web search (name only — check the physical label).';

  /// The on-card banner for a Brave backup verdict (product/UX
  /// audit, 2026-12-04): a name-only Caution must not wear the
  /// same visual authority as a label-data Caution, so the
  /// verdict card itself — not just the small source line above
  /// it — says the evidence is a name only.
  String get verdictNameOnlyBanner => isSpanish
      ? 'Solo el nombre — de una búsqueda web, no de la etiqueta. '
            'Revisa la etiqueta física antes de decidir.'
      : 'Name only — from a web search, not the label. '
            'Check the physical label before you decide.';

  String prescriberLine(String name) =>
      isSpanish ? 'Recetado por: $name' : 'Prescriber: $name';

  String saveImportAction(int count) =>
      isSpanish ? 'Guardar $count elementos' : 'Save $count items';

  String importedSnack(int meds, int team) => isSpanish
      ? 'Importado: $meds medicamentos y $team del equipo de cuidado.'
      : 'Imported: $meds medications and $team care team members.';

  String importedMedicationsSnack(int meds) => isSpanish
      ? 'Importados $meds medicamentos.'
      : 'Imported $meds medications.';

  // -- v17 interpolated strings --------------------------------------

  String provMatchedList(String name) => isSpanish
      ? '$name aparece en la lista de alérgenos declarados de la etiqueta.'
      : '$name is on the label\'s declared allergen list.';

  String provMatchedIngredients(String name) => isSpanish
      ? '$name aparece en el texto de ingredientes.'
      : '$name appears in the ingredients text.';

  String provTrace(String name) => isSpanish
      ? 'La etiqueta advierte que $name puede estar presente como traza.'
      : 'The label warns $name may be present as a trace.';

  String provCheckedNotFound(String name) => isSpanish
      ? 'Se buscó $name en los datos de la etiqueta y no se encontró.'
      : '$name was checked for in the label data and not found.';

  String dataAgeNow() =>
      isSpanish ? 'Datos de ahora mismo' : 'Data from just now';

  String dataAgeMinutes(int minutes) => isSpanish
      ? 'Datos de hace $minutes minutos'
      : 'Data from $minutes minutes ago';

  String dataAgeHours(int hours) =>
      isSpanish ? 'Datos de hace $hours horas' : 'Data from $hours hours ago';

  String dataAgeDays(int days) =>
      isSpanish ? 'Datos de hace $days días' : 'Data from $days days ago';

  String findingEvidenceCounts(int hits, int episodes, int percent) => isSpanish
      ? 'Apareció antes de $hits de $episodes días de síntomas '
            'importantes ($percent%).'
      : 'Appeared before $hits of $episodes significant symptom '
            'days ($percent%).';

  String digestCounts(int symptoms, int flares, int meals) => isSpanish
      ? 'Esta semana: $symptoms síntomas registrados, $flares días '
            'difíciles, $meals comidas.'
      : 'This week: $symptoms symptoms logged, $flares harder days, '
            '$meals meals.';

  String digestTopPattern(String summary) =>
      isSpanish ? 'Patrón principal: $summary' : 'Top pattern: $summary';

  String privacyCallsThisMonth(int count) =>
      isSpanish ? '$count llamadas este mes' : '$count calls this month';

  String privacyResponseBytes(int bytes) =>
      isSpanish ? '$bytes bytes de respuesta' : '$bytes bytes back';

  String lastBackupDays(int days) => isSpanish
      ? 'Última copia: hace $days días'
      : 'Last backup: $days days ago';

  String backupPhotosWarning(int megabytes) => isSpanish
      ? 'Esta copia incluye fotos por un total aproximado de '
            '$megabytes MB. Restaurar reemplazará todo lo que hay en '
            'la app, fotos incluidas.'
      : 'This backup includes photos totaling about $megabytes MB. '
            'Restoring will replace everything in the app, photos '
            'included.';

  String photosReadyCount(int count) =>
      isSpanish ? '$count fotos listas' : '$count photos ready';

  String doseMatchedBody(String name, String dose) => isSpanish
      ? 'Esto coincide con $name $dose de tu horario.'
      : 'This matches $name $dose from your schedule.';

  /// The two language instances.
  static const AppStrings en = AppStrings(
    isSpanish: false,
    navToday: 'Today',
    navLog: 'Log',
    navPantry: 'Pantry',
    navInsights: 'Insights',
    navCare: 'Care',
    profileTooltip: 'Profile and settings',
    languageLabel: 'Language',
    languageBody:
        'The whole app, in the language you read best. You can '
        'change this any time; nothing you logged changes.',
    goodMorning: 'Good morning',
    goodAfternoon: 'Good afternoon',
    goodEvening: 'Good evening',
    months: [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    weekdays: [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
    noSlipsLogged: 'No slips logged',
    slipToday: 'Slip today',
    todayWelcomeTitle: 'Welcome to Zebra Guardian',
    todayWelcomeBody:
        'Log a symptom, a meal, or a medication, and the app starts '
        'watching for patterns for you. Ten seconds a log is all it '
        'takes. Scanning a product checks its label against your '
        'allergy profile.',
    makeFirstLog: 'Make your first log',
    scanAFood: 'Scan a food',
    scanAFoodBody: 'Check the label for gluten and wheat before you eat',
    mealsToday: 'Meals today',
    checkIns: 'Check-ins',
    pantryItems: 'Pantry items',
    quickLog: 'Quick log',
    mealWord: 'Meal',
    symptomWord: 'Symptom',
    medWord: 'Med',
    moodWord: 'Mood',
    favorites: 'Favorites',
    repeatLastMeal: 'Repeat last meal',
    logIt: 'Log it',
    noFoodsListed: '(no foods listed)',
    recentVitals: 'Recent vitals',
    medsActionTitle: 'Meds & vitamins',
    medsNotLoggedYet: 'Not logged yet',
    medsNoDosesScheduled: 'No doses scheduled',
    medsAllCaughtUp: 'All caught up',
    medsNoDosesToday: 'No doses scheduled for today',
    medsAddSchedule: 'Add a medication',
    // Pain and Bristol scales (2026-12-06): labels and
    // descriptions transcribed from the reference charts.
    painAction: 'Pain',
    painHubHint: 'Log your pain level, 1–10',
    bristolAction: 'Bristol',
    bristolHubHint: 'Log a stool type, 1–7',
    painCardTitle: 'Where are you on the chronic pain scale?',
    bristolCardTitle: 'Where are you on the Bristol Stool Scale?',
    painLevelLabels: [
      'No pain',
      'Minimal',
      'Uncomfortable',
      'Moderate',
      'Distracting',
      'Distressing',
      'Unmanageable',
      'Intense',
      'Severe',
      'Unable to move',
    ],
    painLevelDescriptions: [
      'Have no pain',
      'Pain is hardly noticeable',
      'Bothers but can ignore it',
      'Present but can continue activities',
      'Present some of the time and unable to do some activities',
      'Present most of the time and unable to do some daily activities',
      'Painful all the time and unable to do most daily activities',
      'Pain is severe it\u2019s hard to think of anything else',
      'Pain is so extreme it\u2019s hard to think or move',
      'Pain is so unbearable and can\u2019t move. Might need to go to the ER.',
    ],
    bristolTypeLabels: [
      'Type 1',
      'Type 2',
      'Type 3',
      'Type 4',
      'Type 5',
      'Type 6',
      'Type 7',
    ],
    bristolTypeDescriptions: [
      'Separate hard lumps, like nuts (hard to pass)',
      'Sausage-shaped, but lumpy',
      'Like a sausage but with cracks on its surface',
      'Like a sausage or snake, smooth and soft',
      'Soft blobs with clear-cut edges (passed easily)',
      'Fluffy pieces with ragged edges, a mushy stool',
      'Watery, no solid pieces, entirely liquid',
    ],
    stoolColorNames: [
      'Khaki',
      'Yellowish',
      'Light brown',
      'Classic brown',
      'Dark brown',
      'Olive / brown-green',
      'Deep green',
      'Red',
      'Black',
    ],
    bristolColorTitle: 'Stool color',
    bristolColorHint:
        'Optional: pick a color, then tap a type — or tap a type on its own.',
    bristolFlagNote:
        'Khaki or clay-colored stools can mean bile isn\u2019t reaching '
        'the gut — talk with your doctor.\n'
        'Red or maroon stools can mean bleeding — get checked by a clinician.\n'
        'Black stools can mean bleeding higher in the gut — get checked promptly.',
    scaleSaveFailedTitle: 'The entry was not recorded',
    dailyPainTitle: 'Pain',
    dailyBristolTitle: 'Bristol stool',
    zaraCompanion: 'Zara, your companion',
    zaraCelebrating: 'Zara is happy',
    zaraCaution: 'Zara says check carefully',
    zaraResting: 'Zara is resting with you',
    zaraMedOnTime: 'Zara took her medicine on time too',
    zaraMedLate: 'Zara took her medicine late, and that is okay',
    zaraMedMissed: 'Zara missed her medicine too. You are not alone',
    takenAction: 'Taken',
    markAllDueTakenAction: 'Mark all due as taken',
    feelingWellAction: 'Feeling well — no symptoms',
    feelingWellLogged: 'Logged: feeling well, no symptoms.',
    symptomSavedTitle: 'Symptom recorded',
    logResultTitle: 'Log result',
    logResultIntro:
        'Here is exactly what was recorded. Fix anything that is '
        'wrong, or remove it — this is your chance to check.',
    logResultFromVoice: 'From your voice log',
    logResultEditTitle: 'Edit entry',
    logResultRemoveTitle: 'Remove this entry?',
    logResultRemoveBody: 'It will be deleted from your log.',
    logResultEmpty: 'Nothing is logged here now.',
    dailyReportTitle: 'Daily report',
    dailySummaryTitle: 'Day summary',
    dailyReportEmpty: 'Nothing was logged this day.',
    dailyShareAction: 'Share or print',
    dailySymptomsTitle: 'Symptoms',
    dailyMedicationsTitle: 'Medications',
    dailyMealsTitle: 'Meals',
    dailyVitalsTitle: 'Vitals',
    symptomSaveFailedTitle: 'The symptom was not recorded',
    viewLogReportAction: 'View log report',
    doneAction: 'Done',
    symptomReportTitle: 'Symptom log report',
    symptomReportEmpty: 'No symptoms recorded for this day.',
    sourceManualLabel: 'Symptom log',
    sourceFeelingWellLabel: 'Feeling well',
    severityNoneWord: 'None',
    reportPreviousDay: 'Previous day',
    reportNextDay: 'Next day',
    skipAction: 'Skip',
    takenState: 'Taken',
    skippedState: 'Skipped',
    patternToWatch: 'Pattern to watch',
    loggedToday: 'Logged today',
    nothingYet: 'Nothing yet. A quick log above keeps the streak alive.',
    couldNotLoadToday: 'Could not load today',
    howDoYouFeel: 'How do you feel?',
    howDoYouFeelBody:
        'One tap starts a check-in. Say it, tap it, or type it, '
        'whatever is easiest right now.',
    feelingOkay: 'Okay',
    feelingNotGreat: 'Not great',
    feelingBad: 'Bad',
    sameAsYesterday: 'Same as yesterday?',
    sameAsYesterdayBody:
        'Yesterday\u2019s meals, one tap to log them again today.',
    anythingToAdd: 'Anything to add about today?',
    anythingToAddBody:
        'A symptom, a meal, anything. Catching it now, while it is '
        'fresh, is the data your care team can use.',
    addALog: 'Add a log',
    onboardingWelcome: 'Welcome to Zebra Guardian',
    onboardingBody:
        'A calm place to log symptoms, meals, medications, and '
        'vitals, spot patterns on your own device, and bring your '
        'care team a clear report. Ten seconds a log is all it '
        'takes, and your data stays on this device.',
    pickALanguage: 'Language / Idioma',
    pickALook: 'Pick a look',
    pickALookBody:
        'You can change this any time in Settings. The whole app '
        'restyles, including this page, so try them on.',
    guidedMode: 'Guided mode',
    guidedModeBody:
        'One question at a time, in big steps. Made for foggy, '
        'tired, or painful days. You can turn this off any time in '
        'Profile.',
    getStarted: 'Get started',
    onboardingDisclaimer:
        'Patterns the app finds are candidates for discussion with '
        'your care team, never a diagnosis.',
    onboardingPickPacks: 'What do you track?',
    onboardingPickPacksBody:
        'Pick every condition you live with. The app\u2019s words, '
        'check-ins and scan warnings follow what you pick. Nothing '
        'is chosen for you.',
    onboardingPickAtLeastOne: 'Pick at least one to continue.',
    flareTitle: 'Check-in',
    flareWhatSymptom: 'What symptom? (optional)',
    flareSeverity: 'How strong is it?',
    flareTellMe: 'Tell me what happened',
    flareTellMeHint: 'Tap the mic and say it, or type it here',
    flareWhenNow: 'Now',
    flareWhenEarlier: 'Earlier today',
    flareSave: 'Save check-in',
    severityWords: ['Mild', 'Noticeable', 'Moderate', 'Strong', 'Severe'],
    favoriteMeals: 'Favorite meals',
    oneTapLogsAgain: 'One tap logs it again, right now.',
    recentMeals: 'Recent meals',
    tapToRefill: 'Tap one to refill the meal form below.',
    logASymptom: 'Log a symptom',
    logDateLabel: 'Logged on',
    logDateToday: 'Today',
    loggedBefore: 'Symptoms you have logged before',
    selectedSymptomsLabel: 'Symptoms to log',
    removeAction: 'Remove',
    notListedSymptom: 'Not listed? Type your own symptom',
    symptomSearchLabel: 'Type a symptom',
    notListedHint: 'e.g. ringing in my ears, jaw tightness',
    typedSymptomNote:
        'A symptom you type is logged in your words, and it joins '
        'the chips above next time.',
    factorsLabel: 'What was going on? (optional factors)',
    addYourOwnFactor: 'Add your own factor',
    addFactorHint: 'e.g. poor sleep, new soap, long drive',
    addAction: 'Add',
    severityLabel: 'Severity',
    notesOptional: 'Notes (optional)',
    symptomNotesHint: 'Anything else worth remembering about this one',
    logSymptomAction: 'Log symptom',
    logAMeal: 'Log a meal',
    foodsLabel: 'Foods (comma separated)',
    foodsHint: 'rice bowl, grilled chicken, salad',
    mealNotesHint: 'e.g. new restaurant, shared fryer, felt fine after',
    glutenFree: 'Gluten-free',
    ateOut: 'Ate out',
    saveAsFavorite: 'Save as a favorite for one-tap re-logging',
    logMealAction: 'Log meal',
    headsUpPrefix: 'Heads up: this matches your profile',
    headsUpSuffix: 'Check the label; the package is the source of truth.',
    logAMedication: 'Log a medication',
    medName: 'Medication name',
    doseOptional: 'Dose (optional)',
    medNotesHint: 'e.g. took it late, with food, new pharmacy',
    takenChip: 'Taken',
    skippedChip: 'Skipped',
    logMedicationAction: 'Log medication',
    logVitals: 'Log vitals',
    vitalsBody:
        'Heart rate and blood pressure, with your body position, so '
        'position changes can be compared later.',
    heartRate: 'Heart rate (bpm)',
    systolic: 'Systolic',
    diastolic: 'Diastolic',
    vitalsNotesHint: 'e.g. after climbing stairs, just woke up',
    logVitalsAction: 'Log vitals',
    enterVitalFirst: 'Enter at least one value: heart rate or blood pressure.',
    quickNoteTitle: 'Voice log',
    quickNoteHint:
        'Say or type anything to log — symptoms, a medication, a meal, '
        'or how you feel',
    quickNoteUnderstood: 'What was understood',
    quickNoteNothingUnderstood:
        'Nothing understood yet — type or dictate a note.',
    quickNoteNeedsReview:
        'I could not log anything from that yet — your words are kept '
        'above, and nothing was saved.',
    quickNoteSeverityHint: 'Tap a symptom to change its severity.',
    quickNoteMedName: 'Medication name',
    quickNoteMedNameNeeded: 'Add a medication name to save that one.',
    quickNoteFeelingWellChip: 'Feeling well',
    quickNoteMedWhichOne: 'Which medication?',
    quickNoteStartDictation: 'Tap to dictate',
    quickNoteStopDictation: 'Stop — listening… tap Stop when you are done',
    quickNoteVoiceUnavailable:
        'Voice input is not available right now. Typing works as usual.',
    quickNoteHeardNothing:
        "I didn't catch that. Tap the microphone and try again, "
        'or type it.',
    profileNameTitle: 'Your name for reports',
    profileNameHint: 'Shown as the patient name on reports you share.',
    quickNoteSave: 'Save voice log',
    quickNoteNothingToSave: 'Nothing to save yet.',
    quickNoteSaveHint:
        'Save stays off until there is something to save. Tap the '
        'microphone or type a sentence above.',
    quickNoteUnrecognizedTitle: "I didn't recognize that",
    quickNoteSaveAsWrittenAction: 'Save as written',
    quickNoteWhen: 'When',
    quickNoteMealType: 'Meal type',
    quickNoteMedLate: 'Late',
    quickNoteMedHeld: 'Held',
    logHubFooterBody:
        'One place for every kind of log: symptoms, meals, '
        'medications and vitals, plus one voice entry that can log '
        'any of them. What you log becomes your patterns and your '
        'daily report.',
    logHubSeeReportAction: 'See today\u2019s report',
    mealTypes: ['Breakfast', 'Lunch', 'Dinner', 'Snack'],
    vitalsPositions: ['Lying', 'Sitting', 'Standing'],
    visitPrepTitle: 'Visit prep',
    visitPrepWhatChanged: 'What changed',
    visitPrepNewSymptoms: 'New symptoms',
    visitPrepTopSymptoms: 'Most logged',
    visitPrepQuestionsTitle: 'Questions to ask',
    visitPrepAddQuestion: 'Add a question',
    visitPrepQuestionHint: 'Type a question for your care team',
    visitPrepShareAction: 'Share visit summary',
    visitPrepNoQuestions:
        'No questions yet. Add one above — it will be on the summary.',
    guidedStepOf: 'of',
    guidedNext: 'Next',
    guidedBack: 'Back',
    scanTitle: 'Scan a product',
    scanInstructions:
        'Point the camera at a barcode, or type the number below. '
        'Only the barcode digits leave the device, to look the '
        'product up.',
    barcodeNumber: 'Barcode number',
    lookUp: 'Look up',
    tryAnother: 'Try another barcode',
    scanAnother: 'Scan another',
    addToPantry: 'Add to pantry',
    logAsMeal: 'Log as meal',
    saveToFavorites: 'Save to favorites',
    ingredients: 'Ingredients',
    noIngredients: 'No ingredient list in the data source.',
    torch: 'Torch',
    barcodeInFrame: 'Barcode in the frame',
    scanNotFoundTitle: 'We could not find this barcode.',
    scanFailedTitle: 'The lookup did not go through.',
    scanFailedBody:
        'You may be offline, and this barcode is not saved on the '
        'device yet. You can still log the food manually in the '
        'Log tab.',
    loggedAsMealSnack:
        'Logged as a meal (Snack). Edit it any time in the Log tab.',
    accessibilityLabel: 'Accessibility',
    accessibilityBody:
        'Guided mode asks one question at a time. The app also '
        'follows your phone\u2019s text size and screen reader; every '
        'verdict is spoken and shown in words, never by color alone.',
    pantryBody:
        'What is on hand at home. Scan a product to add it with '
        'its label check, or add items by hand.',
    scanToAdd: 'Scan to add',
    addByHand: 'Add by hand',
    importPackagingPhoto: 'Import from a packaging photo',
    recipesCardSubtitle: 'Saved recipes, by hand or from a cookbook photo',
    searchPantryLabel: 'Search your pantry',
    searchPantryHint: 'e.g. rice flour',
    pantryFacets: ['All', 'Low stock', 'Expiring', 'Scanned', 'By hand'],
    pantryEmpty:
        'Nothing in the pantry yet. Scan a staple you keep at home, '
        'or add it by hand.',
    pantryNoMatch: 'Nothing in the pantry matches that search or group yet.',
    addItemTitle: 'Add an item',
    editItemTitle: 'Edit item',
    nameLabel: 'Name',
    quantityLabel: 'Quantity',
    noExpiryDate: 'No expiry date',
    setDateAction: 'Set date',
    clearAction: 'Clear',
    cancelAction: 'Cancel',
    saveAction: 'Save',
    editTooltip: 'Edit',
    deleteTooltip: 'Delete',
    oneLessTooltip: 'One less',
    oneMoreTooltip: 'One more',
    runningLowTitle: 'Running low',
    useFirstTitle: 'Use first',
    useFirstBody: 'Soonest expiry first, so nothing quietly goes out of date.',
    expiringSoonLabel: 'Expiring soon',
    shoppingListTitle: 'Shopping List',
    shoppingListBody:
        'Built automatically from what is running low. Mark items '
        'bought as you shop and they restock in the pantry.',
    shoppingListEmpty: 'Nothing to buy right now — nothing is running low.',
    boughtAction: 'Bought',
    useAction: 'Use',
    sortByLabel: 'Sort by',
    pantrySorts: ['Name', 'Expiry', 'Quantity', 'Recently added'],
    categoryLabel: 'Category',
    allCategoriesLabel: 'All categories',
    pantryCategories: [
      'Other',
      'Grains & pasta',
      'Canned goods',
      'Baking',
      'Snacks',
      'Drinks',
      'Frozen',
      'Produce',
    ],
    importReceiptTitle: 'Import a receipt',
    chooseReceiptPhotoAction: 'Choose a receipt photo',
    importReceiptBody:
        'Take or pick a photo of a grocery receipt. Its items are '
        'read on this device and listed for your review — nothing '
        'is added until you confirm.',
    receiptReviewBody:
        'Check the items read from the receipt. Edit names or '
        'quantities, untick anything you do not want, then add '
        'them to your pantry.',
    receiptNoItems:
        'No priced items were found in that receipt photo. Try a '
        'flatter, closer photo.',
    receiptConfirmAction: 'Add to pantry',
    includeLabel: 'Include',
    ingredientStockTitle: 'Ingredients in your pantry',
    notInPantryLabel: 'Not in pantry',
    pillContains: 'Contains',
    pillCaution: 'Caution',
    pillLow: 'Low',
    pillNoListed: 'No listed',
    noLabelDataYet: 'No label data saved for this item yet.',
    safeListTitle: 'Trusted by you',
    safeListBody:
        'Products you marked as trusted in the scanner. The app '
        'still shows its own verdict on every scan; your trust sits '
        'alongside it, never in its place.',
    safeListEmpty:
        'Nothing here yet. When a scan lands on Caution only '
        'because label data is missing, you can mark the product '
        'as trusted by you.',
    trustedByYou: 'Trusted by you',
    trustThisProduct: 'I trust this product',
    trustStaleTitle: 'The label data changed',
    trustStaleBody:
        'The product data behind your trust has changed since you '
        'marked it. The app verdict leads again. Check the '
        'package, then trust it again or remove your trust.',
    trustAgainAction: 'Trust it again',
    removeTrustAction: 'Remove my trust',
    evidencePackTitle: 'Evidence pack',
    symptomClusterTitle: 'Symptom cluster',
    patternsFooter:
        'Patterns are candidates for discussion with your care '
        'team, not a diagnosis.',
    yourLast7Days: 'Your last 7 days',
    nothingLoggedWeek: 'Nothing logged in the last week yet.',
    entriesPerDay: 'Entries per day, all types.',
    weekdayInitials: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    careTitle: 'Care Team Evidence',
    careBody:
        'Build an evidence export on this device for your care '
        'team or a research team. Doctor Report is a readable '
        'summary. FHIR R4 is the standard bundle, now including '
        'vitals. Research CSV is a de-identified tidy table with '
        'no note text. Data Quality measures coverage and '
        'completeness. Every export is de-identified: the patient '
        'is listed only as "zebra-guardian-user".',
    formatDoctorReport: 'Doctor Report',
    formatFhir: 'FHIR R4 JSON export',
    formatResearchCsv: 'Research CSV',
    formatDataQuality: 'Data Quality Report',
    segmentReport: 'Report',
    segmentQuality: 'Quality',
    plusLockedBody:
        'This export is a Plus feature. The Doctor Report stays '
        'free; FHIR R4, Research CSV, and Data Quality are part '
        'of Plus.',
    seePlusAction: 'See Zebra Guardian Plus',
    copyTooltip: 'Copy to clipboard',
    printablePdfTooltip: 'Printable PDF',
    reportLanguageLabel: 'Report language',
    reportLanguageBoth: 'Both',
    reportWindowLabel: 'Report window',
    reportWindowAll: 'All time',
    reportWindow30: 'Last 30 days',
    reportWindow14: 'Last 14 days',
    reportPacksLabel: 'Conditions in this report',
    reportPacksNoneHint: 'No conditions picked: all are included.',
    careTeamTitle: 'Your care team',
    careTeamBody:
        'The people who look after you. Add them here, or import '
        'from MyChart. Stored only on this device.',
    careTeamEmpty:
        'No care team saved yet. Tap Add provider, or import from '
        'MyChart to bring yours in.',
    appointmentsTitle: 'Appointments',
    last24Title: 'Last 24 hours',
    last24Empty: 'Nothing entered in the last 24 hours yet.',
    verify24Body: 'Check the last 24 hours. Tap any entry to fix it.',
    historyTitle: 'History',
    historyHint: 'View and edit everything you have logged',
    historySearchHint: 'Search your logs',
    historyEmpty: 'Nothing logged yet.',
    appointmentsEmpty: 'No appointments yet. Tap Add appointment.',
    addAppointmentAction: 'Add appointment',
    appointmentTitleHint: 'What is it for? (Echo, follow-up...)',
    appointmentProviderHint: 'Who is it with?',
    appointmentLocationHint: 'Where? (optional)',
    appointmentNotesHint: 'Notes (optional)',
    appointmentWhenLabel: 'When',
    nextAppointmentTitle: 'Next appointment',
    addProviderAction: 'Add provider',
    providerNameHint: 'Name (Dr. ...)',
    providerRoleHint: 'Role or specialty (optional)',
    providerContactHint: 'Phone or contact (optional)',
    backupTitle: 'Backup and restore',
    backupBody:
        'Move your data to a new device with one encrypted backup '
        'file. The file is protected by a password you choose. '
        'Nothing is uploaded anywhere by the app; you send the '
        'file yourself.',
    exportBackupAction: 'Export backup',
    importBackupAction: 'Import backup',
    setBackupPasswordTitle: 'Set a backup password',
    backupPasswordTitle: 'Backup password',
    passwordLabel: 'Password',
    typeAgainLabel: 'Type it again',
    passwordNoRecovery:
        'There is no recovery if you forget it. The password is '
        'never stored by the app.',
    continueAction: 'Continue',
    passwordsDontMatch: 'The two passwords do not match.',
    replaceEverythingTitle: 'Replace everything?',
    replaceEverythingBody:
        'Importing a backup replaces ALL data currently in the '
        'app: logs, vitals, favorites, pantry, profile, '
        'everything. There is no undo. Export a backup of the '
        'current data first if you might want it back.',
    replaceEverythingAction: 'Replace everything',
    couldNotReadFile: 'Could not read that file.',
    backupRestored: 'Backup restored. Your data is now from the backup file.',
    backupShareSubject: 'Zebra Guardian backup',
    backupShareText:
        'Encrypted Zebra Guardian backup. Keep the password safe; '
        'there is no recovery without it.',
    recipesTitle: 'Recipes',
    recipesIntro:
        'Recipes you keep. Add one by hand, or photograph a '
        'cookbook or magazine page and check the read before it '
        'is saved.',
    photoImportAction: 'Photo import',
    recipesEmpty:
        'No recipes yet. Photograph a favorite page before the '
        'cookbook goes back to the shelf.',
    addRecipeHeading: 'Add a recipe',
    editRecipeHeading: 'Edit recipe',
    recipeFallbackTitle: 'Recipe',
    deleteRecipeTitle: 'Delete this recipe?',
    keepItAction: 'Keep it',
    deleteAction: 'Delete',
    stepsTitle: 'Steps',
    notesTitle: 'Notes',
    recipeGone: 'This recipe is no longer here.',
    editRecipeTooltip: 'Edit recipe',
    deleteRecipeTooltip: 'Delete recipe',
    recipeTitleLabel: 'Recipe title',
    recipeSourceLabel: 'Source (optional)',
    recipeSourceHint: 'A cookbook, a magazine, a family card',
    recipeIngredientsLabel: 'Ingredients, one per line',
    recipeStepsLabel: 'Steps, one per line',
    recipeNotesHint: 'Serves 4, needs a 9x13 pan, and so on',
    saveRecipeAction: 'Save recipe',
    reviewRecipeHeading: 'Review the recipe',
    reviewRecipeIntro:
        'This is what the photo read. Check the title, '
        'ingredients and steps against the page and fix anything '
        'the read got wrong, then save.',
    cookbookPhotoSource: 'Cookbook photo',
    chooseMychartPdfAction: 'Choose the MyChart PDF',
    importFileUnreadable:
        'That file could not be read. Try downloading the '
        'medications PDF from MyChart again.',
    medicationNameLabel: 'Medication name',
    doseDirectionsLabel: 'Dose / directions',
    timesOfDayLabel: 'Times of day',
    chipAlreadyScheduled: 'Already in your schedules',
    chipAsNeeded: 'As needed',
    chipNoDirectionsDoc: 'No directions in document',
    chipNoDirectionsPhoto: 'No directions found in photo',
    importPhotoMedsTitle: 'Import from a pharmacy photo',
    importPhotoMedsBody:
        'Photograph the pharmacy sheet that came with your '
        'prescription. The text is read on this device only, and '
        'you review every entry before anything is saved.',
    chooseSheetPhotoAction: 'Choose a photo of the sheet',
    photoSheetUnreadable:
        'That photo could not be read. Try again with the sheet '
        'flat and well lit.',
    photoNoMedsFound:
        'No medications could be picked out of that photo. '
        'Pharmacy sheets vary; a straight-on photo of the part '
        'that lists each drug, dose and directions reads best. '
        'You can still add medications by hand.',
    importPantryPhotoTitle: 'Import from a photo',
    importPantryPhotoBody:
        'Photograph a shelf, labels, or a receipt, or pick photos '
        'or a shelf video. Text and every barcode in the picture '
        'are read on this device, and you review each item before '
        'anything is saved to the pantry.',
    choosePackagingPhotoAction: 'Choose a packaging photo',
    photoPackageUnreadable:
        'That photo could not be read. Try taking it again with '
        'the package flat and well lit.',
    photoNoTextFound:
        'No text could be read in that photo. A straight-on photo '
        'of the front of the package, in good light, reads best. '
        'Or add the item by hand instead.',
    pantryPhotoReviewBody:
        'Check the guess against the package. If the name is '
        'wrong, tap the right line from the photo below.',
    productNameLabel: 'Product name',
    setUseByDateAction: 'Set use-by date',
    linesFromPhotoTitle: 'Lines read from the photo',
    importRecipePhotoTitle: 'Import a recipe photo',
    importRecipePhotoBody:
        'Photograph one cookbook or magazine page. The text is '
        'read on this device only, split into title, ingredients '
        'and steps, and shown to you for review before the recipe '
        'is saved.',
    choosePagePhotoAction: 'Choose a page photo',
    photoPageUnreadable:
        'That photo could not be read. Try again with the page '
        'flat and well lit.',
    photoNoRecipeFound:
        'No recipe could be picked out of that photo. A '
        'straight-on photo of the whole page, title included, '
        'reads best. Or add the recipe by hand instead.',
    cameraPermissionOff:
        'Camera permission is off. Turn it on in Settings, Apps, '
        'Zebra Guardian, Permissions, Camera, then Allow. Or type '
        'the barcode number below.',
    cameraUnsupported:
        'This device reports no usable camera. Type the barcode '
        'number below instead.',
    verdictDisclaimer:
        'This is label information only, from the data source '
        'shown. Label data can be incomplete or out of date, and '
        'recipes change. Always check the physical package '
        'before you eat.',
    sourceAllergensList: 'allergens list',
    sourceIngredients: 'ingredients',
    importFromMychart: 'Import records',
    importCardBody:
        'Bring in medications and care team from a portal PDF, a '
        'pill bottle, a pharmacy sheet, or a care document. One '
        'review screen, nothing saved until you say so.',
    importReviewTitle: 'Review this import',
    importReviewBody:
        'Check everything the document read. Edit anything that '
        'looks off, uncheck what you do not want, then save once. '
        'Duplicates are already unchecked.',
    importMedicationsHeading: 'Medications',
    importCareTeamHeading: 'Care team',
    roleLabel: 'Role or specialty',
    contactLabel: 'Contact (optional)',
    chipAlreadySaved: 'Already saved',
    importNothingFound:
        'Nothing could be read from that document. This import '
        'reads MyChart printouts (the Medications list and care '
        'team details). The document stays on your device either '
        'way.',
    primaryCareRole: 'Primary care provider',
    prescriberRole: 'Prescriber',
    importFromMychartBody:
        'Pick a MyChart printout PDF (for example the Medications '
        'page saved as a PDF). Medications and care team details '
        'are read on this device only, and you review everything '
        'on one screen before anything is saved.',
    doctorReportPdfTitle: 'Doctor Report PDF',
    medSchedulesTitle: 'Medication schedules',
    medSchedulesBody:
        'Medications you take on a schedule show up on Today as '
        'a due list. The gluten status is your own record of '
        'what you verified with the pharmacist or the package.',
    noSchedulesYet: 'No scheduled medications yet.',
    addScheduledMedAction: 'Add a scheduled medication',
    doseExampleLabel: 'Dose (e.g. 10 mg)',
    glutenStatusLabel: 'Gluten status (your record)',
    scheduleNeedsNameTime: 'A schedule needs a name and at least one time.',
    removeScheduleTooltip: 'Remove schedule',
    importPharmacyPhotoAction: 'Import from a pharmacy photo',
    whyThisVerdict: 'Why this verdict',
    provNoIngredients:
        'The label data has no ingredients list, so nothing could be '
        'checked against it.',
    provNoDeclaration:
        'The label data has no allergen declaration, so declared '
        'allergens could not be checked.',
    provCertificationUnknown:
        'No gluten-free certification is shown for this product.',
    refreshDataAction: 'Refresh data',
    dataRefreshedSnack: 'Product data refreshed.',
    confidenceStrong: 'Strong pattern so far',
    confidenceModerate: 'Moderate pattern so far',
    confidenceEarly: 'Early signal',
    digestTitle: 'Your week in brief',
    digestNoPattern: 'No clear pattern stood out this week.',
    privacySectionTitle: 'Privacy',
    privacySectionBody:
        'See every time this app has used the network. Barcode '
        'lookups are the only calls it makes.',
    privacyTitle: 'Network activity',
    privacyBody:
        'Every network call this app makes is listed here. The only '
        'calls are barcode lookups to Open Food Facts, which send '
        'the barcode number and nothing about you.',
    privacyLedgerStarts:
        'This list starts with version 17 of the app. Earlier '
        'lookups were not recorded anywhere and are not '
        'reconstructed here.',
    privacyNoCalls: 'No network calls recorded yet.',
    privacyExportAction: 'Export this list',
    privacyAllBarcode: 'Every call so far has been a barcode lookup.',
    privacyOutcomeFound: 'Found',
    privacyOutcomeNotFound: 'Not found',
    privacyOutcomeFailed: 'Failed',
    lastBackupToday: 'Last backup: today',
    lastBackupOneDay: 'Last backup: yesterday',
    noBackupYet: 'No backup made yet',
    backupOldWarning: 'It has been over 30 days since the last backup.',
    importTitle: 'Import records',
    importHubBody:
        'Bring records in from a portal printout, a pill bottle, a '
        'pharmacy sheet, or almost any care document. Nothing is '
        'saved until you review it.',
    importSourceMychartTitle: 'Portal printout (PDF)',
    importSourceMychartBody: 'A MyChart Medications or Summary PDF.',
    importSourceBottleTitle: 'Pill bottle photos',
    importSourceBottleBody: 'Take 2 or 3 photos around the label.',
    importSourcePharmacyTitle: 'Pharmacy sheet',
    importSourcePharmacyBody: 'A photo or PDF of the pharmacy printout.',
    importSourceDocumentTitle: 'Any care document',
    importSourceDocumentBody:
        'Visit summaries, discharge papers, provider cards, '
        'letters. A photo or a PDF.',
    takePhotoAction: 'Take a photo',
    choosePdfAction: 'Choose a PDF',
    chooseFromGalleryAction: 'Choose from photos',
    addAnotherPhotoAction: 'Add another photo',
    bottleInstructions:
        'Take 2 or 3 photos as you turn the bottle, so the whole '
        'label is covered. The name printed for the patient is never '
        'kept; it is read only to be skipped.',
    chipCheckThis: 'Check this one',
    badgeBottle: 'Pill bottle',
    badgePharmacy: 'Pharmacy sheet',
    badgeMychart: 'Portal PDF',
    badgeDocument: 'Document',
    importSourceReportTitle: 'Report PDF (EKG, labs, letters)',
    importSourceReportBody:
        'The original PDF is stored with your records and its text '
        'is read on this device. For an EKG, the machine values are '
        'pulled out for you to check before anything is saved.',
    documentReviewTitle: 'Review document',
    documentTitleLabel: 'Title',
    documentDateLabel: 'Document date',
    heartRateLabel: 'Heart rate (bpm)',
    rhythmLabel: 'Rhythm',
    prIntervalLabel: 'PR interval (ms)',
    qrsDurationLabel: 'QRS duration (ms)',
    qtcIntervalLabel: 'QTc interval (ms)',
    axisLabel: 'QRS axis (degrees)',
    interpretationLabel: 'Machine interpretation',
    extractedTextLabel: 'Text read from the PDF',
    documentReviewNote:
        'Check the values and fix anything that looks wrong. '
        'Nothing is saved until you tap Save.',
    noTextFoundNote:
        'No readable text was found in this PDF — it may be a '
        'scanned image. The original file is still stored.',
    savedDocumentsTitle: 'Saved documents',
    ekgKindLabel: 'EKG report',
    reportKindLabel: 'Report',
    documentSavedSnack: 'Document saved to your records',
    documentSaveFailed:
        'The document could not be saved: its file could not be '
        'stored. Nothing was saved.',
    deleteDocumentTitle: 'Delete this document?',
    pharmacyRole: 'Pharmacy',
    keepLabelPhotoLabel: 'Keep the label photo with this medication',
    photoOfBottleAction: 'Log with the bottle',
    doseByBottleTitle: 'Log a dose from the bottle',
    doseByBottleBody:
        'Show the bottle label. The app reads it, matches it to '
        'your scheduled medications, and asks you to confirm before '
        'anything is logged.',
    logTakenNowAction: 'Log as taken now',
    doseNoMatchBody:
        'That label did not match a scheduled medication. You can '
        'review it as an import instead.',
    reviewAsImportAction: 'Review as an import',
    cuffPhotoAction: 'Photo of the cuff',
    cuffPrefillNote: 'Read from your photo. Check the numbers before saving.',
    addPhotoAction: 'Add a photo',
    photoAttached: 'Photo attached',
    removePhotoAction: 'Remove photo',
    photoReadFailed:
        'That photo could not be read. You can still type the numbers.',
    deleteVitalsEntry: 'Delete vitals entry',
    deleteSymptomEntry: 'Delete symptom entry',
    deleteMealEntry: 'Delete meal entry',
    deleteMedicationEntry: 'Delete medication entry',
    deletePainEntry: 'Delete pain entry',
    deleteBristolEntry: 'Delete Bristol entry',
    trustAddedAnnounce: 'Product marked as trusted by you',
    trustRemovedAnnounce: 'Trust removed for this product',
    itemNameRequiredError: 'Give the item a name first.',
    passwordEmptyError: 'Enter a password.',
    scheduleNameRequiredError: 'Enter the medication name.',
    scheduleTimesRequiredError: 'Add at least one time, like 08:00.',
    plusTitle: 'Zebra Guardian Plus',
    plusHeadline: 'One subscription. Every pack, every advanced export.',
    plusFreeStaysFree:
        'Free stays free: the full tracker with unlimited history, on-device pattern detection, barcode scanning, pantry basics, and the basic Doctor Report. Nothing you can log today is ever paywalled.',
    plusAddsTitle: 'Plus adds:',
    plusAddsPacks:
        '- Every condition pack (POTS, MCAS, CVID, EDS, mastocytosis, Marfan, Loeys-Dietz, Yao, and the ones still to come)',
    plusAddsFhir: '- FHIR R4 export for care teams and portals',
    plusAddsReports: '- Research CSV and Data Quality reports',
    plusAddsSupport: '- Support for the next packs and exports',
    plusYearlyTitle: 'Plus, yearly',
    plusYearlySubtitle:
        'Auto-renewing subscription. Cancel any time in the store; Plus stays active to the end of the paid year.',
    plusLifetimeTitle: 'Plus, lifetime',
    plusLifetimeSubtitle:
        'One payment, Plus forever on your store account. No renewal, nothing to cancel.',
    plusStoreUnavailable:
        'Purchases are only available in the store version of Zebra Guardian. This build cannot reach a store, so buying is disabled here; everything else works.',
    plusProductsUnavailable:
        'The store did not return the Plus products for this build yet, so buying is disabled until they are available.',
    plusPurchaseFailed: 'The store could not start that purchase.',
    plusRestoreChecking: 'Checking the store for past purchases.',
    plusRestoreFailed: 'Restore could not reach the store.',
    restorePurchases: 'Restore Purchases',
    plusRestoreBody:
        'Restore re-checks your store account on a new phone and turns Plus back on at no charge. Purchases are handled entirely by Google Play or the App Store; Zebra Guardian never sees or stores your payment details.',
    allergyProfileTitle: 'Allergy profile',
    plusCardBody:
        'Every condition pack, plus FHIR, research CSV and data quality reports. Logging, scanning and the Doctor Report stay free.',
    priceYearlyLabel: '\$29.99 a year',
    priceLifetimeLabel: '\$99 lifetime',
    conditionPacksTitle: 'Condition packs',
    conditionPacksBody:
        'The active pack sets the symptom and factor chips in the Log tab. Packs plug into the same tracker; your logs stay put when you switch.',
    chipActiveLabel: 'Active',
    chipPlusLabel: 'Plus',
    demoModeTitle: 'Demo mode',
    demoModeBody:
        'Preview any condition pack on this device. Turn demo mode on, then switch on the packs you want to try, one or several at a time. Demo access is labeled DEMO and stays on this device.',
    demoModeSwitchLabel: 'Enable demo mode',
    chipDemoLabel: 'DEMO',
    demoClearAllLabel: 'Clear all demo packs',
    demoDataBannerLabel: 'Demo data: changes here do not touch your real logs.',
    demoTierTitle: 'Simulated purchase tier',
    demoTierNoneLabel: 'None',
    demoResetDataLabel: 'Reset demo data',
    demoResetTitle: 'Reset demo data?',
    demoResetBody:
        'This replaces the demo dataset with the original modeled 90 days of logs. Anything added or changed while demo mode was on is cleared. Your real data is not touched.',
    demoResetDoneSnack: 'Demo data reset to the original modeled dataset.',
    plusDemoBannerBody:
        'Demo mode is on. Every pack can be previewed free from the Demo mode section in Settings, and demo previews never charge anything. This page is the real store page: buying here is a real purchase.',
    careDemoTierHint:
        'Demo mode is on: a simulated Plus or Lifetime tier, set in the Demo mode section in Settings, also unlocks this export here.',
    backupDemoNotice:
        'Demo mode is on. A backup made now contains demo data only, and the file name and share message say so. Restoring a backup is turned off in demo mode, so a real backup can never land in the demo sandbox by mistake.',
    backupShareSubjectDemo: 'Zebra Guardian DEMO backup',
    backupShareTextDemo:
        'Encrypted Zebra Guardian backup of the DEMO dataset: modeled data, not real logs. Keep the password safe; there is no recovery without it.',
    appThemeTitle: 'App theme',
    appThemeBody:
        'The look of the whole app. Your choice is saved on this device and applies everywhere at once.',
    themeInUse: 'In use',
    themeTapToUse: 'Tap to preview and use',
    doctorReportCardTitle: 'Doctor Report',
    doctorReportCardBody: 'Free, always. Build and share it from the Care tab.',
    backupCardTitle: 'Encrypted backup and restore',
    backupCardBody:
        'Password-protected export and restore live in the Care tab, under Backup and restore.',
    histamineWatchlistTitle: 'Histamine trigger watchlist',
    histamineWatchlistBody:
        'Triggers people with MCAS commonly track. Turn on the ones you want to keep an eye on; watched triggers appear as one-tap factor chips in the Log tab. This list is general information only. It is not a finding about you, and it is not medical advice.',
    watchAllergensTitle: 'Watch these allergens',
    watchAllergensBody:
        'The scanner checks label data against this list, and the meal log gives you a heads-up when a food you type matches. Label information only: the package is the source of truth.',
    customEntriesTitle: 'Custom entries',
    addAllergenLabel: 'Add an allergen or trigger',
    addAllergenHint: 'e.g. malt, carrageenan',
    profilePrivacyNote:
        'Your profile is stored only in the encrypted store on this device. Barcode lookups send only the barcode digits.',
    packPartOfPlusSnack: 'That condition pack is part of Plus.',
    profileSavedSnack: 'Profile saved on this device.',
    widgetScanLabel: 'Scan',
    widgetScanSubtitle: 'Check a barcode before you eat it',
    widgetLogLabel: 'Quick Log',
    widgetLogSubtitle: 'Meal, symptom, or flare in one tap',
    widgetSymptomLabel: 'Log a symptom',
    widgetSymptomSubtitle: 'Straight to the symptom log, one tap',
    widgetPantrySubtitle: 'What is safe on your shelf',
    widgetTodaySubtitle: 'Meds, streak & today at a glance',
    widgetStreakNone: 'No slips logged',
    widgetStreakToday: 'Slip logged today',
    widgetStreakOneDay: 'Gluten-free: 1 day',
    widgetNoMedsLeft: 'No meds left today',
    episodesInsightsTitle: 'Your Yao episodes',
    episodesInsightsFactorNonGf: 'Non-gluten-free meals',
    episodesInsightsFactorRestaurant: 'Restaurant meals',
    episodesInsightsNote:
        'Counts from your log. "Came before" means '
        'logged in the 48 hours before an episode started; it does '
        'not mean it caused the episode.',
    episodesTitle: 'Episodes',
    episodesSuggestedHeading: 'Suggested episodes',
    episodesYoursHeading: 'Your episodes',
    episodesConfirm: 'Confirm',
    episodesFixDates: 'Fix dates',
    episodesNotAnEpisode: 'Not an episode',
    episodesAdd: 'Add an episode',
    episodesEmpty: 'Episodes will appear here as symptoms are logged.',
    episodesOngoing: 'Ongoing',
    episodesLoadError: "Couldn't load episodes.",
    episodesRetry: 'Retry',
    episodesDeleteTitle: 'Delete episode?',
    episodesDeleteBody:
        'This removes the grouping only. Your logged data stays as it is.',
    episodesDeleteConfirm: 'Delete',
    episodesCancel: 'Cancel',
    episodesEndEpisode: 'End episode',
    episodesReopen: 'Reopen',
    episodesReopenBody: 'Mark this episode as ongoing again?',
    episodesNotesHint: 'Add notes about this episode...',
    episodesSave: 'Save',
    episodesStillOngoing: 'Still ongoing',
    episodesPickEndDate: 'Pick an end date',
    episodesNotFound: 'Episode not found.',
    episodesOneDay: '1 day',
    episodesDayCount: 'days',
    episodesAutoGroup: 'Group episodes automatically',
    episodesAutoGroupBody:
        'New episodes are saved without asking. Turn this off to review each suggestion first.',
    medTrialTitle: 'Medication trials',
    medTrialAdd: 'Add a trial',
    medTrialName: 'Medication',
    medTrialNameHint: 'Type the medication name',
    medTrialDose: 'Dose',
    medTrialDoseHint: 'e.g. 0.6 mg',
    medTrialVerdict: 'How did it go?',
    medTrialHelped: 'Helped',
    medTrialNoEffect: 'No effect',
    medTrialWorse: 'Made it worse',
    medTrialNotes: 'Notes',
    medTrialNotesHint: 'How you felt, side effects, anything else',
    medTrialDate: 'Date',
    medTrialSave: 'Save trial',
    medTrialEmpty: 'No trials logged yet.',
    medTrialDelete: 'Delete trial',
    medTrialNameNeeded: 'Name the medication first',
  );

  static const AppStrings es = AppStrings(
    isSpanish: true,
    navToday: 'Hoy',
    navLog: 'Registrar',
    navPantry: 'Despensa',
    navInsights: 'Patrones',
    navCare: 'Cuidado',
    profileTooltip: 'Perfil y ajustes',
    languageLabel: 'Idioma',
    languageBody:
        'Toda la aplicación, en el idioma que lees mejor. Puedes '
        'cambiarlo cuando quieras; nada de lo registrado cambia.',
    goodMorning: 'Buenos días',
    goodAfternoon: 'Buenas tardes',
    goodEvening: 'Buenas noches',
    months: [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ],
    weekdays: [
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ],
    noSlipsLogged: 'Sin descuidos registrados',
    slipToday: 'Descuido hoy',
    todayWelcomeTitle: 'Te damos la bienvenida a Zebra Guardian',
    todayWelcomeBody:
        'Registra un síntoma, una comida o un medicamento, y la '
        'aplicación empieza a buscar patrones por ti. Cada registro '
        'toma diez segundos. Escanear un producto compara su '
        'etiqueta con tu perfil de alergias.',
    makeFirstLog: 'Haz tu primer registro',
    scanAFood: 'Escanea un alimento',
    scanAFoodBody: 'Revisa la etiqueta por gluten y trigo antes de comer',
    mealsToday: 'Comidas de hoy',
    checkIns: 'Registros',
    pantryItems: 'Artículos en la despensa',
    quickLog: 'Registro rápido',
    mealWord: 'Comida',
    symptomWord: 'Síntoma',
    medWord: 'Medicamento',
    moodWord: 'Ánimo',
    favorites: 'Favoritos',
    repeatLastMeal: 'Repetir la última comida',
    logIt: 'Registrar',
    noFoodsListed: '(sin alimentos escritos)',
    recentVitals: 'Signos recientes',
    medsActionTitle: 'Medicamentos y vitaminas',
    medsNotLoggedYet: 'Aún no registrado',
    medsNoDosesScheduled: 'Sin dosis programadas',
    medsAllCaughtUp: 'Todo al día',
    medsNoDosesToday: 'No hay dosis programadas para hoy',
    medsAddSchedule: 'Añadir un medicamento',
    // Escalas de dolor y Bristol (2026-12-06): etiquetas y
    // descripciones transcritas de las tablas de referencia.
    painAction: 'Dolor',
    painHubHint: 'Registra tu nivel de dolor, del 1 al 10',
    bristolAction: 'Bristol',
    bristolHubHint: 'Registra un tipo de heces, del 1 al 7',
    painCardTitle: '¿Dónde estás en la escala del dolor crónico?',
    bristolCardTitle: '¿Dónde estás en la escala de Bristol?',
    painLevelLabels: [
      'Sin dolor',
      'Mínimo',
      'Incómodo',
      'Moderado',
      'Distractor',
      'Angustiante',
      'Inmanejable',
      'Intenso',
      'Severo',
      'Incapaz de moverme',
    ],
    painLevelDescriptions: [
      'No tengo dolor',
      'El dolor apenas se nota',
      'Molesta, pero puedo ignorarlo',
      'Presente, pero puedo seguir con mis actividades',
      'Presente parte del tiempo y no puedo hacer algunas actividades',
      'Presente la mayor parte del tiempo y no puedo hacer algunas actividades diarias',
      'Dolor todo el tiempo y no puedo hacer la mayoría de las actividades diarias',
      'El dolor es tan fuerte que cuesta pensar en otra cosa',
      'El dolor es tan extremo que cuesta pensar o moverse',
      'El dolor es insoportable y no puedo moverme. Podría necesitar ir a urgencias.',
    ],
    bristolTypeLabels: [
      'Tipo 1',
      'Tipo 2',
      'Tipo 3',
      'Tipo 4',
      'Tipo 5',
      'Tipo 6',
      'Tipo 7',
    ],
    bristolTypeDescriptions: [
      'Bolitas duras y separadas, como frutos secos (difícil de evacuar)',
      'Con forma de salchicha, pero grumosa',
      'Como una salchicha, pero con grietas en la superficie',
      'Como una salchicha o serpiente, lisa y blanda',
      'Trozos blandos con bordes definidos (fácil de evacuar)',
      'Fragmentos blandos y esponjosos con bordes irregulares, pastosa',
      'Acuosa, sin trozos sólidos, totalmente líquida',
    ],
    stoolColorNames: [
      'Caqui',
      'Amarillento',
      'Marrón claro',
      'Marrón clásico',
      'Marrón oscuro',
      'Verde oliva',
      'Verde oscuro',
      'Rojo',
      'Negro',
    ],
    bristolColorTitle: 'Color de las heces',
    bristolColorHint:
        'Opcional: elige un color y luego toca un tipo, o toca un tipo directamente.',
    bristolFlagNote:
        'Las heces caqui o color arcilla pueden indicar que la bilis no '
        'llega al intestino — consulta con tu médico.\n'
        'Las heces rojas o granates pueden indicar sangrado — haz que te revise un médico.\n'
        'Las heces negras pueden indicar sangrado más arriba en el intestino — busca atención médica pronto.',
    scaleSaveFailedTitle: 'El registro no se guardó',
    dailyPainTitle: 'Dolor',
    dailyBristolTitle: 'Heces (Bristol)',
    zaraCompanion: 'Zara, tu compañera',
    zaraCelebrating: 'Zara está contenta',
    zaraCaution: 'Zara dice que revises con cuidado',
    zaraResting: 'Zara descansa contigo',
    zaraMedOnTime: 'Zara también tomó su medicina a tiempo',
    zaraMedLate: 'Zara tomó su medicina tarde, y no pasa nada',
    zaraMedMissed: 'Zara tampoco tomó su medicina. No estás solo',
    takenAction: 'Tomado',
    markAllDueTakenAction: 'Marcar todas las debidas como tomadas',
    feelingWellAction: 'Me siento bien — sin síntomas',
    feelingWellLogged: 'Registrado: me siento bien, sin síntomas.',
    symptomSavedTitle: 'Síntoma registrado',
    logResultTitle: 'Resultado del registro',
    logResultIntro:
        'Esto es exactamente lo que se registró. Corrige lo que '
        'esté mal o elimínalo: es tu momento de revisarlo.',
    logResultFromVoice: 'De tu registro por voz',
    logResultEditTitle: 'Editar registro',
    logResultRemoveTitle: '¿Eliminar este registro?',
    logResultRemoveBody: 'Se eliminará de tu registro.',
    logResultEmpty: 'Ya no hay nada registrado aquí.',
    dailyReportTitle: 'Informe diario',
    dailySummaryTitle: 'Resumen del día',
    dailyReportEmpty: 'No se registró nada este día.',
    dailyShareAction: 'Compartir o imprimir',
    dailySymptomsTitle: 'Síntomas',
    dailyMedicationsTitle: 'Medicamentos',
    dailyMealsTitle: 'Comidas',
    dailyVitalsTitle: 'Signos vitales',
    symptomSaveFailedTitle: 'El síntoma no se registró',
    viewLogReportAction: 'Ver el informe del registro',
    doneAction: 'Listo',
    symptomReportTitle: 'Informe del registro de síntomas',
    symptomReportEmpty: 'No se registraron síntomas en este día.',
    sourceManualLabel: 'Registro de síntomas',
    sourceFeelingWellLabel: 'Me siento bien',
    severityNoneWord: 'Ninguna',
    reportPreviousDay: 'Día anterior',
    reportNextDay: 'Día siguiente',
    skipAction: 'Omitir',
    takenState: 'Tomado',
    skippedState: 'Omitido',
    patternToWatch: 'Patrón para vigilar',
    loggedToday: 'Registrado hoy',
    nothingYet: 'Nada todavía. Un registro rápido arriba mantiene la racha.',
    couldNotLoadToday: 'No se pudo cargar el día de hoy',
    howDoYouFeel: '¿Cómo te sientes?',
    howDoYouFeelBody:
        'Un toque empieza un registro. Dilo, tócalo o escríbelo, lo '
        'que sea más fácil ahora mismo.',
    feelingOkay: 'Bien',
    feelingNotGreat: 'No muy bien',
    feelingBad: 'Mal',
    sameAsYesterday: '¿Lo mismo que ayer?',
    sameAsYesterdayBody:
        'Las comidas de ayer, con un toque para registrarlas hoy.',
    anythingToAdd: '¿Algo que añadir de hoy?',
    anythingToAddBody:
        'Un síntoma, una comida, lo que sea. Anotarlo ahora, '
        'mientras está fresco, es el dato que tu equipo de cuidado '
        'puede usar.',
    addALog: 'Añadir un registro',
    onboardingWelcome: 'Te damos la bienvenida a Zebra Guardian',
    onboardingBody:
        'Un lugar tranquilo para registrar síntomas, comidas, '
        'medicamentos y signos, encontrar patrones en tu propio '
        'dispositivo y llevar un informe claro a tu equipo de '
        'cuidado. Cada registro toma diez segundos, y tus datos se '
        'quedan en este dispositivo.',
    pickALanguage: 'Language / Idioma',
    pickALook: 'Elige un estilo',
    pickALookBody:
        'Puedes cambiarlo cuando quieras en Ajustes. Toda la '
        'aplicación cambia de estilo, incluida esta página, así que '
        'pruébalos.',
    guidedMode: 'Modo guiado',
    guidedModeBody:
        'Una pregunta a la vez, en pasos grandes. Pensado para días '
        'de niebla mental, cansancio o dolor. Puedes apagarlo cuando '
        'quieras en Perfil.',
    getStarted: 'Empezar',
    onboardingDisclaimer:
        'Los patrones que encuentra la aplicación son temas para '
        'hablar con tu equipo de cuidado, nunca un diagnóstico.',
    onboardingPickPacks: '¿Qué sigues?',
    onboardingPickPacksBody:
        'Elige cada condición con la que vives. Las palabras, los '
        'registros y las advertencias de la aplicación siguen lo '
        'que elijas. No se elige nada por ti.',
    onboardingPickAtLeastOne: 'Elige al menos una para continuar.',
    flareTitle: 'Registro',
    flareWhatSymptom: '¿Qué síntoma? (opcional)',
    flareSeverity: '¿Qué tan fuerte es?',
    flareTellMe: 'Cuéntame qué pasó',
    flareTellMeHint: 'Toca el micrófono y dilo, o escríbelo aquí',
    flareWhenNow: 'Ahora',
    flareWhenEarlier: 'Más temprano hoy',
    flareSave: 'Guardar registro',
    severityWords: ['Leve', 'Notorio', 'Moderado', 'Fuerte', 'Grave'],
    favoriteMeals: 'Comidas favoritas',
    oneTapLogsAgain: 'Un toque lo registra otra vez, ahora mismo.',
    recentMeals: 'Comidas recientes',
    tapToRefill: 'Toca una para llenar el formulario de comida abajo.',
    logASymptom: 'Registrar un síntoma',
    logDateLabel: 'Registrado el',
    logDateToday: 'Hoy',
    loggedBefore: 'Síntomas que ya registraste',
    selectedSymptomsLabel: 'Síntomas a registrar',
    removeAction: 'Eliminar',
    notListedSymptom: '¿No está en la lista? Escribe tu síntoma',
    symptomSearchLabel: 'Escribe un síntoma',
    notListedHint: 'ej. zumbido en los oídos, mandíbula tensa',
    typedSymptomNote:
        'Un síntoma que escribes se guarda con tus palabras, y la '
        'próxima vez aparece en los botones de arriba.',
    factorsLabel: '¿Qué estaba pasando? (factores opcionales)',
    addYourOwnFactor: 'Añade tu propio factor',
    addFactorHint: 'ej. dormí mal, jabón nuevo, viaje largo',
    addAction: 'Añadir',
    severityLabel: 'Gravedad',
    notesOptional: 'Notas (opcional)',
    symptomNotesHint: 'Cualquier otra cosa que valga la pena recordar',
    logSymptomAction: 'Registrar síntoma',
    logAMeal: 'Registrar una comida',
    foodsLabel: 'Alimentos (separados por comas)',
    foodsHint: 'plato de arroz, pollo a la plancha, ensalada',
    mealNotesHint: 'ej. restaurante nuevo, freidora compartida, me sentí bien',
    glutenFree: 'Sin gluten',
    ateOut: 'Comí fuera',
    saveAsFavorite: 'Guardar como favorito para registrar con un toque',
    logMealAction: 'Registrar comida',
    headsUpPrefix: 'Atención: esto coincide con tu perfil',
    headsUpSuffix: 'Revisa la etiqueta; el envase es la fuente confiable.',
    logAMedication: 'Registrar un medicamento',
    medName: 'Nombre del medicamento',
    doseOptional: 'Dosis (opcional)',
    medNotesHint: 'ej. lo tomé tarde, con comida, farmacia nueva',
    takenChip: 'Tomado',
    skippedChip: 'Omitido',
    logMedicationAction: 'Registrar medicamento',
    logVitals: 'Registrar signos',
    vitalsBody:
        'Ritmo cardíaco y presión arterial, con la posición de tu '
        'cuerpo, para poder comparar los cambios de posición '
        'después.',
    heartRate: 'Ritmo cardíaco (lpm)',
    systolic: 'Sistólica',
    diastolic: 'Diastólica',
    vitalsNotesHint: 'ej. después de subir escaleras, al despertar',
    logVitalsAction: 'Registrar signos',
    enterVitalFirst:
        'Escribe al menos un valor: ritmo cardíaco o presión arterial.',
    quickNoteTitle: 'Registro por voz',
    quickNoteHint:
        'Di o escribe lo que quieras registrar: síntomas, un '
        'medicamento, una comida o cómo te sientes',
    quickNoteUnderstood: 'Lo que se entendió',
    quickNoteNothingUnderstood:
        'Aún no se entendió nada; escribe o dicta una nota.',
    quickNoteNeedsReview:
        'Aún no puedo registrar nada de esto; tus palabras están '
        'arriba y no se guardó nada.',
    quickNoteSeverityHint: 'Toca un síntoma para cambiar su gravedad.',
    quickNoteMedName: 'Nombre del medicamento',
    quickNoteMedNameNeeded: 'Añade el nombre del medicamento para guardar ese.',
    quickNoteFeelingWellChip: 'Me siento bien',
    quickNoteMedWhichOne: '¿Cuál medicamento?',
    quickNoteStartDictation: 'Toca para dictar',
    quickNoteStopDictation: 'Detener — escuchando… toca Detener al terminar',
    quickNoteVoiceUnavailable:
        'La entrada por voz no está disponible ahora. '
        'Escribir funciona como siempre.',
    quickNoteHeardNothing:
        'No escuché eso. Toca el micrófono e inténtalo de nuevo, '
        'o escríbelo.',
    profileNameTitle: 'Tu nombre para los informes',
    profileNameHint:
        'Se muestra como el nombre del paciente en los informes '
        'que compartes.',
    quickNoteSave: 'Guardar registro por voz',
    quickNoteNothingToSave: 'Aún no hay nada que guardar.',
    quickNoteSaveHint:
        'Guardar está desactivado hasta que haya algo que guardar. '
        'Toca el micrófono o escribe una frase arriba.',
    quickNoteUnrecognizedTitle: 'No reconocí eso',
    quickNoteSaveAsWrittenAction: 'Guardar tal cual',
    quickNoteWhen: 'Cuándo',
    quickNoteMealType: 'Tipo de comida',
    quickNoteMedLate: 'Tarde',
    quickNoteMedHeld: 'Suspendido',
    logHubFooterBody:
        'Un lugar para todos los registros: síntomas, comidas, '
        'medicamentos y signos vitales, además de una entrada por '
        'voz que puede registrar cualquiera de ellos. Lo que '
        'registras se convierte en tus patrones y en tu informe '
        'diario.',
    logHubSeeReportAction: 'Ver el informe de hoy',
    mealTypes: ['Desayuno', 'Almuerzo', 'Cena', 'Merienda'],
    vitalsPositions: ['Acostado', 'Sentado', 'De pie'],
    visitPrepTitle: 'Preparación para la visita',
    visitPrepWhatChanged: 'Qué cambió',
    visitPrepNewSymptoms: 'Síntomas nuevos',
    visitPrepTopSymptoms: 'Más registrados',
    visitPrepQuestionsTitle: 'Preguntas para hacer',
    visitPrepAddQuestion: 'Añadir una pregunta',
    visitPrepQuestionHint: 'Escribe una pregunta para tu equipo de salud',
    visitPrepShareAction: 'Compartir resumen de la visita',
    visitPrepNoQuestions:
        'Aún no hay preguntas. Añade una arriba; aparecerá en el resumen.',
    guidedStepOf: 'de',
    guidedNext: 'Siguiente',
    guidedBack: 'Atrás',
    scanTitle: 'Escanea un producto',
    scanInstructions:
        'Apunta la cámara a un código de barras, o escribe el número '
        'abajo. Solo los dígitos del código salen del dispositivo, '
        'para buscar el producto.',
    barcodeNumber: 'Número del código de barras',
    lookUp: 'Buscar',
    tryAnother: 'Probar otro código',
    scanAnother: 'Escanear otro',
    addToPantry: 'Añadir a la despensa',
    logAsMeal: 'Registrar como comida',
    saveToFavorites: 'Guardar en favoritos',
    ingredients: 'Ingredientes',
    noIngredients: 'La fuente de datos no tiene lista de ingredientes.',
    torch: 'Linterna',
    barcodeInFrame: 'Código de barras en la imagen',
    scanNotFoundTitle: 'No encontramos este código de barras.',
    scanFailedTitle: 'La búsqueda no se completó.',
    scanFailedBody:
        'Puede que no tengas conexión, y este código aún no está '
        'guardado en el dispositivo. Aun así puedes registrar la '
        'comida a mano en la pestaña Registrar.',
    loggedAsMealSnack:
        'Registrado como comida (Merienda). Edítalo cuando quieras '
        'en la pestaña Registrar.',
    accessibilityLabel: 'Accesibilidad',
    accessibilityBody:
        'El modo guiado pregunta una cosa a la vez. La aplicación '
        'también sigue el tamaño de texto y el lector de pantalla de '
        'tu teléfono; cada resultado se dice y se muestra en '
        'palabras, nunca solo por color.',
    pantryBody:
        'Lo que hay en casa. Escanea un producto para añadirlo '
        'con su revisión de etiqueta, o añade artículos a mano.',
    scanToAdd: 'Escanear para añadir',
    addByHand: 'Añadir a mano',
    importPackagingPhoto: 'Importar de una foto del envase',
    recipesCardSubtitle:
        'Recetas guardadas, a mano o de una foto de libro de cocina',
    searchPantryLabel: 'Busca en tu despensa',
    searchPantryHint: 'ej. harina de arroz',
    pantryFacets: ['Todo', 'Poco stock', 'Por vencer', 'Escaneados', 'A mano'],
    pantryEmpty:
        'Aún no hay nada en la despensa. Escanea un básico que '
        'guardes en casa, o añádelo a mano.',
    pantryNoMatch:
        'Nada en la despensa coincide con esa búsqueda o grupo todavía.',
    addItemTitle: 'Añadir un artículo',
    editItemTitle: 'Editar artículo',
    nameLabel: 'Nombre',
    quantityLabel: 'Cantidad',
    noExpiryDate: 'Sin fecha de caducidad',
    setDateAction: 'Poner fecha',
    clearAction: 'Quitar',
    cancelAction: 'Cancelar',
    saveAction: 'Guardar',
    editTooltip: 'Editar',
    deleteTooltip: 'Eliminar',
    oneLessTooltip: 'Uno menos',
    oneMoreTooltip: 'Uno más',
    runningLowTitle: 'Queda poco',
    useFirstTitle: 'Usar primero',
    useFirstBody:
        'Primero lo que vence antes, para que nada caduque en silencio.',
    expiringSoonLabel: 'Vence pronto',
    shoppingListTitle: 'Lista de compras',
    shoppingListBody:
        'Se crea automáticamente con lo que queda poco. Marca los '
        'artículos al comprarlos y se reponen en la despensa.',
    shoppingListEmpty: 'Nada que comprar por ahora: no queda poco de nada.',
    boughtAction: 'Comprado',
    useAction: 'Usar',
    sortByLabel: 'Ordenar por',
    pantrySorts: ['Nombre', 'Vencimiento', 'Cantidad', 'Añadidos recientes'],
    categoryLabel: 'Categoría',
    allCategoriesLabel: 'Todas las categorías',
    pantryCategories: [
      'Otros',
      'Granos y pasta',
      'Enlatados',
      'Repostería',
      'Snacks',
      'Bebidas',
      'Congelados',
      'Frutas y verduras',
    ],
    importReceiptTitle: 'Importar un recibo',
    chooseReceiptPhotoAction: 'Elegir una foto del recibo',
    importReceiptBody:
        'Haz o elige una foto de un recibo de compra. Sus artículos '
        'se leen en este dispositivo y se listan para tu revisión: '
        'no se añade nada hasta que confirmes.',
    receiptReviewBody:
        'Revisa los artículos leídos del recibo. Edita nombres o '
        'cantidades, desmarca lo que no quieras y añádelos a tu '
        'despensa.',
    receiptNoItems:
        'No se encontraron artículos con precio en esa foto del '
        'recibo. Prueba con una foto más plana y cercana.',
    receiptConfirmAction: 'Añadir a la despensa',
    includeLabel: 'Incluir',
    ingredientStockTitle: 'Ingredientes en tu despensa',
    notInPantryLabel: 'No está en la despensa',
    pillContains: 'Contiene',
    pillCaution: 'Precaución',
    pillLow: 'Poco',
    pillNoListed: 'Ninguno listado',
    noLabelDataYet:
        'Aún no hay datos de etiqueta guardados para este artículo.',
    safeListTitle: 'Con tu confianza',
    safeListBody:
        'Productos que marcaste como confiables en el escáner. '
        'La aplicación sigue mostrando su propio resultado en '
        'cada escaneo; tu confianza va junto a él, nunca en su '
        'lugar.',
    safeListEmpty:
        'Nada aquí todavía. Cuando un escaneo cae en Precaución '
        'solo porque faltan datos de la etiqueta, puedes marcar '
        'el producto como confiable para ti.',
    trustedByYou: 'Confiable para ti',
    trustThisProduct: 'Confío en este producto',
    trustStaleTitle: 'Los datos de la etiqueta cambiaron',
    trustStaleBody:
        'Los datos del producto detrás de tu confianza cambiaron '
        'desde que lo marcaste. El resultado de la aplicación '
        'manda otra vez. Revisa el envase y luego confía de '
        'nuevo o quita tu confianza.',
    trustAgainAction: 'Confiar de nuevo',
    removeTrustAction: 'Quitar mi confianza',
    evidencePackTitle: 'Paquete de evidencia',
    symptomClusterTitle: 'Grupo de síntomas',
    patternsFooter:
        'Los patrones son temas para hablar con tu equipo de '
        'cuidado, no un diagnóstico.',
    yourLast7Days: 'Tus últimos 7 días',
    nothingLoggedWeek: 'Aún no registraste nada la semana pasada.',
    entriesPerDay: 'Registros por día, de todo tipo.',
    weekdayInitials: ['L', 'M', 'X', 'J', 'V', 'S', 'D'],
    careTitle: 'Evidencia para el equipo de cuidado',
    careBody:
        'Crea una exportación de evidencia en este dispositivo '
        'para tu equipo de cuidado o un equipo de investigación. '
        'El Informe para el médico es un resumen legible. FHIR '
        'R4 es el paquete estándar, ahora con signos vitales. El '
        'CSV de investigación es una tabla ordenada y '
        'anonimizada, sin texto de notas. Calidad de datos mide '
        'cobertura y completitud. Toda exportación es '
        'anonimizada: el paciente aparece solo como '
        '"zebra-guardian-user".',
    formatDoctorReport: 'Informe para el médico',
    formatFhir: 'Exportación FHIR R4 en JSON',
    formatResearchCsv: 'CSV de investigación',
    formatDataQuality: 'Informe de calidad de datos',
    segmentReport: 'Informe',
    segmentQuality: 'Calidad',
    plusLockedBody:
        'Esta exportación es una función Plus. El Informe para '
        'el médico sigue gratis; FHIR R4, CSV de investigación y '
        'Calidad de datos son parte de Plus.',
    seePlusAction: 'Ver Zebra Guardian Plus',
    copyTooltip: 'Copiar al portapapeles',
    printablePdfTooltip: 'PDF imprimible',
    reportLanguageLabel: 'Idioma del informe',
    reportLanguageBoth: 'Ambos',
    reportWindowLabel: 'Período del informe',
    reportWindowAll: 'Todo el historial',
    reportWindow30: 'Últimos 30 días',
    reportWindow14: 'Últimos 14 días',
    reportPacksLabel: 'Condiciones en este informe',
    reportPacksNoneHint: 'Sin condiciones seleccionadas: se incluyen todas.',
    careTeamTitle: 'Tu equipo de cuidado',
    careTeamBody:
        'Las personas que te cuidan. Agrégalas aquí o importa de '
        'MyChart. Se guardan solo en este dispositivo.',
    careTeamEmpty:
        'Aún no hay equipo de cuidado guardado. Toca Agregar '
        'proveedor o importa de MyChart.',
    appointmentsTitle: 'Citas',
    last24Title: 'Últimas 24 horas',
    last24Empty: 'Aún no hay nada registrado en las últimas 24 horas.',
    verify24Body:
        'Revisa las últimas 24 horas. Toca una entrada para corregirla.',
    historyTitle: 'Historial',
    historyHint: 'Ver y editar todo lo que has registrado',
    historySearchHint: 'Busca en tus registros',
    historyEmpty: 'Aún no hay nada registrado.',
    appointmentsEmpty: 'Aún no hay citas. Toca Agregar cita.',
    addAppointmentAction: 'Agregar cita',
    appointmentTitleHint: '¿Para qué es? (ecocardiograma, control...)',
    appointmentProviderHint: '¿Con quién es?',
    appointmentLocationHint: '¿Dónde? (opcional)',
    appointmentNotesHint: 'Notas (opcional)',
    appointmentWhenLabel: 'Cuándo',
    nextAppointmentTitle: 'Próxima cita',
    addProviderAction: 'Agregar proveedor',
    providerNameHint: 'Nombre (Dr./Dra. ...)',
    providerRoleHint: 'Rol o especialidad (opcional)',
    providerContactHint: 'Teléfono o contacto (opcional)',
    backupTitle: 'Copia de seguridad y restauración',
    backupBody:
        'Mueve tus datos a un dispositivo nuevo con un solo '
        'archivo de copia cifrado. El archivo está protegido por '
        'una contraseña que tú eliges. La aplicación no sube '
        'nada a ningún lado; tú envías el archivo.',
    exportBackupAction: 'Exportar copia',
    importBackupAction: 'Importar copia',
    setBackupPasswordTitle: 'Crea una contraseña para la copia',
    backupPasswordTitle: 'Contraseña de la copia',
    passwordLabel: 'Contraseña',
    typeAgainLabel: 'Escríbela otra vez',
    passwordNoRecovery:
        'No hay recuperación si la olvidas. La aplicación nunca '
        'guarda la contraseña.',
    continueAction: 'Continuar',
    passwordsDontMatch: 'Las dos contraseñas no coinciden.',
    replaceEverythingTitle: '¿Reemplazar todo?',
    replaceEverythingBody:
        'Importar una copia reemplaza TODOS los datos actuales '
        'de la aplicación: registros, signos, favoritos, '
        'despensa, perfil, todo. No se puede deshacer. Exporta '
        'primero una copia de los datos actuales si podrías '
        'quererlos de vuelta.',
    replaceEverythingAction: 'Reemplazar todo',
    couldNotReadFile: 'No se pudo leer ese archivo.',
    backupRestored:
        'Copia restaurada. Tus datos ahora vienen del archivo de copia.',
    backupShareSubject: 'Copia de Zebra Guardian',
    backupShareText:
        'Copia cifrada de Zebra Guardian. Guarda bien la '
        'contraseña; sin ella no hay recuperación.',
    recipesTitle: 'Recetas',
    recipesIntro:
        'Las recetas que guardas. Añade una a mano, o fotografía '
        'una página de un libro o revista de cocina y revisa la '
        'lectura antes de guardarla.',
    photoImportAction: 'Importar foto',
    recipesEmpty:
        'Aún no hay recetas. Fotografía una página favorita '
        'antes de que el libro vuelva al estante.',
    addRecipeHeading: 'Añadir una receta',
    editRecipeHeading: 'Editar receta',
    recipeFallbackTitle: 'Receta',
    deleteRecipeTitle: '¿Eliminar esta receta?',
    keepItAction: 'Conservarla',
    deleteAction: 'Eliminar',
    stepsTitle: 'Pasos',
    notesTitle: 'Notas',
    recipeGone: 'Esta receta ya no está.',
    editRecipeTooltip: 'Editar receta',
    deleteRecipeTooltip: 'Eliminar receta',
    recipeTitleLabel: 'Título de la receta',
    recipeSourceLabel: 'Fuente (opcional)',
    recipeSourceHint: 'Un libro de cocina, una revista, una tarjeta familiar',
    recipeIngredientsLabel: 'Ingredientes, uno por línea',
    recipeStepsLabel: 'Pasos, uno por línea',
    recipeNotesHint: 'Rinde 4 porciones, necesita un molde 9x13, y así',
    saveRecipeAction: 'Guardar receta',
    reviewRecipeHeading: 'Revisa la receta',
    reviewRecipeIntro:
        'Esto es lo que leyó la foto. Compara el título, los '
        'ingredientes y los pasos con la página y corrige lo que '
        'la lectura haya errado, luego guarda.',
    cookbookPhotoSource: 'Foto de libro de cocina',
    chooseMychartPdfAction: 'Elige el PDF de MyChart',
    importFileUnreadable:
        'No se pudo leer ese archivo. Intenta descargar de nuevo '
        'el PDF de medicamentos de MyChart.',
    medicationNameLabel: 'Nombre del medicamento',
    doseDirectionsLabel: 'Dosis / indicaciones',
    timesOfDayLabel: 'Horas del día',
    chipAlreadyScheduled: 'Ya está en tus horarios',
    chipAsNeeded: 'Según necesidad',
    chipNoDirectionsDoc: 'Sin indicaciones en el documento',
    chipNoDirectionsPhoto: 'Sin indicaciones en la foto',
    importPhotoMedsTitle: 'Importar de una foto de farmacia',
    importPhotoMedsBody:
        'Fotografía la hoja de la farmacia que vino con tu '
        'receta. El texto se lee solo en este dispositivo, y '
        'revisas cada entrada antes de que se guarde algo.',
    chooseSheetPhotoAction: 'Elige una foto de la hoja',
    photoSheetUnreadable:
        'No se pudo leer esa foto. Inténtalo de nuevo con la '
        'hoja plana y bien iluminada.',
    photoNoMedsFound:
        'No se pudieron sacar medicamentos de esa foto. Las '
        'hojas de farmacia varían; una foto de frente de la '
        'parte que lista cada medicamento, dosis e indicaciones '
        'se lee mejor. Aun así puedes añadir medicamentos a mano.',
    importPantryPhotoTitle: 'Importar de una foto',
    importPantryPhotoBody:
        'Fotografía un estante, etiquetas o un recibo, o elige '
        'fotos o un video del estante. El texto y todos los '
        'códigos de barras se leen en este dispositivo, y revisas '
        'cada artículo antes de guardarlo en la despensa.',
    choosePackagingPhotoAction: 'Elige una foto del envase',
    photoPackageUnreadable:
        'No se pudo leer esa foto. Inténtalo de nuevo con el '
        'envase plano y bien iluminado.',
    photoNoTextFound:
        'No se pudo leer texto en esa foto. Una foto de frente '
        'del envase, con buena luz, se lee mejor. O añade el '
        'artículo a mano.',
    pantryPhotoReviewBody:
        'Compara la suposición con el envase. Si el nombre está '
        'mal, toca la línea correcta de la foto de abajo.',
    productNameLabel: 'Nombre del producto',
    setUseByDateAction: 'Poner fecha de caducidad',
    linesFromPhotoTitle: 'Líneas leídas de la foto',
    importRecipePhotoTitle: 'Importar una foto de receta',
    importRecipePhotoBody:
        'Fotografía una página de un libro o revista de cocina. '
        'El texto se lee solo en este dispositivo, se divide en '
        'título, ingredientes y pasos, y se te muestra para '
        'revisión antes de guardar la receta.',
    choosePagePhotoAction: 'Elige una foto de la página',
    photoPageUnreadable:
        'No se pudo leer esa foto. Inténtalo de nuevo con la '
        'página plana y bien iluminada.',
    photoNoRecipeFound:
        'No se pudo sacar una receta de esa foto. Una foto de '
        'frente de toda la página, con el título, se lee mejor. '
        'O añade la receta a mano.',
    cameraPermissionOff:
        'El permiso de cámara está apagado. Actívalo en Ajustes, '
        'Aplicaciones, Zebra Guardian, Permisos, Cámara, y luego '
        'Permitir. O escribe el número del código de barras abajo.',
    cameraUnsupported:
        'Este dispositivo no reporta una cámara usable. Escribe '
        'el número del código de barras abajo.',
    verdictDisclaimer:
        'Esto es solo información de la etiqueta, de la fuente '
        'de datos indicada. Los datos de la etiqueta pueden '
        'estar incompletos o desactualizados, y las recetas '
        'cambian. Revisa siempre el envase físico antes de comer.',
    sourceAllergensList: 'lista de alérgenos',
    sourceIngredients: 'ingredientes',
    importFromMychart: 'Importar registros',
    importCardBody:
        'Trae medicamentos y equipo de cuidado desde un PDF del '
        'portal, un frasco de pastillas, una hoja de farmacia o un '
        'documento de cuidado. Una sola pantalla de revisión; nada '
        'se guarda hasta que tú lo digas.',
    importReviewTitle: 'Revisa esta importación',
    importReviewBody:
        'Revisa todo lo que leyó el documento. Edita lo que se '
        'vea mal, desmarca lo que no quieras y luego guarda una '
        'sola vez. Los duplicados ya vienen desmarcados.',
    importMedicationsHeading: 'Medicamentos',
    importCareTeamHeading: 'Equipo de cuidado',
    roleLabel: 'Rol o especialidad',
    contactLabel: 'Contacto (opcional)',
    chipAlreadySaved: 'Ya guardado',
    importNothingFound:
        'No se pudo leer nada de ese documento. Esta importación '
        'lee impresiones de MyChart (la lista de Medicamentos y '
        'los datos del equipo de cuidado). El documento se queda '
        'en tu dispositivo de todos modos.',
    primaryCareRole: 'Médico de cabecera',
    prescriberRole: 'Quien receta',
    importFromMychartBody:
        'Elige un PDF de una impresión de MyChart (por ejemplo '
        'la página de Medicamentos guardada como PDF). Los '
        'medicamentos y los datos del equipo de cuidado se leen '
        'solo en este dispositivo, y revisas todo en una sola '
        'pantalla antes de que se guarde algo.',
    doctorReportPdfTitle: 'Informe para el médico en PDF',
    medSchedulesTitle: 'Horarios de medicamentos',
    medSchedulesBody:
        'Los medicamentos que tomas con horario aparecen en Hoy '
        'como una lista de pendientes. El estado de gluten es tu '
        'propio registro de lo que verificaste con el '
        'farmacéutico o el envase.',
    noSchedulesYet: 'Aún no hay medicamentos con horario.',
    addScheduledMedAction: 'Añadir un medicamento con horario',
    doseExampleLabel: 'Dosis (ej. 10 mg)',
    glutenStatusLabel: 'Estado de gluten (tu registro)',
    scheduleNeedsNameTime: 'Un horario necesita un nombre y al menos una hora.',
    removeScheduleTooltip: 'Quitar horario',
    importPharmacyPhotoAction: 'Importar de una foto de farmacia',
    whyThisVerdict: 'Por qué este veredicto',
    provNoIngredients:
        'Los datos de la etiqueta no tienen lista de ingredientes, '
        'así que no se pudo comprobar nada contra ella.',
    provNoDeclaration:
        'Los datos de la etiqueta no tienen declaración de '
        'alérgenos, así que no se pudieron comprobar los alérgenos '
        'declarados.',
    provCertificationUnknown:
        'No se muestra certificación sin gluten para este producto.',
    refreshDataAction: 'Actualizar datos',
    dataRefreshedSnack: 'Datos del producto actualizados.',
    confidenceStrong: 'Patrón fuerte hasta ahora',
    confidenceModerate: 'Patrón moderado hasta ahora',
    confidenceEarly: 'Señal temprana',
    digestTitle: 'Tu semana en breve',
    digestNoPattern: 'Ningún patrón claro destacó esta semana.',
    privacySectionTitle: 'Privacidad',
    privacySectionBody:
        'Mira cada vez que esta app ha usado la red. Las búsquedas '
        'por código de barras son las únicas llamadas que hace.',
    privacyTitle: 'Actividad de red',
    privacyBody:
        'Cada llamada de red que hace esta app aparece aquí. Las '
        'únicas llamadas son búsquedas por código de barras a Open '
        'Food Facts, que envían el número de código y nada sobre ti.',
    privacyLedgerStarts:
        'Esta lista empieza con la versión 17 de la app. Las '
        'búsquedas anteriores no se registraron en ningún lugar y '
        'no se reconstruyen aquí.',
    privacyNoCalls: 'Aún no hay llamadas de red registradas.',
    privacyExportAction: 'Exportar esta lista',
    privacyAllBarcode:
        'Todas las llamadas hasta ahora han sido búsquedas por '
        'código de barras.',
    privacyOutcomeFound: 'Encontrado',
    privacyOutcomeNotFound: 'No encontrado',
    privacyOutcomeFailed: 'Falló',
    lastBackupToday: 'Última copia: hoy',
    lastBackupOneDay: 'Última copia: ayer',
    noBackupYet: 'Aún no se ha hecho una copia',
    backupOldWarning: 'Han pasado más de 30 días desde la última copia.',
    importTitle: 'Importar registros',
    importHubBody:
        'Trae registros desde una impresión del portal, un frasco '
        'de pastillas, una hoja de farmacia o casi cualquier '
        'documento de cuidado. Nada se guarda hasta que lo revises.',
    importSourceMychartTitle: 'Impresión del portal (PDF)',
    importSourceMychartBody: 'Un PDF de Medicamentos o Resumen de MyChart.',
    importSourceBottleTitle: 'Fotos del frasco',
    importSourceBottleBody: 'Toma 2 o 3 fotos alrededor de la etiqueta.',
    importSourcePharmacyTitle: 'Hoja de farmacia',
    importSourcePharmacyBody: 'Una foto o PDF de la impresión de la farmacia.',
    importSourceDocumentTitle: 'Cualquier documento',
    importSourceDocumentBody:
        'Resúmenes de visita, papeles de alta, tarjetas de '
        'proveedores, cartas. Una foto o un PDF.',
    takePhotoAction: 'Tomar una foto',
    choosePdfAction: 'Elegir un PDF',
    chooseFromGalleryAction: 'Elegir de fotos',
    addAnotherPhotoAction: 'Añadir otra foto',
    bottleInstructions:
        'Toma 2 o 3 fotos girando el frasco, para cubrir toda la '
        'etiqueta. El nombre impreso para el paciente nunca se '
        'guarda; se lee solo para omitirlo.',
    chipCheckThis: 'Revisa este',
    badgeBottle: 'Frasco',
    badgePharmacy: 'Hoja de farmacia',
    badgeMychart: 'PDF del portal',
    badgeDocument: 'Documento',
    importSourceReportTitle: 'PDF de informe (EKG, análisis, cartas)',
    importSourceReportBody:
        'El PDF original se guarda con tus registros y su texto se '
        'lee en este dispositivo. Para un EKG, los valores de la '
        'máquina se extraen para que los revises antes de guardar.',
    documentReviewTitle: 'Revisar documento',
    documentTitleLabel: 'Título',
    documentDateLabel: 'Fecha del documento',
    heartRateLabel: 'Frecuencia cardíaca (lpm)',
    rhythmLabel: 'Ritmo',
    prIntervalLabel: 'Intervalo PR (ms)',
    qrsDurationLabel: 'Duración del QRS (ms)',
    qtcIntervalLabel: 'Intervalo QTc (ms)',
    axisLabel: 'Eje QRS (grados)',
    interpretationLabel: 'Interpretación de la máquina',
    extractedTextLabel: 'Texto leído del PDF',
    documentReviewNote:
        'Revisa los valores y corrige lo que se vea mal. No se '
        'guarda nada hasta que toques Guardar.',
    noTextFoundNote:
        'No se encontró texto legible en este PDF: puede ser una '
        'imagen escaneada. El archivo original se guarda igual.',
    savedDocumentsTitle: 'Documentos guardados',
    ekgKindLabel: 'Informe de EKG',
    reportKindLabel: 'Informe',
    documentSavedSnack: 'Documento guardado en tus registros',
    documentSaveFailed:
        'No se pudo guardar el documento: no se pudo almacenar '
        'su archivo. No se guardó nada.',
    deleteDocumentTitle: '¿Eliminar este documento?',
    pharmacyRole: 'Farmacia',
    keepLabelPhotoLabel: 'Guardar la foto de la etiqueta con este medicamento',
    photoOfBottleAction: 'Registrar con el frasco',
    doseByBottleTitle: 'Registrar una dosis desde el frasco',
    doseByBottleBody:
        'Muestra la etiqueta del frasco. La app la lee, la compara '
        'con tus medicamentos programados y te pide confirmación '
        'antes de registrar nada.',
    logTakenNowAction: 'Registrar como tomada ahora',
    doseNoMatchBody:
        'Esa etiqueta no coincidió con un medicamento programado. '
        'Puedes revisarla como una importación.',
    reviewAsImportAction: 'Revisar como importación',
    cuffPhotoAction: 'Foto del tensiómetro',
    cuffPrefillNote: 'Leído de tu foto. Revisa los números antes de guardar.',
    addPhotoAction: 'Añadir una foto',
    photoAttached: 'Foto adjunta',
    removePhotoAction: 'Quitar foto',
    photoReadFailed:
        'No se pudo leer esa foto. Aún puedes escribir los números.',
    deleteVitalsEntry: 'Eliminar registro de signos vitales',
    deleteSymptomEntry: 'Eliminar registro de síntoma',
    deleteMealEntry: 'Eliminar registro de comida',
    deleteMedicationEntry: 'Eliminar registro de medicamento',
    deletePainEntry: 'Eliminar registro de dolor',
    deleteBristolEntry: 'Eliminar registro de Bristol',
    trustAddedAnnounce: 'Producto marcado como confiable para ti',
    trustRemovedAnnounce: 'Confianza eliminada para este producto',
    itemNameRequiredError: 'Primero escribe un nombre para el artículo.',
    passwordEmptyError: 'Escribe una contraseña.',
    scheduleNameRequiredError: 'Escribe el nombre del medicamento.',
    scheduleTimesRequiredError: 'Añade al menos una hora, como 08:00.',
    plusTitle: 'Zebra Guardian Plus',
    plusHeadline:
        'Una suscripción. Todos los paquetes, todas las exportaciones avanzadas.',
    plusFreeStaysFree:
        'Lo gratis sigue gratis: el registro completo con historial ilimitado, detección de patrones en el dispositivo, escaneo de códigos de barras, lo básico de la despensa y el Informe para el médico básico. Nada de lo que puedes registrar hoy estará nunca tras un pago.',
    plusAddsTitle: 'Plus añade:',
    plusAddsPacks:
        '- Todos los paquetes de condiciones (POTS, MCAS, CVID, EDS, mastocitosis, Marfan, Loeys-Dietz, Yao y los que vendrán)',
    plusAddsFhir: '- Exportación FHIR R4 para equipos de atención y portales',
    plusAddsReports: '- Informes CSV de investigación y de calidad de datos',
    plusAddsSupport: '- Apoyo para los próximos paquetes y exportaciones',
    plusYearlyTitle: 'Plus, anual',
    plusYearlySubtitle:
        'Suscripción con renovación automática. Cancela cuando quieras en la tienda; Plus sigue activo hasta el final del año pagado.',
    plusLifetimeTitle: 'Plus, de por vida',
    plusLifetimeSubtitle:
        'Un solo pago, Plus para siempre en tu cuenta de la tienda. Sin renovación, nada que cancelar.',
    plusStoreUnavailable:
        'Las compras solo están disponibles en la versión de la tienda de Zebra Guardian. Esta versión no puede contactar una tienda, así que la compra está desactivada aquí; todo lo demás funciona.',
    plusProductsUnavailable:
        'La tienda aún no devolvió los productos Plus para esta versión, así que la compra está desactivada hasta que estén disponibles.',
    plusPurchaseFailed: 'La tienda no pudo iniciar esa compra.',
    plusRestoreChecking: 'Consultando la tienda por compras anteriores.',
    plusRestoreFailed: 'La restauración no pudo contactar la tienda.',
    restorePurchases: 'Restaurar compras',
    plusRestoreBody:
        'Restaurar vuelve a consultar tu cuenta de la tienda en un teléfono nuevo y activa Plus otra vez sin costo. Las compras las maneja por completo Google Play o la App Store; Zebra Guardian nunca ve ni guarda tus datos de pago.',
    allergyProfileTitle: 'Perfil de alergias',
    plusCardBody:
        'Todos los paquetes de condiciones, más FHIR, CSV de investigación e informes de calidad de datos. Registrar, escanear y el Informe para el médico siguen gratis.',
    priceYearlyLabel: '\$29.99 al año',
    priceLifetimeLabel: '\$99 de por vida',
    conditionPacksTitle: 'Paquetes de condiciones',
    conditionPacksBody:
        'El paquete activo define las fichas de síntomas y factores en la pestaña Registrar. Los paquetes se conectan al mismo registro; tus registros se quedan donde están cuando cambias.',
    chipActiveLabel: 'Activo',
    chipPlusLabel: 'Plus',
    demoModeTitle: 'Modo de demostración',
    demoModeBody:
        'Prueba cualquier paquete de condiciones en este dispositivo. Activa el modo de demostración y luego activa los paquetes que quieras probar, uno o varios a la vez. El acceso de demostración lleva la marca DEMO y se queda en este dispositivo.',
    demoModeSwitchLabel: 'Activar el modo de demostración',
    chipDemoLabel: 'DEMO',
    demoClearAllLabel: 'Quitar todos los paquetes de demostración',
    demoDataBannerLabel:
        'Datos de demostración: los cambios aquí no tocan tus registros reales.',
    demoTierTitle: 'Nivel de compra simulado',
    demoTierNoneLabel: 'Ninguno',
    demoResetDataLabel: 'Restablecer los datos de demostración',
    demoResetTitle: '¿Restablecer los datos de demostración?',
    demoResetBody:
        'Esto reemplaza el conjunto de datos de demostración con los 90 días modelados originales. Todo lo agregado o cambiado con el modo de demostración activo se borra. Tus datos reales no se tocan.',
    demoResetDoneSnack:
        'Datos de demostración restablecidos al conjunto modelado original.',
    plusDemoBannerBody:
        'El modo de demostración está activo. Cada paquete se puede probar gratis desde la sección Modo de demostración en Ajustes, y las pruebas de demostración nunca cobran nada. Esta página es la página real de la tienda: comprar aquí es una compra real.',
    careDemoTierHint:
        'El modo de demostración está activo: un nivel Plus o de por vida simulado, elegido en la sección Modo de demostración en Ajustes, también desbloquea esta exportación aquí.',
    backupDemoNotice:
        'El modo de demostración está activo. Una copia hecha ahora contiene solo datos de demostración, y el nombre del archivo y el mensaje al compartirlo lo indican. Restaurar una copia está desactivado en el modo de demostración, para que una copia real nunca caiga en el espacio de demostración por error.',
    backupShareSubjectDemo: 'Copia de DEMOSTRACIÓN de Zebra Guardian',
    backupShareTextDemo:
        'Copia cifrada de Zebra Guardian del conjunto de datos de DEMOSTRACIÓN: datos modelados, no registros reales. Guarda bien la contraseña; sin ella no hay recuperación.',
    appThemeTitle: 'Tema de la app',
    appThemeBody:
        'El aspecto de toda la app. Tu elección se guarda en este dispositivo y se aplica en todas partes a la vez.',
    themeInUse: 'En uso',
    themeTapToUse: 'Toca para verlo y usarlo',
    doctorReportCardTitle: 'Informe para el médico',
    doctorReportCardBody:
        'Gratis, siempre. Créalo y compártelo desde la pestaña Cuidado.',
    backupCardTitle: 'Copia de seguridad cifrada y restauración',
    backupCardBody:
        'La exportación con contraseña y la restauración están en la pestaña Cuidado, en Copia de seguridad y restauración.',
    histamineWatchlistTitle:
        'Lista de seguimiento de desencadenantes de histamina',
    histamineWatchlistBody:
        'Desencadenantes que las personas con MCAS suelen seguir. Activa los que quieres vigilar; los desencadenantes vigilados aparecen como fichas de factor de un toque en la pestaña Registrar. Esta lista es solo información general. No es un hallazgo sobre ti ni un consejo médico.',
    watchAllergensTitle: 'Vigila estos alérgenos',
    watchAllergensBody:
        'El escáner compara los datos de la etiqueta con esta lista, y el registro de comidas te avisa cuando una comida que escribes coincide. Solo información de la etiqueta: el paquete es la fuente de verdad.',
    customEntriesTitle: 'Entradas personalizadas',
    addAllergenLabel: 'Añade un alérgeno o desencadenante',
    addAllergenHint: 'p. ej., malta, carragenina',
    profilePrivacyNote:
        'Tu perfil se guarda solo en el almacén cifrado de este dispositivo. Las consultas de códigos de barras envían solo los dígitos del código.',
    packPartOfPlusSnack: 'Ese paquete de condiciones forma parte de Plus.',
    profileSavedSnack: 'Perfil guardado en este dispositivo.',
    widgetScanLabel: 'Escanear',
    widgetScanSubtitle: 'Revisa un código de barras antes de comerlo',
    widgetLogLabel: 'Registro rápido',
    widgetLogSubtitle: 'Comida, síntoma o brote con un toque',
    widgetSymptomLabel: 'Registrar un síntoma',
    widgetSymptomSubtitle: 'Directo al registro de síntomas, un toque',
    widgetPantrySubtitle: 'Lo seguro en tu estante',
    widgetTodaySubtitle: 'Medicamentos, racha y el día de un vistazo',
    widgetStreakNone: 'Sin descuidos registrados',
    widgetStreakToday: 'Descuido registrado hoy',
    widgetStreakOneDay: 'Sin gluten: 1 día',
    widgetNoMedsLeft: 'No quedan medicamentos hoy',
    episodesInsightsTitle: 'Tus episodios de Yao',
    episodesInsightsFactorNonGf: 'Comidas con gluten',
    episodesInsightsFactorRestaurant: 'Comidas en restaurantes',
    episodesInsightsNote:
        'Conteos de tu registro. «Precedió» '
        'significa registrado en las 48 horas antes de que empezara '
        'un episodio; no significa que lo causó.',
    episodesTitle: 'Episodios',
    episodesSuggestedHeading: 'Episodios sugeridos',
    episodesYoursHeading: 'Tus episodios',
    episodesConfirm: 'Confirmar',
    episodesFixDates: 'Corregir fechas',
    episodesNotAnEpisode: 'No es un episodio',
    episodesAdd: 'Agregar un episodio',
    episodesEmpty:
        'Los episodios aparecerán aquí a medida que se registren los síntomas.',
    episodesOngoing: 'En curso',
    episodesLoadError: 'No se pudieron cargar los episodios.',
    episodesRetry: 'Reintentar',
    episodesDeleteTitle: '¿Eliminar episodio?',
    episodesDeleteBody:
        'Esto solo elimina el agrupamiento. Tus datos registrados quedan como están.',
    episodesDeleteConfirm: 'Eliminar',
    episodesCancel: 'Cancelar',
    episodesEndEpisode: 'Finalizar episodio',
    episodesReopen: 'Reabrir',
    episodesReopenBody: '¿Marcar este episodio como en curso de nuevo?',
    episodesNotesHint: 'Agrega notas sobre este episodio...',
    episodesSave: 'Guardar',
    episodesStillOngoing: 'Continúa en curso',
    episodesPickEndDate: 'Elegir una fecha de fin',
    episodesNotFound: 'Episodio no encontrado.',
    episodesOneDay: '1 día',
    episodesDayCount: 'días',
    episodesAutoGroup: 'Agrupar episodios automáticamente',
    episodesAutoGroupBody:
        'Los episodios nuevos se guardan sin preguntar. Desactívalo para revisar cada sugerencia primero.',
    medTrialTitle: 'Pruebas de medicación',
    medTrialAdd: 'Agregar una prueba',
    medTrialName: 'Medicamento',
    medTrialNameHint: 'Escribe el nombre del medicamento',
    medTrialDose: 'Dosis',
    medTrialDoseHint: 'p. ej. 0.6 mg',
    medTrialVerdict: '¿Cómo te fue?',
    medTrialHelped: 'Ayudó',
    medTrialNoEffect: 'Sin efecto',
    medTrialWorse: 'Lo empeoró',
    medTrialNotes: 'Notas',
    medTrialNotesHint: 'Cómo te sentiste, efectos secundarios, lo que sea',
    medTrialDate: 'Fecha',
    medTrialSave: 'Guardar prueba',
    medTrialEmpty: 'Aún no hay pruebas registradas.',
    medTrialDelete: 'Eliminar prueba',
    medTrialNameNeeded: 'Primero nombra el medicamento',
  );

  static AppStrings of(AppLanguage language) =>
      language == AppLanguage.spanish ? es : en;
}

/// Carries the active [AppStrings] down the tree. Installed by the
/// app shell above the navigator; absent in standalone page tests,
/// where [of] falls back to English.
class AppStringsScope extends InheritedWidget {
  const AppStringsScope({
    super.key,
    required this.language,
    required super.child,
  });

  final AppLanguage language;

  AppStrings get strings => AppStrings.of(language);

  static AppStrings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    return scope?.strings ?? AppStrings.en;
  }

  static AppLanguage languageOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    return scope?.language ?? AppLanguage.english;
  }

  @override
  bool updateShouldNotify(AppStringsScope oldWidget) =>
      oldWidget.language != language;
}

/// `context.strings` and `context.appLanguage`, in the pattern of the
/// existing `context.tokens`.
extension AppStringsX on BuildContext {
  AppStrings get strings => AppStringsScope.of(this);
  AppLanguage get appLanguage => AppStringsScope.languageOf(this);
}
