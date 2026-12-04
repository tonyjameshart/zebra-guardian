import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/documents/document_store.dart';
import '../../core/ids.dart';
import '../../core/models/document_record.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'ekg_parser.dart';

/// A picked PDF on its way to review: the original bytes, its
/// file name, the extracted text lines, and the EKG parse (null
/// when the text did not look like an EKG). A draft is not data —
/// it becomes a [DocumentRecord] only when the user confirms on
/// [DocumentReviewPage].
class ImportedPdfDraft {
  const ImportedPdfDraft({
    required this.bytes,
    required this.sourceName,
    required this.lines,
    required this.ekg,
  });

  final Uint8List bytes;
  final String sourceName;
  final List<String> lines;
  final EkgMeasurements? ekg;

  String get extractedText => lines.join('\n');
  bool get isEkg => ekg != null;
}

/// Review-and-confirm for a document import (owner request,
/// 2026-12-04): the parsed EKG fields are shown as editable
/// fields, the full extracted text is readable, and nothing is
/// written — no record, no stored file — until the user taps
/// Save. What saves is what the user leaves in the fields.
///
/// Standalone so tests can pump it directly with a draft fixture.
class DocumentReviewPage extends StatefulWidget {
  const DocumentReviewPage({
    super.key,
    required this.repository,
    required this.draft,
    this.documentStore,
  });

  final LogRepository repository;
  final ImportedPdfDraft draft;

  /// Injectable for tests; the real store writes under the app
  /// documents folder.
  final DocumentStore? documentStore;

  @override
  State<DocumentReviewPage> createState() => _DocumentReviewPageState();
}

class _DocumentReviewPageState extends State<DocumentReviewPage> {
  late final TextEditingController _title;
  late final TextEditingController _heartRate;
  late final TextEditingController _rhythm;
  late final TextEditingController _pr;
  late final TextEditingController _qrs;
  late final TextEditingController _qtc;
  late final TextEditingController _axis;
  late final TextEditingController _interpretation;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final ekg = widget.draft.ekg;
    final fromFile = _titleFromFileName();
    _title = TextEditingController(
      text: fromFile.isNotEmpty
          ? fromFile
          : (widget.draft.isEkg ? 'EKG' : widget.draft.sourceName),
    );
    _heartRate = TextEditingController(text: _intText(ekg?.heartRateBpm));
    _rhythm = TextEditingController(text: ekg?.rhythm ?? '');
    _pr = TextEditingController(text: _intText(ekg?.prIntervalMs));
    _qrs = TextEditingController(text: _intText(ekg?.qrsDurationMs));
    _qtc = TextEditingController(text: _intText(ekg?.qtcIntervalMs));
    _axis = TextEditingController(text: _intText(ekg?.axisDegrees));
    _interpretation = TextEditingController(text: ekg?.interpretation ?? '');
  }

  /// The file name without its extension, as the starting title.
  String _titleFromFileName() {
    final name = widget.draft.sourceName;
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  static String _intText(int? value) => value == null ? '' : '$value';

  static int? _parseInt(TextEditingController c) => int.tryParse(c.text.trim());

  static String? _nullIfEmpty(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _heartRate,
      _rhythm,
      _pr,
      _qrs,
      _qtc,
      _axis,
      _interpretation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final s = context.strings;
    setState(() {
      _saving = true;
      _error = null;
    });
    final draft = widget.draft;
    final id = newId(prefix: 'doc');
    final store = widget.documentStore ?? DocumentStore();
    // The file first: a record whose file was never stored would
    // be a false record, so a failed write fails the whole save
    // and the user keeps the review screen to retry from.
    final file = await store.savePdf(id, draft.bytes);
    if (file == null) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = s.documentSaveFailed;
      });
      return;
    }
    final ekg = draft.ekg;
    final record = DocumentRecord(
      id: id,
      kind: draft.isEkg ? DocumentRecord.kindEkg : DocumentRecord.kindReport,
      title: _title.text.trim().isEmpty ? draft.sourceName : _title.text.trim(),
      sourceName: draft.sourceName,
      fileName: DocumentStore.fileNameFor(id),
      byteSize: draft.bytes.length,
      importedAt: DateTime.now(),
      extractedText: draft.extractedText,
      documentDate: ekg?.documentDate,
      heartRateBpm: draft.isEkg ? _parseInt(_heartRate) : null,
      rhythm: draft.isEkg ? _nullIfEmpty(_rhythm) : null,
      prIntervalMs: draft.isEkg ? _parseInt(_pr) : null,
      qrsDurationMs: draft.isEkg ? _parseInt(_qrs) : null,
      qtcIntervalMs: draft.isEkg ? _parseInt(_qtc) : null,
      axisDegrees: draft.isEkg ? _parseInt(_axis) : null,
      interpretation: draft.isEkg ? _nullIfEmpty(_interpretation) : null,
    );
    try {
      await widget.repository.documentRepository.addDocument(record);
    } catch (e) {
      // The record failed after the file landed: remove the file
      // so a retry does not leave orphans behind.
      await store.deleteFile(record.fileName);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = s.importReadError('$e');
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool number = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final draft = widget.draft;
    return Scaffold(
      appBar: AppBar(title: Text(s.documentReviewTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              draft.isEkg ? s.ekgKindLabel : s.reportKindLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(s.documentReviewNote),
            const SizedBox(height: AppSpacing.lg),
            _field(_title, s.documentTitleLabel),
            if (draft.isEkg) ...[
              _field(_heartRate, s.heartRateLabel, number: true),
              _field(_rhythm, s.rhythmLabel),
              _field(_pr, s.prIntervalLabel, number: true),
              _field(_qrs, s.qrsDurationLabel, number: true),
              _field(_qtc, s.qtcIntervalLabel, number: true),
              _field(_axis, s.axisLabel, number: true),
              _field(_interpretation, s.interpretationLabel, maxLines: 4),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              s.extractedTextLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (draft.extractedText.trim().isEmpty)
              Text(s.noTextFoundNote)
            else
              Container(
                constraints: const BoxConstraints(maxHeight: 240),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(draft.extractedText),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            if (_error != null) ...[
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(s.saveAction),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            ),
          ],
        ),
      ),
    );
  }
}

