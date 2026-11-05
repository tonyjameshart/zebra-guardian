import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../l10n/app_language.dart';
import '../import/photo_capture.dart';

/// The photo-attach control (v17 change set 2): one button that
/// offers camera or gallery, then a small "Photo attached" state
/// with a remove action. It holds no state itself: the owning form
/// keeps the bytes and decides when they are stored (on save, never
/// before, so attaching a photo is never a silent commit).
class PhotoAttachField extends StatelessWidget {
  const PhotoAttachField({
    super.key,
    required this.hasPhoto,
    required this.onPicked,
    required this.onRemoved,
  });

  final bool hasPhoto;
  final ValueChanged<Uint8List> onPicked;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    if (!hasPhoto) {
      return Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: () async {
            final photo = await showPhotoSourceSheet(context, s);
            if (photo != null) onPicked(photo.bytes);
          },
          icon: const Icon(Icons.add_a_photo_outlined),
          label: Text(s.addPhotoAction),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      );
    }
    return Row(
      children: [
        Icon(
          Icons.check_circle_outline,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(s.photoAttached)),
        TextButton(
          onPressed: onRemoved,
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          child: Text(s.removePhotoAction),
        ),
      ],
    );
  }
}
