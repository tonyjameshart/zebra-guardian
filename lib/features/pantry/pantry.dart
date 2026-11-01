/// Pantry module: the celiac pack's pantry layer (Phase 2 of the
/// product plan), now a real inventory: what is on hand, how much, and
/// when it expires. Items arrive by barcode scan (with the same
/// label-language verdict the scanner shows) or by manual entry.
class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.addedAt,
    this.barcode,
    this.expiryDate,
  });

  final String id;
  final String name;

  /// How much is on hand (units, cans, boxes: whatever the user
  /// counts). Fractional amounts are allowed.
  final double quantity;

  /// The scanned barcode, when the item came in by scan. Links the
  /// item back to the cached label data for its verdict.
  final String? barcode;

  /// Optional use-by date the user picked.
  final DateTime? expiryDate;

  final DateTime addedAt;

  /// Display for [quantity]: whole numbers without a trailing ".0".
  String get quantityLabel {
    if (quantity == quantity.roundToDouble()) {
      return '${quantity.toInt()}';
    }
    return quantity.toStringAsFixed(1);
  }

  PantryItem copyWith({
    String? name,
    double? quantity,
    String? barcode,
    DateTime? expiryDate,
  }) =>
      PantryItem(
        id: id,
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
        addedAt: addedAt,
        barcode: barcode ?? this.barcode,
        expiryDate: expiryDate ?? this.expiryDate,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'barcode': barcode,
        'expiryDate': expiryDate?.toUtc().toIso8601String(),
        'addedAt': addedAt.toUtc().toIso8601String(),
      };

  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        barcode: json['barcode'] as String?,
        expiryDate: json['expiryDate'] == null
            ? null
            : DateTime.parse(json['expiryDate'] as String),
        addedAt: DateTime.parse(json['addedAt'] as String),
      );
}
