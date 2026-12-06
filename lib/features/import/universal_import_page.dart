import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/document_record.dart';
import '../../core/photos/photo_store.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'document_import.dart';
import 'document_review_page.dart';
import 'ekg_parser.dart';
import 'mychart_care_team.dart';
import 'mychart_medications.dart';
import 'pdf_text.dart';
import 'pharmacy_medications.dart';
import 'photo_capture.dart';
import 'photo_text.dart';
import 'pill_bottle.dart';

/// Where an import's data came from. Every review row carries its
/// source as a badge, so a mixed import never hides which document
/// a row was read from.
enum ImportSource { mychartPdf, pillBottle, pharmacySheet, document, reportPdf }

/// The source badge label for a review row.
String importSourceBadge(AppStrings s, ImportSource source) => switch (source) {
  ImportSource.mychartPdf => s.badgeMychart,
  ImportSource.pillBottle => s.badgeBottle,
  ImportSource.pharmacySheet => s.badgePharmacy,
  ImportSource.document => s.badgeDocument,
  ImportSource.reportPdf => s.badgeDocument,
};

/// One medication on its way to the review screen.
class ImportMedication {
  const ImportMedication({
    required this.med,
    required this.source,
    this.weak = false,
  });

  final ParsedMedication med;
  final ImportSource source;

  /// The parse could not fully anchor (a bottle label with no clear
  /// sig, say): the row is flagged "Check this one" and sorts first
  /// in its section.
  final bool weak;
}

/// One care-team member on its way to the review screen.
class ImportTeamMember {
  const ImportTeamMember({required this.member, required this.source});

  final ParsedCareTeamMember member;
  final ImportSource source;
}

/// What a completed universal import saved, handed back to whichever
/// entry point opened it so it can confirm with a snackbar. Field
/// names match the v16 MyChart result on purpose: the entry points
/// barely changed.
class UniversalImportResult {
  const UniversalImportResult({
    required this.medications,
    required this.careTeam,
    this.documents = 0,
  });

  final int medications;
  final int careTeam;

  /// Documents saved through the report-PDF flow (2026-12-04):
  /// a saved document pops the import with this set and no
  /// medication/team counts.
  final int documents;
}

/// Universal import (v17 change set 1): one door for every paper and
/// portal record. Four sources on one screen (a portal PDF, pill
/// bottle photos, a pharmacy sheet, or almost any care document),
/// every one of them parsed on-device and landed on the same
/// review-and-confirm screen ([UniversalReviewView]): rows editable
/// and uncheckable, duplicates defaulted to skip, weak parses
/// flagged and sorted first, one Save.
///
/// The MyChart flow remains inside this page as the first source,
/// unchanged in behavior; the old standalone page is gone.
class UniversalImportPage extends StatefulWidget {
  const UniversalImportPage({
    super.key,
    required this.repository,
    this.initialSource,
    this.initialBottleLines,
    this.initialBottlePhoto,
  });

  final LogRepository repository;

  /// Opens the page already on one source (the dose-by-bottle
  /// no-match path lands on the bottle review this way).
  final ImportSource? initialSource;

  /// Pre-read bottle lines (dose-by-bottle hands its OCR over rather
  /// than making the user photograph the bottle twice).
  final List<String>? initialBottleLines;
  final Uint8List? initialBottlePhoto;

  @override
  State<UniversalImportPage> createState() => _UniversalImportPageState();
}

class _UniversalImportPageState extends State<UniversalImportPage> {
  ImportSource? _source;
  List<ImportMedication>? _meds;
  List<ImportTeamMember>? _team;
  Uint8List? _labelPhotoBytes;
  String? _error;
  bool _busy = false;

  /// Bottle capture state: the photos taken so far, in order.
  final List<CapturedPhoto> _bottlePhotos = [];

