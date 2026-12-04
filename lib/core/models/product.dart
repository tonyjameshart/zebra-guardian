/// A food product as label data: what a barcode lookup (or the local
/// cache of one) knows about it. This is label information only; the
/// physical package is always the source of truth.
library;

/// The label facts the verdict engine reasons over, independent of
/// where they came from (Open Food Facts today, the local cache after).
class LabelData {
  const LabelData({
    required this.ingredientsText,
    required this.allergenKeys,
    required this.traceKeys,
    required this.hasAllergenData,
  });

  /// Free-text ingredient list, may be empty when the source has none.
  final String ingredientsText;

  /// Catalog allergen keys (see allergy_profile.dart) the source lists
  /// as present in the product.
  final Set<String> allergenKeys;

  /// Catalog allergen keys the source lists as possible traces /
  /// may-contain.
  final Set<String> traceKeys;

  /// Whether the source provided an allergen declaration at all.
  /// Absent data must never read as "no allergens".
  final bool hasAllergenData;
}

/// A cached product lookup, stored in the encrypted local store so
/// repeat scans work offline.
class CachedProduct {
  const CachedProduct({
    required this.barcode,
    required this.name,
    required this.brands,
    required this.label,
    required this.fetchedAt,
    this.isBraveBackup = false,
  });

  final String barcode;
  final String name;
  final String brands;
  final LabelData label;
  final DateTime fetchedAt;

  /// True when this product came from the Brave web-search backup:
  /// a name-only guess, not label data. Never set for cached or
  /// Open Food Facts products; Brave results are never cached.
  final bool isBraveBackup;

  String get displayName {
    if (name.isNotEmpty && brands.isNotEmpty) return '$name ($brands)';
    if (name.isNotEmpty) return name;
    if (brands.isNotEmpty) return brands;
    return 'Unknown product';
  }

  Map<String, dynamic> toJson() => {
        'barcode': barcode,
        'name': name,
        'brands': brands,
        'ingredientsText': label.ingredientsText,
        'allergenKeys': label.allergenKeys.toList(),
        'traceKeys': label.traceKeys.toList(),
        'hasAllergenData': label.hasAllergenData,
        'fetchedAt': fetchedAt.toUtc().toIso8601String(),
        if (isBraveBackup) 'isBraveBackup': true,
      };

  factory CachedProduct.fromJson(Map<String, dynamic> json) => CachedProduct(
        barcode: json['barcode'] as String,
        name: (json['name'] as String?) ?? '',
        brands: (json['brands'] as String?) ?? '',
        label: LabelData(
          ingredientsText: (json['ingredientsText'] as String?) ?? '',
          allergenKeys:
              ((json['allergenKeys'] as List?) ?? const []).cast<String>().toSet(),
          traceKeys:
              ((json['traceKeys'] as List?) ?? const []).cast<String>().toSet(),
          hasAllergenData: (json['hasAllergenData'] as bool?) ?? false,
        ),
        fetchedAt: DateTime.parse(json['fetchedAt'] as String),
        isBraveBackup: (json['isBraveBackup'] as bool?) ?? false,
      );
}

/// A one-tap re-log template saved by the user: either a meal or a
/// scanned product. Payload is JSON whose shape depends on [kind]:
/// 'meal' holds a MealEntry-shaped map (minus id/timestamp);
/// 'product' holds {barcode, name}.
class FavoriteItem {
  const FavoriteItem({
    required this.id,
    required this.kind,
    required this.label,
    required this.payload,
    required this.createdAt,
  });

  final String id;
  final String kind;
  final String label;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
}
