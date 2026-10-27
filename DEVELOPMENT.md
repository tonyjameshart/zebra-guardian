# Zebra Guardian: development notes

Started 2026-10-27 by Cosmo at Tony's direction. One app for the chronic
illness community, with focus on the rare-disease ("zebra") community:
the diagnosis journey, day-to-day management of care, and the challenge
of living with these illnesses.

Product plan: ~/workspace/zebra-guardians/product-plan-versatile-app-2026-10-27.md
(also in Drive, "Cosmo designs"). Competitive analyses beside it.

## Architecture

- lib/core/models: storage-agnostic log entry models (symptom, meal,
  medication), JSON serializable.
- lib/core/patterns: on-device pattern detector and symptom categorizer,
  generalized from the GG_PRO engine characterized by tests on 2026-10-26.
  The categorizer deliberately fixes GG_PRO's exact, case-sensitive
  matching.
- lib/features: today / log / insights / care shells; packs
  (condition_pack.dart, celiac flagship); evidence (doctor_report.dart);
  pantry (placeholder model, Phase 2 folds Celiac Pantry in here).

## Next build steps, in order

1. Persistence: Drift + SQLCipher following the GG_PRO pattern, behind
   the core models. Encrypted from day one, not bolted on later.
2. Logging flows: 10-second symptom log (severity chips), meal log with
   barcode scan, med log. Wire the Log page chips to real entry.
3. Insights: run the detector over stored entries; weekly pattern
   postcard; flare cards (plan addendum, 2026-10-27).
4. Evidence: Doctor Report rendering to PDF; FHIR R4 export ported from
   the GG_PRO FhirExportService (branch cosmo/hardening-2026-10-26).
5. Health Connect sync (Android), then HealthKit with the iOS build.
6. Play closed test: 12+ testers for 14 days before production.

## Rules that do not bend

- Local-first. Data stays on the device unless the user exports it.
- Patterns are candidates for discussion, never a diagnosis, in code
  comments, UI copy, and store listings alike.
- No medical advice. Flare cards are general information only.
