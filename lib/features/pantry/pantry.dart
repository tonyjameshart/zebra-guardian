/// Pantry module: folds Celiac Pantry into the app as the celiac pack's
/// pantry layer (Phase 2 of the product plan).
///
/// Scope when built: pantry stock, meal plans, and shopping lists net of
/// what is already on hand. Placeholder model only, for now.
class PantryItem {
  const PantryItem({
    required this.name,
    required this.quantity,
    this.glutenFreeCertified = false,
  });

  final String name;
  final double quantity;
  final bool glutenFreeCertified;
}