/// One saved document, read back: its confirmed fields and its
/// full extracted text, with the stored original's provenance.
/// Deleting removes the record and its stored file.
class DocumentDetailPage extends StatelessWidget {
  const DocumentDetailPage({
    super.key,
    required this.repository,
    required this.record,
    this.documentStore,
  });

  final LogRepository repository;
  final DocumentRecord record;
  final DocumentStore? documentStore;

  Future<void> _delete(BuildContext context) async {
    final s = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.deleteDocumentTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await repository.documentRepository.deleteDocument(record.id);
    await (documentStore ?? DocumentStore()).deleteFile(record.fileName);
    if (context.mounted) Navigator.of(context).pop();
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final r = record;
    return Scaffold(
      appBar: AppBar(
        title: Text(r.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: s.deleteAction,
            onPressed: () => _delete(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _row(
              context,
              s.documentTitleLabel,
              r.isEkg ? s.ekgKindLabel : s.reportKindLabel,
            ),
            if (r.documentDate != null)
              _row(
                context,
                s.documentDateLabel,
                MaterialLocalizations.of(
                  context,
                ).formatMediumDate(r.documentDate!),
              ),
            if (r.heartRateBpm != null)
              _row(context, s.heartRateLabel, '${r.heartRateBpm}'),
            if (r.rhythm != null) _row(context, s.rhythmLabel, r.rhythm!),
            if (r.prIntervalMs != null)
              _row(context, s.prIntervalLabel, '${r.prIntervalMs}'),
            if (r.qrsDurationMs != null)
              _row(context, s.qrsDurationLabel, '${r.qrsDurationMs}'),
            if (r.qtcIntervalMs != null)
              _row(context, s.qtcIntervalLabel, '${r.qtcIntervalMs}'),
            if (r.axisDegrees != null)
              _row(context, s.axisLabel, '${r.axisDegrees}'),
            if (r.interpretation != null)
              _row(context, s.interpretationLabel, r.interpretation!),
            const SizedBox(height: AppSpacing.md),
            Text(
              s.extractedTextLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (r.extractedText.trim().isEmpty)
              Text(s.noTextFoundNote)
            else
              SelectableText(r.extractedText),
          ],
        ),
      ),
    );
  }
}
