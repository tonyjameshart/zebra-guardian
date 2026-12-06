import 'package:flutter/material.dart';

import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';

/// Stool swatch fills, keyed by [kStoolColorKeys]. The fills
/// approximate the Stool Color Spectrum & Bristol Stool Scale
/// Guide's spectrum (2026-12-06).
const Map<String, Color> kStoolSwatchColors = {
  'khaki': Color(0xFFC3B091),
  'yellowish': Color(0xFFE3C565),
  'light_brown': Color(0xFFB08968),
  'classic_brown': Color(0xFF7B4B2A),
  'dark_brown': Color(0xFF4E342E),
  'olive': Color(0xFF6B7C3F),
  'deep_green': Color(0xFF2E5D34),
  'red': Color(0xFFB71C1C),
  'black': Color(0xFF212121),
};

/// The stool-color picker: the guide's nine spectrum swatches as
/// chips. Tapping a picked color again clears it; the color is
/// always optional. Shared by the Bristol scale card and the log
/// result card's Bristol edit dialog.
class StoolColorPicker extends StatelessWidget {
  const StoolColorPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// The picked [kStoolColorKeys] key, or null for no color.
  final String? selected;

  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final key in kStoolColorKeys)
          ChoiceChip(
            label: Text(s.stoolColorName(key)),
            avatar: CircleAvatar(
              backgroundColor:
                  kStoolSwatchColors[key] ?? Colors.transparent,
              radius: 9,
            ),
            selected: selected == key,
            onSelected: (picked) =>
                onSelected(picked ? key : null),
          ),
      ],
    );
  }
}
