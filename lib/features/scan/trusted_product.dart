import '../../core/models/product.dart';

/// My-safe-foods (v16 change set 2): a product the user personally
/// trusts, marked from a scan whose app verdict was Caution because
/// label data was missing or insufficient.
///
/// The trust is the user's own call, recorded alongside the app
/// verdict, never instead of it: every later scan still shows the
/// app verdict first-class, with the trust shown next to it. The
/// trust is bound to the label data behind that verdict by
/// [fingerprint]; when Open Food Facts data for the barcode changes,
/// the fingerprint stops matching and the trust goes stale (the app
/// verdict leads again until the user re-confirms or drops it).
class TrustedProduct {
  const TrustedProduct({
    required this.barcode,
    required this.name,
    required this.markedAt,
    required this.verdictLevel,
    required this.fingerprint,
  });

  final String barcode;

  /// The product's display name at marking time.
  final String name;

  final DateTime markedAt;

  /// The app verdict level at marking time (a [VerdictLevel] name,
  /// 'caution' in practice: trust is only offered on Caution).
  final String verdictLevel;

  /// [labelDataFingerprint] of the label data at marking time.
  final String fingerprint;

  /// Whether this trust still matches [label]: the label data behind
  /// the barcode is the same data the user trusted.
  bool isCurrentFor(LabelData label) =>
      labelDataFingerprint(label) == fingerprint;

  Map<String, dynamic> toJson() => {
        'barcode': barcode,
        'name': name,
        'markedAt': markedAt.toUtc().toIso8601String(),
        'verdictLevel': verdictLevel,
        'fingerprint': fingerprint,
      };

  factory TrustedProduct.fromJson(Map<String, dynamic> json) =>
      TrustedProduct(
        barcode: json['barcode'] as String,
        name: (json['name'] as String?) ?? '',
        markedAt: DateTime.parse(json['markedAt'] as String),
        verdictLevel: (json['verdictLevel'] as String?) ?? 'caution',
        fingerprint: (json['fingerprint'] as String?) ?? '',
      );
}

/// How a stored trust relates to a fresh scan of the same barcode.
enum TrustState {
  /// The user has not trusted this barcode.
  none,

  /// Trusted, and the label data is unchanged since marking.
  current,

  /// Trusted, but the label data changed since marking: the trust
  /// no longer applies until the user re-confirms or removes it.
  stale,
}

/// The trust state for a scan: pure, so the scan page and the tests
/// agree on it.
TrustState trustStateFor(TrustedProduct? trusted, LabelData label) {
  if (trusted == null) return TrustState.none;
  return trusted.isCurrentFor(label) ? TrustState.current : TrustState.stale;
}

/// A stable fingerprint of exactly the label-data fields the verdict
/// engine reads: ingredient text, allergen keys, trace keys, and
/// whether an allergen declaration exists. Open Food Facts exposes
/// no revision stamp through the app's client, so the fingerprint is
/// a hash of the fetched payload fields themselves.
///
/// FNV-1a (64-bit) over a canonical serialization: deterministic
/// across runs and platforms, which is all a change detector needs.
/// It is not a security hash and is never used as one.
String labelDataFingerprint(LabelData label) {
  final allergens = label.allergenKeys.toList()..sort();
  final traces = label.traceKeys.toList()..sort();
  final payload = [
    label.ingredientsText,
    allergens.join(','),
    traces.join(','),
    label.hasAllergenData ? '1' : '0',
  ].join('\u0001');
  var hash = 0xcbf29ce484222325;
  for (final unit in payload.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
  }
  return hash.toRadixString(16).padLeft(16, '0');
}
