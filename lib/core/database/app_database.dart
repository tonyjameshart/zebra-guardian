import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'db_key_store.dart';

part 'app_database.g.dart';

/// Symptom log rows. Row class: SymptomLog (kept distinct from the core
/// SymptomEntry model on purpose).
@TableIndex(name: 'idx_symptom_logs_timestamp', columns: {#timestamp})
class SymptomLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get symptom => text()();
  IntColumn get severity => integer()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// Attached photo (schema v9), a [PhotoRows] id or null. Photos are
  /// files next to the store; the row is the reference.
  TextColumn get photoId => text().nullable()();

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  TextColumn get corrections => text().withDefault(const Constant('[]'))();

  /// Body site (schema v16, v34): canonical key like 'head',
  /// 'abdomen', 'joints'; empty when not recorded.
  TextColumn get bodySite => text().withDefault(const Constant(''))();

  /// Symptom start/end (schema v16, v34): when the symptom
  /// itself began/ended, distinct from [timestamp] (when it
  /// was logged — backdating moves the log time, these carry
  /// the episode span). Null when not recorded.
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Meal log rows. Foods are stored as a JSON-encoded string list.
@TableIndex(name: 'idx_meal_logs_timestamp', columns: {#timestamp})
class MealLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get mealType => text()();
  TextColumn get foods => text()();
  BoolColumn get glutenFree => boolean().withDefault(const Constant(true))();
  BoolColumn get ateOut => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// Attached photo (schema v9), a [PhotoRows] id or null.
  TextColumn get photoId => text().nullable()();

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  TextColumn get corrections => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Medication log rows.
@TableIndex(name: 'idx_medication_logs_timestamp', columns: {#timestamp})
class MedicationLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get name => text()();
  TextColumn get dose => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// 'taken' or 'skipped' (medication pack, schema v6).
  TextColumn get status => text().withDefault(const Constant('taken'))();

  /// Attached photo (schema v9), a [PhotoRows] id or null: the
  /// bottle-label photo a dose was logged from, when it was.
  TextColumn get photoId => text().nullable()();

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  TextColumn get corrections => text().withDefault(const Constant('[]'))();

  /// The scheduled dose this log answers (schema v15), when
  /// Taken/Skip was tapped on a due-list row; null otherwise.
  /// Binds a late tap to its dose (see MedicationEntry).
  DateTimeColumn get scheduledFor => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Scheduled medications (medication pack): name, dose, times of day
/// as a JSON list of "HH:mm" strings, and the user's recorded
/// gluten-status flag for the medication.
class MedicationScheduleRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get dose => text().withDefault(const Constant(''))();
  TextColumn get times => text().withDefault(const Constant('[]'))();
  TextColumn get glutenStatus =>
      text().withDefault(const Constant('not_checked'))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  /// Attached photo (schema v9), a [PhotoRows] id or null: a bottle
  /// label photo kept with the medication at import, when the user
  /// chose to keep one.
  TextColumn get photoId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The user's allergy profile: a single row (id 1). Allergen lists are
/// JSON-encoded catalog keys / free-text entries.
class AllergyProfileRows extends Table {
  IntColumn get id => integer()();
  TextColumn get packId => text().withDefault(const Constant('celiac'))();
  TextColumn get allergens => text().withDefault(const Constant('[]'))();
  TextColumn get customAllergens => text().withDefault(const Constant('[]'))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cached barcode lookups (Open Food Facts label data), so repeat
/// scans work offline. Allergen and trace lists are JSON-encoded
/// catalog keys.
class ProductCacheRows extends Table {
  TextColumn get barcode => text()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get brands => text().withDefault(const Constant(''))();
  TextColumn get ingredientsText => text().withDefault(const Constant(''))();
  TextColumn get allergenKeys => text().withDefault(const Constant('[]'))();
  TextColumn get traceKeys => text().withDefault(const Constant('[]'))();
  BoolColumn get hasAllergenData =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {barcode};
}

/// Products the user personally trusts (my-safe-foods, schema v8):
/// when a scan lands on Caution only because label data is missing,
/// the user can mark the product trusted. The row records what the
/// app verdict was at marking time and a fingerprint of the label
/// data behind it, so a later data change makes the trust stale
/// instead of silently extending it to new data. Keyed by barcode.
class TrustedProductRows extends Table {
  TextColumn get barcode => text()();
  TextColumn get name => text().withDefault(const Constant(''))();
  DateTimeColumn get markedAt => dateTime()();

  /// The app verdict level at marking time ('caution').
  TextColumn get verdictLevel =>
      text().withDefault(const Constant('caution'))();

  /// Fingerprint of the label data the verdict was computed from
  /// (see labelDataFingerprint in trusted_product.dart).
  TextColumn get fingerprint => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {barcode};
}

/// The user's care team (schema v8): providers imported from a
/// MyChart printout (change set 3) with their role or specialty and
/// any contact detail the export carried. On-device only, like
/// everything else in this store.
class CareTeamRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get role => text().withDefault(const Constant(''))();
  TextColumn get contact => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Care appointments (schema v14, owner request 2026-12-09): who,
/// when, where. On-device only, like the care team.
class AppointmentRows extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get providerName => text().withDefault(const Constant(''))();
  DateTimeColumn get startsAt => dateTime()();
  TextColumn get location => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Vitals readings: heart rate and blood pressure with the body
/// position at the time (lying, sitting, standing), so positional
/// changes can be captured for the POTS pack.
@TableIndex(name: 'idx_vital_logs_timestamp', columns: {#timestamp})
class VitalLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get position => text().withDefault(const Constant('Sitting'))();
  IntColumn get heartRate => integer().nullable()();
  IntColumn get systolic => integer().nullable()();
  IntColumn get diastolic => integer().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// Attached photo (schema v9), a [PhotoRows] id or null: the cuff
  /// display photo a reading was taken from, when it was.
  TextColumn get photoId => text().nullable()();

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  TextColumn get corrections => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Triggers the user is watching (MCAS histamine trigger watchlist).
/// Presence of a row means the trigger is on the user's watchlist.
class WatchedTriggerRows extends Table {
  TextColumn get name => text()();
  TextColumn get category => text().withDefault(const Constant(''))();
  DateTimeColumn get watchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {name};
}

/// App settings as key/value rows (theme choice, onboarding state).
/// Small, local, and inside the encrypted store like everything else.
class AppSettingsRows extends Table {
  TextColumn get key => text()();
  TextColumn get value => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {key};
}

/// Pantry inventory rows: what is on hand, how much, optional expiry.
class PantryItemRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get barcode => text().nullable()();
  RealColumn get quantity => real().withDefault(const Constant(1))();
  DateTimeColumn get expiryDate => dateTime().nullable()();
  DateTimeColumn get addedAt => dateTime()();

  /// Filing category (schema v10, 2026-11-20 pantry improvements):
  /// one of the canonical kPantryCategories values; rows written
  /// before v10 land in 'Other' by the column default.
  TextColumn get category => text().withDefault(const Constant('Other'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Saved recipes (schema v7): typed in by hand or imported from a
/// cookbook or magazine photo. Ingredients and steps are stored as
/// newline-joined text, one entry per line, in reading order.
class RecipeRows extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get source => text().withDefault(const Constant(''))();
  TextColumn get ingredients => text().withDefault(const Constant(''))();
  TextColumn get steps => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One-tap re-log templates: favorite meals and favorite scanned
/// products. Payload is JSON whose shape depends on kind.
class FavoriteRows extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get label => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Stored photos (schema v9): the metadata half of the photo-storage
/// foundation. The image bytes live as files in the app's documents
/// folder (downscaled on save, with a cached thumbnail beside each);
/// this row is what log entries reference by id, what the backup
/// format records sizes from, and what restore uses to write the
/// files back. The store stays the encrypted source of truth for
/// which photos exist.
class PhotoRows extends Table {
  TextColumn get id => text()();

  /// File name inside the photos folder (the photo's id with a .jpg
  /// extension); the thumbnail appends _thumb before the extension.
  TextColumn get fileName => text()();

  /// Byte size of the stored (downscaled) image file.
  IntColumn get byteSize => integer()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The privacy-receipt ledger (schema v9): every network call the
/// app makes, recorded locally so the user can see exactly what left
/// the phone. Barcode lookup is the app's only network traffic, in
/// two endpoint classes: 'barcode_lookup' (Open Food Facts) and
/// 'brave_backup_lookup' (the Brave web-search backup, which fires
/// only on an Open Food Facts miss and only when a build-time key
/// exists). Each row is one call: when, what kind of call, what was
/// sent (a barcode number), how it ended, and the response size
/// class. The ledger starts with v17 and says so in the UI; it does
/// not pretend to cover earlier versions.
class NetworkCallRows extends Table {
  TextColumn get id => text()();
  DateTimeColumn get at => dateTime()();

  /// Call kind: 'barcode_lookup' (the Open Food Facts product call)
  /// or 'brave_backup_lookup' (the Brave web-search backup call).
  TextColumn get endpointClass => text()();

  /// What was sent: the barcode digits for a lookup.
  TextColumn get detail => text().withDefault(const Constant(''))();

  /// 'ok', 'not_found', or 'error'.
  TextColumn get outcome => text().withDefault(const Constant('ok'))();

  /// Response body size in bytes, when a response arrived.
  IntColumn get responseBytes => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Flare episodes (schema v11): the episode layer of the Yao Stripe.
/// Episodes are stored records (owner decision Q12.3, 2026-11-23): the
/// app suggests boundaries from logged symptoms and the user confirms
/// or fixes them; a pack-settings toggle can switch grouping to fully
/// automatic. [status] is 'suggested', 'confirmed', or 'dismissed' —
/// a dismissed suggestion stays as a tombstone row so the same range
/// is never proposed twice. [origin] is 'app' (suggested), 'user'
/// (created or edited by hand), or 'auto' (auto-grouping toggle on).
/// [endedAt] is null while an episode is still open.
@TableIndex(name: 'idx_flare_episodes_started_at', columns: {#startedAt})
class FlareEpisodeRows extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text().withDefault(const Constant('yao'))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('suggested'))();
  TextColumn get origin => text().withDefault(const Constant('app'))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Flare detail (schema v16, v34): peak severity 0-5
  /// (null when not recorded), suspected triggers and what
  /// helped, in the user's own words. Never dosing advice.
  IntColumn get severity => integer().nullable()();
  TextColumn get triggers => text().withDefault(const Constant(''))();
  TextColumn get whatHelped => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Medication trial responses (schema v11): one person's recorded
/// verdict on one medication — 'helped', 'no_effect', or 'worse' —
/// plus optional notes (owner decision Q12.4, 2026-11-23). A response
/// usually belongs to a flare episode ([episodeId]), but the link is
/// nullable on purpose: trials can be logged outside episodes too,
/// and the Doctor Report's medication-trial history covers both.
@TableIndex(
  name: 'idx_episode_med_responses_recorded_at',
  columns: {#recordedAt},
)
class EpisodeMedResponseRows extends Table {
  TextColumn get id => text()();
  TextColumn get episodeId => text().nullable()();
  TextColumn get medicationName => text()();
  TextColumn get dose => text().withDefault(const Constant(''))();
  TextColumn get verdict => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get recordedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Episode-membership overrides (schema v11): the user's correction
/// to a dated record's episode membership (owner decision Q12.5,
/// 2026-11-23). Membership is computed by date overlap with confirmed
/// episodes by default; when a row exists here it wins: [detached]
/// true means "not in any episode", and a set [episodeId] attaches
/// the record to that episode. Keyed by ([recordKind], [recordId])
/// so the same mechanism covers every dated record type — symptom,
/// meal, medication, vital, lab, med_response — including record
/// types that do not exist yet.
@TableIndex(
  name: 'idx_episode_flag_overrides_record',
  columns: {#recordKind, #recordId},
  unique: true,
)
class EpisodeFlagOverrideRows extends Table {
  TextColumn get id => text()();
  TextColumn get recordKind => text()();
  TextColumn get recordId => text()();
  TextColumn get episodeId => text().nullable()();
  BoolColumn get detached => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Imported documents (schema v12, owner request 2026-12-04): one
/// row per PDF the user imported and confirmed — an EKG report,
/// a lab result, any care document. The original file's bytes live
/// in the app documents folder (DocumentStore) under [fileName];
/// this row carries the metadata, the full extracted text, and —
/// for EKGs — the machine-read measurements the user reviewed and
/// confirmed before saving. Parsed values are never written by
/// the parser itself: this table is written only from the review
/// screen's Save.
class DocumentRecordRows extends Table {
  TextColumn get id => text()();

  /// 'ekg' or 'report' (DocumentRecord.kindEkg / kindReport).
  TextColumn get kind => text()();
  TextColumn get title => text()();

  /// The picked file's original name, for provenance.
  TextColumn get sourceName => text()();

  /// The stored file's name inside the documents folder.
  TextColumn get fileName => text()();
  IntColumn get byteSize => integer()();
  DateTimeColumn get importedAt => dateTime()();

  /// The date printed on the document, when one could be read.
  DateTimeColumn get documentDate => dateTime().nullable()();

  /// The full text extracted from the PDF ('' when none was
  /// readable — a scanned image, most likely).
  TextColumn get extractedText => text().withDefault(const Constant(''))();

  // EKG measurements; all nullable, all user-confirmed.
  IntColumn get heartRateBpm => integer().nullable()();
  TextColumn get rhythm => text().nullable()();
  IntColumn get prIntervalMs => integer().nullable()();
  IntColumn get qrsDurationMs => integer().nullable()();
  IntColumn get qtcIntervalMs => integer().nullable()();
  IntColumn get axisDegrees => integer().nullable()();
  TextColumn get interpretation => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Pain-level logs (schema v13, 2026-12-06): one row per tap
/// on the chronic pain scale (1–10). Its own table on purpose —
/// the 1–10 scale does not fit the symptom severity 0–5
/// contract, so it never reads as a symptom to the pattern
/// detector or the reports.
@TableIndex(name: 'idx_pain_logs_timestamp', columns: {#timestamp})
class PainLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();

  /// 1–10 on the chronic pain scale (1 = no pain).
  IntColumn get level => integer()();

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  TextColumn get corrections => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Bristol stool logs (schema v13, 2026-12-06): one row per
/// tap on the Bristol Stool Scale (Types 1–7), optionally
/// paired with a stool color from the guide's spectrum. Color
/// and type are one row because the guide records them together
/// as a complete digestive observation; [color] is null when
/// no color was picked. Its own table for the same reason as
/// pain: the 1–7 type is not a symptom severity.
@TableIndex(name: 'idx_bristol_logs_timestamp', columns: {#timestamp})
class BristolLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();

  /// 1–7 on the Bristol Stool Scale.
  IntColumn get type => integer()();

  /// A kStoolColorKeys key, or null when no color was picked.
  TextColumn get color => text().nullable()();

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  TextColumn get corrections => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}


/// Sleep logs (schema v16, v34): one row per night/nap with
/// start, end, and a 0-5 quality the user picks. Duration is
/// derived, never stored, so corrections stay consistent.
@TableIndex(name: 'idx_sleep_logs_started_at', columns: {#startedAt})
class SleepLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime()();
  IntColumn get quality => integer().withDefault(const Constant(3))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get corrections => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Custom trackers (schema v16, v34): user-defined metrics
/// (name, unit, 0-max scale) closing the checklist gap vs
/// template tracker apps. Deleting a tracker keeps its logs
/// exportable by name snapshot on each log row.
class CustomTrackerRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get unit => text().withDefault(const Constant(''))();
  RealColumn get maxValue => real().withDefault(const Constant(10))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_custom_tracker_logs_timestamp', columns: {#timestamp})
class CustomTrackerLogs extends Table {
  TextColumn get id => text()();
  TextColumn get trackerId => text()();
  TextColumn get trackerName => text().withDefault(const Constant(''))();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get value => real()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Spoon/energy budget entries (schema v16, v34): activity
/// costs in spoons against a daily budget kept in settings
/// ('spoon_budget'). Pacing aid only, never medical advice.
@TableIndex(name: 'idx_energy_logs_timestamp', columns: {#timestamp})
class EnergyLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get activity => text()();
  RealColumn get spoons => real()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Weather observations (schema v16, v34): attached to a day
/// for pressure/humidity correlation. Source is 'manual' or
/// 'open-meteo' (opt-in fetch, coarse place name only, logged
/// in the privacy-receipt ledger).
@TableIndex(name: 'idx_weather_logs_timestamp', columns: {#timestamp})
class WeatherLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get temperatureC => real().nullable()();
  RealColumn get pressureHpa => real().nullable()();
  RealColumn get humidityPct => real().nullable()();
  TextColumn get condition => text().withDefault(const Constant(''))();
  TextColumn get source => text().withDefault(const Constant('manual'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Zebra Guardian's local store: Drift over SQLCipher, following the
/// GG_PRO pattern (NativeDatabase + PRAGMA key in setup). Encrypted from
/// day one; the key lives in platform secure storage and never leaves
/// the device.
@DriftDatabase(
  tables: [
    SymptomLogs,
    MealLogs,
    MedicationLogs,
    AllergyProfileRows,
    ProductCacheRows,
    FavoriteRows,
    VitalLogs,
    WatchedTriggerRows,
    PantryItemRows,
    AppSettingsRows,
    MedicationScheduleRows,
    RecipeRows,
    TrustedProductRows,
    CareTeamRows,
    PhotoRows,
    NetworkCallRows,
    FlareEpisodeRows,
    EpisodeMedResponseRows,
    EpisodeFlagOverrideRows,
    DocumentRecordRows,
    PainLogs,
    BristolLogs,
    AppointmentRows,
    SleepLogs,
    CustomTrackerRows,
    CustomTrackerLogs,
    EnergyLogs,
    WeatherLogs,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The current schema version, as a constant so the pre-upgrade
  /// safety copy (below) can compare it against the version marker
  /// without opening the store.
  static const int currentSchemaVersion = 16;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(allergyProfileRows);
        await m.createTable(productCacheRows);
        await m.createTable(favoriteRows);
      }
      if (from < 3) {
        await m.createTable(vitalLogs);
        await m.createTable(watchedTriggerRows);
      }
      if (from < 4) {
        await m.createTable(pantryItemRows);
      }
      if (from < 5) {
        await m.createTable(appSettingsRows);
      }
      if (from < 6) {
        await m.createTable(medicationScheduleRows);
        await m.addColumn(medicationLogs, medicationLogs.status);
      }
      if (from < 7) {
        await m.createTable(recipeRows);
      }
      if (from < 8) {
        await m.createTable(trustedProductRows);
        await m.createTable(careTeamRows);
      }
      if (from < 9) {
        // v17 foundations: photo storage, the privacy-receipt
        // ledger, photo references on the records a photo can
        // attach to, and timestamp indexes on the log tables
        // (the v17 evaluation's one database item, riding this
        // migration at near-zero cost).
        await m.createTable(photoRows);
        await m.createTable(networkCallRows);
        await m.addColumn(symptomLogs, symptomLogs.photoId);
        await m.addColumn(mealLogs, mealLogs.photoId);
        await m.addColumn(medicationLogs, medicationLogs.photoId);
        await m.addColumn(vitalLogs, vitalLogs.photoId);
        await m.addColumn(
          medicationScheduleRows,
          medicationScheduleRows.photoId,
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_symptom_logs_timestamp '
          'ON symptom_logs (timestamp)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_meal_logs_timestamp '
          'ON meal_logs (timestamp)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_medication_logs_timestamp '
          'ON medication_logs (timestamp)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_vital_logs_timestamp '
          'ON vital_logs (timestamp)',
        );
      }
      if (from < 10) {
        // Pantry categories (2026-11-20): one new column with a
        // default, so every existing row files under 'Other' and
        // the add/edit form can file it properly from there.
        await m.addColumn(pantryItemRows, pantryItemRows.category);
      }
      if (from < 11) {
        // Yao Stripe episode layer (owner decisions Q12.3–Q12.5,
        // 2026-11-23): stored flare episodes the user confirms or
        // fixes, medication trial responses that may stand alone
        // outside episodes, and the membership-override table whose
        // stored corrections win over date-computed episode flags.
        await m.createTable(flareEpisodeRows);
        await m.createTable(episodeMedResponseRows);
        await m.createTable(episodeFlagOverrideRows);
      }
      if (from < 12) {
        // Imported documents (owner request, 2026-12-04): the
        // original PDF is stored as a file; this table holds its
        // metadata, extracted text, and user-confirmed EKG fields.
        await m.createTable(documentRecordRows);
      }
      if (from < 13) {
        // Pain and Bristol scale logs (owner request, 2026-12-06):
        // one tap on a scale row is one row, in its own table so
        // neither scale reads as a symptom severity.
        await m.createTable(painLogs);
        await m.createTable(bristolLogs);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_pain_logs_timestamp '
          'ON pain_logs (timestamp)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bristol_logs_timestamp '
          'ON bristol_logs (timestamp)',
        );
      }
      if (from < 14) {
        // Appointments (owner request, 2026-12-09).
        await m.createTable(appointmentRows);
      }
      if (from < 15) {
        // Correction audit trail (2026-12-13): editing a past
        // log in place now records what changed, on the row
        // itself, so History and the reports can show it. The
        // corrected values were already what reports read; this
        // column is the visible note beside them.
        // A table created earlier in this same upgrade (pain
        // and Bristol from before v13) already carries the
        // column; add it only where it is missing.
        Future<void> addCorrections(
          TableInfo<Table, dynamic> table,
          GeneratedColumn<String> column,
        ) async {
          final info = await customSelect(
            'PRAGMA table_info(${table.actualTableName})',
          ).get();
          final exists = info.any((row) => row.data['name'] == 'corrections');
          if (!exists) await m.addColumn(table, column);
        }

        Future<void> addScheduledFor() async {
          final info = await customSelect(
            'PRAGMA table_info(medication_logs)',
          ).get();
          final exists = info.any(
            (row) => row.data['name'] == 'scheduled_for',
          );
          if (!exists) {
            await m.addColumn(medicationLogs, medicationLogs.scheduledFor);
          }
        }

        await addCorrections(symptomLogs, symptomLogs.corrections);
        await addCorrections(mealLogs, mealLogs.corrections);
        await addCorrections(medicationLogs, medicationLogs.corrections);
        await addCorrections(vitalLogs, vitalLogs.corrections);
        await addCorrections(painLogs, painLogs.corrections);
        await addCorrections(bristolLogs, bristolLogs.corrections);
        await addScheduledFor();
      }
      if (from < 16) {
        // v34 companion layer (2026-12-16): symptom body site +
        // start/end span, flare severity/triggers/what-helped,
        // and sleep / custom tracker / spoon-energy / weather
        // tables. Additive only; existing rows keep defaults.
        Future<bool> hasColumn(String table, String column) async {
          final info = await customSelect('PRAGMA table_info($table)').get();
          return info.any((row) => row.data['name'] == column);
        }

        if (!await hasColumn('symptom_logs', 'body_site')) {
          await m.addColumn(symptomLogs, symptomLogs.bodySite);
        }
        if (!await hasColumn('symptom_logs', 'started_at')) {
          await m.addColumn(symptomLogs, symptomLogs.startedAt);
        }
        if (!await hasColumn('symptom_logs', 'ended_at')) {
          await m.addColumn(symptomLogs, symptomLogs.endedAt);
        }
        if (!await hasColumn('flare_episode_rows', 'severity')) {
          await m.addColumn(flareEpisodeRows, flareEpisodeRows.severity);
        }
        if (!await hasColumn('flare_episode_rows', 'triggers')) {
          await m.addColumn(flareEpisodeRows, flareEpisodeRows.triggers);
        }
        if (!await hasColumn('flare_episode_rows', 'what_helped')) {
          await m.addColumn(flareEpisodeRows, flareEpisodeRows.whatHelped);
        }
        await m.createTable(sleepLogs);
        await m.createTable(customTrackerRows);
        await m.createTable(customTrackerLogs);
        await m.createTable(energyLogs);
        await m.createTable(weatherLogs);
      }
    },
  );

  /// Opens the on-device encrypted database, creating it on first run.
  ///
  /// Encryption is real only because pubspec.yaml selects the SQLCipher
  /// source for the sqlite3 native library (hooks.user_defines). This
  /// method verifies that at runtime: PRAGMA cipher_version returns a
  /// version string only when SQLCipher is actually compiled in, and a
  /// plaintext legacy file (from builds before the source selection)
  /// is removed rather than silently continued. Fails closed: if
  /// encryption is not active, the app refuses to open the store.
  static Future<AppDatabase> openEncrypted() =>
      _openEncryptedFile('zebra_guardian.db');

  /// Opens the sandboxed demo-data store (pack demo mode): a
  /// separate encrypted file beside the real store, under the
  /// same device key. Demo data never mixes with real data;
  /// writes made while demo mode is on land here and only here.
  static Future<AppDatabase> openEncryptedDemo() =>
      _openEncryptedFile('zebra_guardian_demo.db');

  /// Pre-upgrade safety copy (fresh-look audit, 2026-12-04):
  /// before a version-bump migration runs on an existing store,
  /// copy the file aside as `<name>.pre-upgrade-v<old>`. Until now
  /// a failed migration meant a dead app with the (well-built)
  /// encrypted backup tool unreachable behind the failed open;
  /// the copy at least keeps the pre-upgrade bytes on the device
  /// for recovery. The recorded version lives in a sidecar marker
  /// file written after every successful open, because the
  /// store's own user_version cannot be read without opening the
  /// encrypted file. No marker (every install predating this
  /// change) counts as unknown and still earns a copy, once.
  /// Best-effort by design: a copy failure must never block the
  /// open it protects. Exposed for tests.
  static Future<File?> makePreUpgradeCopy({
    required File dbFile,
    required File versionMarker,
    required int currentVersion,
  }) async {
    try {
      if (!await dbFile.exists()) return null;
      int? recorded;
      if (await versionMarker.exists()) {
        recorded = int.tryParse((await versionMarker.readAsString()).trim());
      }
      if (recorded == currentVersion) return null;
      final copy = File('${dbFile.path}.pre-upgrade-v${recorded ?? 'unknown'}');
      if (await copy.exists()) return copy;
      return await dbFile.copy(copy.path);
    } catch (_) {
      return null;
    }
  }

  static Future<AppDatabase> _openEncryptedFile(String fileName) async {
    final folder = await getApplicationDocumentsDirectory();
    final file = File(p.join(folder.path, fileName));
    if (await file.exists() && await _isPlaintextSqlite(file)) {
      await file.delete();
    }
    // If this open is about to migrate an older store, keep the
    // pre-upgrade bytes aside first (see makePreUpgradeCopy).
    final versionMarker = File(p.join(folder.path, '$fileName.schema-version'));
    await makePreUpgradeCopy(
      dbFile: file,
      versionMarker: versionMarker,
      currentVersion: currentSchemaVersion,
    );
    final key = await DbKeyStore().getOrCreateKey();
    if (key.isEmpty) {
      throw StateError('Encryption key missing; refusing to open store.');
    }
    final escapedKey = key.replaceAll("'", "''");
    final db = AppDatabase(
      LazyDatabase(
        () async => NativeDatabase(
          file,
          setup: (rawDb) {
            rawDb
              ..execute("PRAGMA key = '$escapedKey';")
              ..execute('PRAGMA cipher_memory_security = ON;');
          },
        ),
      ),
    );
    final cipher = await db
        .customSelect('PRAGMA cipher_version;')
        .getSingleOrNull();
    if (cipher == null || cipher.data.values.first == null) {
      await db.close();
      throw StateError(
        'SQLCipher is not active in this build; refusing to open store.',
      );
    }
    // The store opened and any migration succeeded: record the
    // schema version so the next version bump can make its
    // pre-upgrade copy under the right name. Best-effort.
    try {
      await versionMarker.writeAsString('$currentSchemaVersion');
    } catch (_) {
      // A missing marker only means the next bump copies under
      // 'unknown'; it must never fail the open.
    }
    return db;
  }

  /// A plaintext SQLite file starts with the ASCII header
  /// "SQLite format 3"; an SQLCipher file looks like random bytes.
  static Future<bool> _isPlaintextSqlite(File file) async {
    try {
      final raf = await file.open();
      final bytes = await raf.read(16);
      await raf.close();
      return String.fromCharCodes(bytes).startsWith('SQLite format 3');
    } catch (_) {
      return false;
    }
  }
}
