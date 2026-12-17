import 'package:flutter/material.dart';

/// One option in a [SegmentedChoice].
class SegmentedChoiceOption<T> {
  const SegmentedChoiceOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Responsive segmented control.
///
/// Replaces Material [SegmentedButton] where labels wrapped
/// mid-word on phones ("Re por t", "Qu alit y" — Tony's
/// 2026-12-17 Care screenshot): four icon+label segments side by
/// side leave each label too narrow. Here options lay out in a
/// grid (two columns on phone widths when there are more than
/// two options), the icon sits above the label, and the label
/// is always a single line that scales down instead of wrapping.
/// Touch height is at least 56dp (64dp with an icon).
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<SegmentedChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = options.length > 2 && constraints.maxWidth < 560
            ? 2
            : options.length;
        final rows = <Widget>[];
        for (var start = 0; start < options.length; start += columns) {
          final slice = options.skip(start).take(columns).toList();
          rows.add(
            Row(
              children: [
                for (var i = 0; i < columns; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: i < slice.length
                        ? _tile(context, slice[i], theme, colors)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          );
          if (start + columns < options.length) {
            rows.add(const SizedBox(height: 8));
          }
        }
        return Column(mainAxisSize: MainAxisSize.min, children: rows);
      },
    );
  }

  Widget _tile(
    BuildContext context,
    SegmentedChoiceOption<T> option,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final isSelected = option.value == selected;
    final foreground = isSelected
        ? colors.onSecondaryContainer
        : colors.onSurface;
    return Semantics(
      button: true,
      selected: isSelected,
      label: option.label,
      child: Material(
        color: isSelected ? colors.secondaryContainer : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected ? colors.secondary : colors.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(option.value),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: option.icon == null ? 56 : 64,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (option.icon != null) ...[
                    Icon(option.icon, size: 22, color: foreground),
                    const SizedBox(height: 4),
                  ],
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      option.label,
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: foreground,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