  @override
  void initState() {
    super.initState();
    _source = widget.initialSource;
    final lines = widget.initialBottleLines;
    if (lines != null) {
      _labelPhotoBytes = widget.initialBottlePhoto;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reviewBottleLines(lines);
      });
    }
  }

  // -- Source flows ---------------------------------------------------

  /// Picks a PDF and returns its bytes, its file name, and its
  /// extracted text lines.
  Future<({Uint8List bytes, String name, List<String> lines})?>
  _pickPdf() async {
    final s = context.strings;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      setState(() => _error = s.importFileUnreadable);
      return null;
    }
    // The parse runs on a worker isolate (compute): a multi-page
    // portal packet is seconds of CPU-bound work, and the UI isolate
    // must stay free so the busy spinner can animate (H3).
    return (
      bytes: bytes,
      name: file.name,
      lines: await compute(extractPdfLines, bytes),
    );
  }

  Future<List<String>?> _pickPdfLines() async {
    final picked = await _pickPdf();
    return picked?.lines;
  }

  /// The report-PDF flow (2026-12-04): any report PDF — an EKG,
  /// a lab result, a letter — imports as a stored document. The
  /// EKG parser takes its structured pass; either way the user
  /// reviews and confirms on the document review screen before
  /// anything is saved, and a confirmed save ends the import.
  Future<void> _reportPdf() => _runFlow(() async {
    final picked = await _pickPdf();
    if (picked == null || !mounted) return;
    // The structured EKG pass runs on a worker isolate too (H3),
    // for the same reason as the PDF parse above.
    final ekg = await compute(parseEkgReport, picked.lines);
    if (!mounted) return;
    final draft = ImportedPdfDraft(
      bytes: picked.bytes,
      sourceName: picked.name,
      lines: picked.lines,
      ekg: ekg,
    );
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            DocumentReviewPage(repository: widget.repository, draft: draft),
      ),
    );
    if (saved == true && mounted) {
      Navigator.of(context).pop(
        const UniversalImportResult(medications: 0, careTeam: 0, documents: 1),
      );
    }
  });

  Future<void> _runFlow(Future<void> Function() flow) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await flow();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = context.strings.importReadError('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _mychartPdf() => _runFlow(() async {
    final lines = await _pickPdfLines();
    if (lines == null || !mounted) return;
    final meds = parseMyChartMedications(lines);
    final team = parseMyChartCareTeam(lines);
    _toReview(
      meds: [
        for (final m in meds)
          ImportMedication(med: m, source: ImportSource.mychartPdf),
      ],
      team: [
        for (final t in team)
          ImportTeamMember(member: t, source: ImportSource.mychartPdf),
      ],
    );
  });

  Future<void> _pharmacyPhoto(CapturedPhoto photo) => _runFlow(() async {
    final lines = await recognizePhotoLines(
      photo.bytes,
      extension: photo.extension,
    );
    _reviewPharmacyLines(lines);
  });

  Future<void> _pharmacyPdf() => _runFlow(() async {
    final lines = await _pickPdfLines();
    if (lines == null || !mounted) return;
    _reviewPharmacyLines(lines);
  });

  void _reviewPharmacyLines(List<String> lines) {
    final meds = parsePharmacyMedications(lines);
    final pharmacy = pharmacyContactFromLines(lines);
    _toReview(
      meds: [
        for (final m in meds)
          ImportMedication(med: m, source: ImportSource.pharmacySheet),
      ],
      team: [
        if (pharmacy != null)
          ImportTeamMember(
            member: pharmacy,
            source: ImportSource.pharmacySheet,
          ),
      ],
    );
  }

  Future<void> _documentPhoto(CapturedPhoto photo) => _runFlow(() async {
    final lines = await recognizePhotoLines(
      photo.bytes,
      extension: photo.extension,
    );
    _reviewDocumentLines(lines);
  });

  Future<void> _documentPdf() => _runFlow(() async {
    final lines = await _pickPdfLines();
    if (lines == null || !mounted) return;
    _reviewDocumentLines(lines);
  });

  void _reviewDocumentLines(List<String> lines) {
    final kind = classifyDocument(lines);
    final source = kind == DocumentKind.myChart
        ? ImportSource.mychartPdf
        : ImportSource.document;
    final parsed = parseGenericDocument(lines);
    _toReview(
      meds: [
        for (final m in parsed.medications)
          ImportMedication(med: m, source: source),
      ],
      team: [
        for (final t in parsed.careTeam)
          ImportTeamMember(member: t, source: source),
      ],
    );
  }

  Future<void> _readBottlePhotos() => _runFlow(() async {
    final lines = <String>[];
    for (final photo in _bottlePhotos) {
      lines.addAll(
        await recognizePhotoLines(photo.bytes, extension: photo.extension),
      );
    }
    if (!mounted) return;
    _labelPhotoBytes = _bottlePhotos.first.bytes;
    _reviewBottleLines(lines);
  });

  void _reviewBottleLines(List<String> lines) {
    final result = parsePillBottleLabel(lines);
    final team = <ImportTeamMember>[];
    if (result.pharmacyName.isNotEmpty) {
      final contact = [
        if (result.pharmacyPhone.isNotEmpty) result.pharmacyPhone,
        if (result.pharmacyAddress.isNotEmpty) result.pharmacyAddress,
      ].join(' · ');
      team.add(
        ImportTeamMember(
          member: ParsedCareTeamMember(
            name: result.pharmacyName,
            role: pharmacyRole,
            contact: contact,
          ),
          source: ImportSource.pillBottle,
        ),
      );
    }
    if (result.medication.prescriber != null) {
      team.add(
        ImportTeamMember(
          member: ParsedCareTeamMember(
            name: result.medication.prescriber!,
            role: prescriberRole,
            contact: '',
          ),
          source: ImportSource.pillBottle,
        ),
      );
    }
    _toReview(
      meds: [
        ImportMedication(
          med: result.medication,
          source: ImportSource.pillBottle,
          weak: result.weak,
        ),
      ],
      team: team,
    );
  }

  void _toReview({
    required List<ImportMedication> meds,
    required List<ImportTeamMember> team,
  }) {
    if (!mounted) return;
    if (meds.isEmpty && team.isEmpty) {
      setState(() => _error = context.strings.importNothingFound);
      return;
    }
    setState(() {
      _meds = meds;
      _team = team;
    });
  }

  // -- Views ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final meds = _meds;
    return Scaffold(
      appBar: AppBar(
        title: Text(meds == null ? s.importTitle : s.importReviewTitle),
      ),
      body: SafeArea(
        child: meds == null
            ? _sourceView(context)
            : UniversalReviewView(
                repository: widget.repository,
                medications: meds,
                careTeam: _team ?? const [],
                labelPhotoBytes: _labelPhotoBytes,
                onDone: (result) => Navigator.of(context).pop(result),
              ),
      ),
    );
  }

  Widget _sourceView(BuildContext context) {
    final s = context.strings;
    final source = _source;
    if (_busy) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        if (source == null) ...[
          Text(s.importHubBody),
          const SizedBox(height: AppSpacing.lg),
          _sourceCard(
            context,
            icon: Icons.picture_as_pdf_outlined,
            title: s.importSourceMychartTitle,
            body: s.importSourceMychartBody,
            onTap: () => setState(() => _source = ImportSource.mychartPdf),
          ),
          _sourceCard(
            context,
            icon: Icons.medication_outlined,
            title: s.importSourceBottleTitle,
            body: s.importSourceBottleBody,
            onTap: () => setState(() => _source = ImportSource.pillBottle),
          ),
          _sourceCard(
            context,
            icon: Icons.local_pharmacy_outlined,
            title: s.importSourcePharmacyTitle,
            body: s.importSourcePharmacyBody,
            onTap: () => setState(() => _source = ImportSource.pharmacySheet),
          ),
          _sourceCard(
            context,
            icon: Icons.description_outlined,
            title: s.importSourceDocumentTitle,
            body: s.importSourceDocumentBody,
            onTap: () => setState(() => _source = ImportSource.document),
          ),
          _sourceCard(
            context,
            icon: Icons.monitor_heart_outlined,
            title: s.importSourceReportTitle,
            body: s.importSourceReportBody,
            onTap: () => setState(() => _source = ImportSource.reportPdf),
          ),
          _savedDocumentsSection(context),
        ] else ...[
          TextButton.icon(
            onPressed: () => setState(() => _source = null),
            icon: const Icon(Icons.arrow_back),
            label: Text(s.importTitle),
          ),
          const SizedBox(height: AppSpacing.sm),
          switch (source) {
            ImportSource.mychartPdf => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.importFromMychartBody),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: _mychartPdf,
                  icon: const Icon(Icons.upload_file),
                  label: Text(s.chooseMychartPdfAction),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                ),
              ],
            ),
            ImportSource.pillBottle => _bottleCaptureView(context),
            ImportSource.pharmacySheet => _photoOrPdfView(
              context,
              onPhoto: _pharmacyPhoto,
              onPdf: _pharmacyPdf,
            ),
            ImportSource.document => _photoOrPdfView(
              context,
              onPhoto: _documentPhoto,
              onPdf: _documentPdf,
            ),
            ImportSource.reportPdf => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.importSourceReportBody),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: _reportPdf,
                  icon: const Icon(Icons.upload_file),
                  label: Text(s.choosePdfAction),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                ),
              ],
            ),
          },
        ],
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }

  Widget _sourceCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String body,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(body),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  /// The documents saved through the report-PDF flow, newest
  /// first: each opens its detail page (confirmed fields, full
  /// text, delete). Renders nothing until one exists.
  Widget _savedDocumentsSection(BuildContext context) {
    final s = context.strings;
    return StreamBuilder<List<DocumentRecord>>(
      stream: widget.repository.documentRepository.watchDocuments(),
      builder: (context, snapshot) {
        final docs = snapshot.data ?? const <DocumentRecord>[];
        if (docs.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.lg),
            Text(
              s.savedDocumentsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final doc in docs)
              Card(
                child: ListTile(
                  leading: Icon(
                    doc.isEkg
                        ? Icons.monitor_heart_outlined
                        : Icons.description_outlined,
                  ),
                  title: Text(doc.title),
                  subtitle: Text(
                    '${doc.isEkg ? s.ekgKindLabel : s.reportKindLabel}'
                    ' · ${MaterialLocalizations.of(context).formatMediumDate(doc.documentDate ?? doc.importedAt)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DocumentDetailPage(
                        repository: widget.repository,
                        record: doc,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _photoOrPdfView(
    BuildContext context, {
    required Future<void> Function(CapturedPhoto) onPhoto,
    required Future<void> Function() onPdf,
  }) {
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () async {
                final photo = await takePhoto();
                if (photo != null) await onPhoto(photo);
              },
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(s.takePhotoAction),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final photo = await chooseFromGallery();
                if (photo != null) await onPhoto(photo);
              },
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(s.chooseFromGalleryAction),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            ),
            OutlinedButton.icon(
              onPressed: onPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(s.choosePdfAction),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _bottleCaptureView(BuildContext context) {
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.bottleInstructions),
        const SizedBox(height: AppSpacing.md),
        if (_bottlePhotos.isNotEmpty)
          Text(s.photosReadyCount(_bottlePhotos.length)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () async {
                final photo = await takePhoto();
                if (photo != null) {
                  setState(() => _bottlePhotos.add(photo));
                }
              },
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(
                _bottlePhotos.isEmpty
                    ? s.takePhotoAction
                    : s.addAnotherPhotoAction,
              ),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final photo = await chooseFromGallery();
                if (photo != null) {
                  setState(() => _bottlePhotos.add(photo));
                }
              },
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(s.chooseFromGalleryAction),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          onPressed: _bottlePhotos.isEmpty ? null : _readBottlePhotos,
          icon: const Icon(Icons.document_scanner_outlined),
          label: Text(s.importReviewTitle),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      ],
    );
  }
}

/// The single review-and-confirm screen for a universal import:
/// parsed medications and care team listed together, each row
/// carrying its source badge, editable and uncheckable, duplicates
/// against existing app data flagged and defaulted to skip, weak
/// parses flagged "Check this one" and sorted first in their
/// section, and one Save that commits everything still checked.
///
/// Standalone so tests can pump it directly with parsed fixtures.
class UniversalReviewView extends StatefulWidget {
  const UniversalReviewView({
    super.key,
    required this.repository,
    required this.medications,
    required this.careTeam,
    required this.onDone,
    this.labelPhotoBytes,
  });

  final LogRepository repository;
  final List<ImportMedication> medications;
  final List<ImportTeamMember> careTeam;
  final ValueChanged<UniversalImportResult> onDone;

  /// The bottle label photo (first shot), when the import came from
  /// bottle photos: bottle med rows offer to keep it.
  final Uint8List? labelPhotoBytes;

  @override
  State<UniversalReviewView> createState() => _UniversalReviewViewState();
}

class _UniversalReviewViewState extends State<UniversalReviewView> {
  List<_MedRow>? _medRows;
  List<_TeamRow>? _teamRows;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    final existingMeds = (await widget.repository.medicationSchedules())
        .map((s) => s.name.trim().toLowerCase())
        .toSet();
    final existingTeam = (await widget.repository.careTeamMembers())
        .map((m) => m.name.trim().toLowerCase())
        .toSet();
    if (!mounted) return;
    // Weak parses sort first inside their section: they are the rows
    // most likely to be wrong, so they get the user's eyes first.
    final meds = [...widget.medications]
      ..sort((a, b) => (b.weak ? 1 : 0).compareTo(a.weak ? 1 : 0));
    setState(() {
      _medRows = [
        for (final item in meds)
          _MedRow(
            item: item,
            duplicate: existingMeds.contains(
              item.med.name.trim().toLowerCase(),
            ),
          ),
      ];
      _teamRows = [
        for (final item in widget.careTeam)
          _TeamRow(
            item: item,
            duplicate: existingTeam.contains(
              item.member.name.trim().toLowerCase(),
            ),
          ),
      ];
    });
  }

  @override
  void dispose() {
    for (final row in _medRows ?? const <_MedRow>[]) {
      row.dispose();
    }
    for (final row in _teamRows ?? const <_TeamRow>[]) {
      row.dispose();
    }
    super.dispose();
  }

  int get _includedCount =>
      (_medRows ?? const []).where((r) => r.include).length +
      (_teamRows ?? const []).where((r) => r.include).length;

  Future<void> _save() async {
    setState(() => _saving = true);
    // The bottle label photo is stored at most once, on Save, and
    // shared by the bottle rows that asked to keep it.
    String? labelPhotoId;
    final wantsPhoto = (_medRows ?? const <_MedRow>[]).any(
      (r) => r.include && r.keepPhoto,
    );
    if (wantsPhoto && widget.labelPhotoBytes != null) {
      final stored = await PhotoStore(
        widget.repository,
      ).savePhoto(widget.labelPhotoBytes!);
      labelPhotoId = stored?.id;
    }
    var medCount = 0;
    for (final row in _medRows ?? const <_MedRow>[]) {
      if (!row.include) continue;
      final times = row.timesController.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      await widget.repository.addMedicationSchedule(
        name: row.nameController.text.trim(),
        dose: row.doseController.text.trim(),
        times: times,
        photoId: row.keepPhoto ? labelPhotoId : null,
      );
      medCount++;
    }
    var teamCount = 0;
    for (final row in _teamRows ?? const <_TeamRow>[]) {
      if (!row.include) continue;
      final name = row.nameController.text.trim();
      if (name.isEmpty) continue;
      await widget.repository.addCareTeamMember(
        name: name,
        role: row.roleController.text.trim(),
        contact: row.contactController.text.trim(),
      );
      teamCount++;
    }
    if (!mounted) return;
    widget.onDone(
      UniversalImportResult(medications: medCount, careTeam: teamCount),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final medRows = _medRows;
    final teamRows = _teamRows;
    if (medRows == null || teamRows == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Text(
            s.importReviewBody,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              if (medRows.isNotEmpty) ...[
                _heading(context, s.importMedicationsHeading),
                for (final row in medRows) _medCard(context, row),
              ],
              if (teamRows.isNotEmpty) ...[
                _heading(context, s.importCareTeamHeading),
                for (final row in teamRows) _teamCard(context, row),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: FilledButton.icon(
            onPressed: _saving || _includedCount == 0 ? null : _save,
            icon: const Icon(Icons.download_done),
            label: Text(s.saveImportAction(_includedCount)),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
          ),
        ),
      ],
    );
  }

  Widget _heading(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _medCard(BuildContext context, _MedRow row) {
    final s = context.strings;
    final item = row.item;
    final med = item.med;
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: row.include,
                  onChanged: (v) => setState(() => row.include = v ?? false),
                ),
                Expanded(
                  child: TextField(
                    controller: row.nameController,
                    decoration: InputDecoration(
                      labelText: s.medicationNameLabel,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            TextField(
              controller: row.doseController,
              decoration: InputDecoration(
                labelText: s.doseDirectionsLabel,
                isDense: true,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: row.timesController,
              decoration: InputDecoration(
                labelText: s.timesOfDayLabel,
                hintText: '08:00, 20:00',
                isDense: true,
              ),
            ),
            if (med.prescriber != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                s.prescriberLine(med.prescriber!),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                Chip(label: Text(importSourceBadge(s, item.source))),
                if (item.weak) Chip(label: Text(s.chipCheckThis)),
                if (row.duplicate) Chip(label: Text(s.chipAlreadySaved)),
                if (med.asNeeded) Chip(label: Text(s.chipAsNeeded)),
                if (!med.hasSig) Chip(label: Text(s.chipNoDirectionsDoc)),
                if (med.alsoKnownAs != null)
                  Chip(label: Text(s.alsoKnownAsChip(med.alsoKnownAs!))),
                if (med.genericName != null)
                  Chip(label: Text(s.genericChip(med.genericName!))),
              ],
            ),
            if (item.source == ImportSource.pillBottle &&
                widget.labelPhotoBytes != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.keepLabelPhotoLabel),
                value: row.keepPhoto,
                onChanged: (v) => setState(() => row.keepPhoto = v ?? false),
              ),
          ],
        ),
      ),
    );
  }

  Widget _teamCard(BuildContext context, _TeamRow row) {
    final s = context.strings;
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: row.include,
                  onChanged: (v) => setState(() => row.include = v ?? false),
                ),
                Expanded(
                  child: TextField(
                    controller: row.nameController,
                    decoration: InputDecoration(
                      labelText: s.nameLabel,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            TextField(
              controller: row.roleController,
              decoration: InputDecoration(
                labelText: s.roleLabel,
                isDense: true,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: row.contactController,
              decoration: InputDecoration(
                labelText: s.contactLabel,
                isDense: true,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                Chip(label: Text(importSourceBadge(s, row.item.source))),
                if (row.duplicate) Chip(label: Text(s.chipAlreadySaved)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MedRow {
  _MedRow({required this.item, required this.duplicate})
    : include = !duplicate,
      keepPhoto = item.source == ImportSource.pillBottle,
      nameController = TextEditingController(text: item.med.name),
      doseController = TextEditingController(text: item.med.dose),
      timesController = TextEditingController(text: item.med.times.join(', '));

  final ImportMedication item;
  final bool duplicate;
  bool include;
  bool keepPhoto;
  final TextEditingController nameController;
  final TextEditingController doseController;
  final TextEditingController timesController;

  void dispose() {
    nameController.dispose();
    doseController.dispose();
    timesController.dispose();
  }
}

class _TeamRow {
  _TeamRow({required this.item, required this.duplicate})
    : include = !duplicate,
      nameController = TextEditingController(text: item.member.name),
      roleController = TextEditingController(text: item.member.role),
      contactController = TextEditingController(text: item.member.contact);

  final ImportTeamMember item;
  final bool duplicate;
  bool include;
  final TextEditingController nameController;
  final TextEditingController roleController;
  final TextEditingController contactController;

  void dispose() {
    nameController.dispose();
    roleController.dispose();
    contactController.dispose();
  }
}
