import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

import '../../core/database/log_repository.dart';
import '../../features/medications/medication_schedule.dart';
import '../../l10n/app_language.dart';
import 'zebra_widget_data.dart';
import 'zebra_widget_snapshot.dart';

/// Suite-wide publisher: computes the [ZebraWidgetSnapshot] once from
/// the repository and pushes it to every surface.
///
/// * Phone widgets read it from `home_widget` storage (each Android
///   provider then re-renders).
/// * The watch receives the same map as JSON through the
///   `zebraguardian/wear` channel; the native side forwards it to the
///   Wear Data Layer at `/zg/state` (see ../wear/).
///
/// Supersedes the retired 2x2-only home widget publisher: same streak
/// and next-med computation, widened to the full snapshot.
abstract final class ZebraWidgetSuite {
  static const _channel = MethodChannel('zebraguardian/wear');

  static const _providers = [
    'ZebraWidget2x2Provider',
    'ZebraWidget1x1ScanProvider',
    'ZebraWidget2x1StripProvider',
    'ZebraWidget4x2DashboardProvider',
  ];

  static Future<ZebraWidgetSnapshot> compute(
    LogRepository repository, {
    LogRepository? settingsRepository,
  }) async {
    final meals = await repository.meals();
    final today = await repository.watchTodayData().first;
    final pantry = await repository.pantryItems();
    final now = DateTime.now();
    // The widget words follow the stored app language (2026-11-09).
    // App settings live in the real store even while the data
    // comes from the demo store, so the language is read from
    // [settingsRepository] when one is given (2026-11-10).
    final languageKey =
        await (settingsRepository ?? repository).getSetting('app_language');
    final strings = AppStrings.of(AppLanguage.fromStorage(languageKey));

    String? nextMed;
    var dueCount = 0;
    for (final dose in today.dueDoses) {
      if (dose.state == DoseState.due || dose.state == DoseState.upcoming) {
        dueCount++;
        nextMed ??= formatDoseTime(dose.scheduledAt);
      }
    }

    return ZebraWidgetSnapshot(
      streakDays: daysSinceLastSlip(
        meals.where((m) => !m.glutenFree).map((m) => m.timestamp),
        now,
      ),
      nextMedTime: nextMed,
      dueCount: dueCount,
      mealsToday: today.todayMeals.length,
      symptomsToday: today.todaySymptoms.length,
      pantryCount: pantry.length,
      pantryExpiring: pantryExpiringSoon(
        pantry.map((item) => item.expiryDate),
        now,
      ),
      strings: strings,
    );
  }

  /// Publish everywhere. Call after the store opens, and again after
  /// any log, med, or pantry change (the same moments the 2x2 used).
  static Future<void> publish(
    LogRepository repository, {
    LogRepository? settingsRepository,
  }) async {
    final snapshot = await compute(
      repository,
      settingsRepository: settingsRepository,
    );
    final storage = snapshot.toWidgetStorage();

    for (final entry in storage.entries) {
      await HomeWidget.saveWidgetData<String>(
        entry.key,
        entry.value.toString(),
      );
    }
    for (final provider in _providers) {
      await HomeWidget.updateWidget(name: provider);
    }

    // The watch is best-effort: no paired watch must never break the
    // phone widgets, so a missing native handler is swallowed here.
    try {
      await _channel.invokeMethod<void>('publishState', {
        'state': jsonEncode(storage),
      });
    } on MissingPluginException {
      // No wear module in this build. Phone widgets already updated.
    } on PlatformException {
      // Watch unreachable right now; it re-syncs on the next publish.
    }
  }
}
