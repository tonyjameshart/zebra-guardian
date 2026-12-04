/// A document the user imported and kept (schema v12): the
/// original PDF lives in the app's private documents folder (see
/// DocumentStore), and this record — in the encrypted store —
/// carries its metadata, the full text read from it, and, for an
/// EKG/ECG report, the machine-read measurements the user reviewed
/// and confirmed on the import review screen.
///
/// Review rule (owner request, 2026-12-04): parsed values never
/// become record silently. A record exists only because the user
/// saw the parsed fields on the review screen and tapped Save;
/// what is stored here is what they confirmed, edits included.
class DocumentRecord {
  const DocumentRecord({
    required this.id,
    required this.kind,
    required this.title,
    required this.sourceName,
    required this.fileName,
    required this.byteSize,
    required this.importedAt,
    required this.extractedText,
    this.documentDate,
    this.heartRateBpm,
    this.rhythm,
    this.prIntervalMs,
    this.qrsDurationMs,
    this.qtcIntervalMs,
    this.axisDegrees,
    this.interpretation,
  });

  /// Kind value for a report the EKG parser recognized.
  static const String kindEkg = 'ekg';

  /// Kind value for any other imported report (labs and the like):
  /// original stored, full text extracted, no structured fields.
  static const String kindReport = 'report';

  final String id;

  /// [kindEkg] or [kindReport].
  final String kind;

  /// The user's title for the document (editable at review).
  final String title;

  /// The picked file's original name, for provenance.
  final String sourceName;

  /// The stored file's name inside the documents folder.
  final String fileName;

  /// Byte size of the stored PDF, as picked (PDFs are stored
  /// exactly as received — no re-encoding).
  final int byteSize;

  /// When the import was confirmed.
  final DateTime importedAt;

  /// The date printed on the document itself, when the parser
  /// could read one (an EKG's study date, a lab's collection
  /// date). Null when no date was found — never guessed.
  final DateTime? documentDate;

  /// The full text extracted from the PDF, lines joined. Empty
  /// when the PDF carried no readable text (a scanned image, most
  /// likely): the original is still stored, and the review screen
  /// says so plainly.
  final String extractedText;

  // EKG measurements (kindEkg only; null when the report did not
  // state them or the user cleared a field at review).

  final int? heartRateBpm;
  final String? rhythm;
  final int? prIntervalMs;
  final int? qrsDurationMs;
  final int? qtcIntervalMs;
  final int? axisDegrees;

  /// The machine's interpretation statement, verbatim as printed
  /// (edited only if the user edited it at review). This is the
  /// machine's statement, stored as evidence — the app draws no
  /// conclusion from it.
  final String? interpretation;

  bool get isEkg => kind == kindEkg;

  /// Whether any EKG measurement survived review.
  bool get hasEkgFields =>
      heartRateBpm != null ||
      rhythm != null ||
      prIntervalMs != null ||
      qrsDurationMs != null ||
      qtcIntervalMs != null ||
      axisDegrees != null ||
      interpretation != null;

  /// The backup format's shape for this record (the PDF bytes
  /// themselves ride beside it in the backup payload, keyed by
  /// id, the way photo bytes do).
  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind,
    'title': title,
    'sourceName': sourceName,
    'fileName': fileName,
    'byteSize': byteSize,
    'importedAt': importedAt.toUtc().toIso8601String(),
    'documentDate': documentDate?.toUtc().toIso8601String(),
    'extractedText': extractedText,
    'heartRateBpm': heartRateBpm,
    'rhythm': rhythm,
    'prIntervalMs': prIntervalMs,
    'qrsDurationMs': qrsDurationMs,
    'qtcIntervalMs': qtcIntervalMs,
    'axisDegrees': axisDegrees,
    'interpretation': interpretation,
  };

  factory DocumentRecord.fromJson(Map<String, dynamic> json) => DocumentRecord(
    id: json['id'] as String,
    kind: json['kind'] as String,
    title: json['title'] as String,
    sourceName: json['sourceName'] as String,
    fileName: json['fileName'] as String,
    byteSize: (json['byteSize'] as num?)?.toInt() ?? 0,
    importedAt: DateTime.parse(json['importedAt'] as String),
    extractedText: json['extractedText'] as String? ?? '',
    documentDate: json['documentDate'] == null
        ? null
        : DateTime.parse(json['documentDate'] as String),
    heartRateBpm: (json['heartRateBpm'] as num?)?.toInt(),
    rhythm: json['rhythm'] as String?,
    prIntervalMs: (json['prIntervalMs'] as num?)?.toInt(),
    qrsDurationMs: (json['qrsDurationMs'] as num?)?.toInt(),
    qtcIntervalMs: (json['qtcIntervalMs'] as num?)?.toInt(),
    axisDegrees: (json['axisDegrees'] as num?)?.toInt(),
    interpretation: json['interpretation'] as String?,
  );
}
