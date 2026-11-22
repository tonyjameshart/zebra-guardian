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
    this.category = 'Other',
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

  /// The category this item belongs to. Defaults to 'Other'.
  final String category;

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
    String? category,
  }) =>
      PantryItem(
        id: id,
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
        addedAt: addedAt,
        barcode: barcode ?? this.barcode,
        expiryDate: expiryDate ?? this.expiryDate,
        category: category ?? this.category,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'barcode': barcode,
        'expiryDate': expiryDate?.toUtc().toIso8601String(),
        'addedAt': addedAt.toUtc().toIso8601String(),
        'category': category,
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
        category: (json['category'] as String?) ?? 'Other',
      );
}

/// Canonical stored values for pantry categories; 'Other' is the default.
const List<String> kPantryCategories = [
  'Other', 'Grains & pasta', 'Canned goods', 'Baking',
  'Snacks', 'Drinks', 'Frozen', 'Produce',
];

/// Threshold below which an item is considered low stock.
const double kPantryLowStockThreshold = 1;

/// Number of days before expiry to consider an item expiring soon.
const int kPantryExpiringSoonDays = 7;

/// Returns true if [item] is at or below the low-stock threshold.
bool pantryIsLowStock(PantryItem item) =>
    item.quantity <= kPantryLowStockThreshold;

/// Returns a new list of items at or below the low-stock threshold,
/// sorted by quantity ascending, ties broken by name ascending (case-insensitive).
List<PantryItem> lowStockItems(Iterable<PantryItem> items) {
  final filtered = items.where((i) => pantryIsLowStock(i)).toList();
  filtered.sort((a, b) {
    final qtyCompare = a.quantity.compareTo(b.quantity);
    if (qtyCompare != 0) return qtyCompare;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return filtered;
}

/// State of an item's expiry relative to [now].
enum PantryExpiryState { expired, expiringSoon, ok, noDate }

/// Returns the expiry state of [item] relative to [now].
PantryExpiryState pantryExpiryState(PantryItem item, DateTime now) {
  if (item.expiryDate == null) return PantryExpiryState.noDate;
  if (item.expiryDate!.isBefore(now)) return PantryExpiryState.expired;
  final soon = now.add(Duration(days: kPantryExpiringSoonDays));
  if (!item.expiryDate!.isAfter(soon)) return PantryExpiryState.expiringSoon;
  return PantryExpiryState.ok;
}

/// Returns a new list with dated items first (sorted by expiry ascending, ties by name),
/// followed by undated items sorted by name. Never mutates the input.
List<PantryItem> useFirstOrder(Iterable<PantryItem> items) {
  final dated = <PantryItem>[];
  final undated = <PantryItem>[];
  for (final item in items) {
    if (item.expiryDate != null) {
      dated.add(item);
    } else {
      undated.add(item);
    }
  }
  dated.sort((a, b) {
    final dateCompare = a.expiryDate!.compareTo(b.expiryDate!);
    if (dateCompare != 0) return dateCompare;
    return a.name.compareTo(b.name);
  });
  undated.sort((a, b) => a.name.compareTo(b.name));
  dated.addAll(undated);
  return dated;
}

/// Sorting options for pantry views.
enum PantrySort { name, expiry, quantity, recentlyAdded }

/// Filters [items] by [query] and [category], then sorts according to [sort].
/// Returns a new list. Never mutates the input.
List<PantryItem> applyPantryView(Iterable<PantryItem> items, {
  String query = '',
  String? category,
  PantrySort sort = PantrySort.name,
}) {
  final trimmedQuery = query.trim().toLowerCase();
  var filtered = items.where((item) {
    if (trimmedQuery.isNotEmpty && !item.name.toLowerCase().contains(trimmedQuery)) {
      return false;
    }
    if (category != null && item.category != category) {
      return false;
    }
    return true;
  }).toList();

  switch (sort) {
    case PantrySort.name:
      filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      break;
    case PantrySort.expiry:
      filtered = useFirstOrder(filtered);
      break;
    case PantrySort.quantity:
      filtered.sort((a, b) {
        final qtyCompare = a.quantity.compareTo(b.quantity);
        if (qtyCompare != 0) return qtyCompare;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
      break;
    case PantrySort.recentlyAdded:
      filtered.sort((a, b) {
        final dateCompare = b.addedAt.compareTo(a.addedAt);
        if (dateCompare != 0) return dateCompare;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
      break;
  }
  return filtered;
}