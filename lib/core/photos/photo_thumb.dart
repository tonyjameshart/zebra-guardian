import 'dart:io';

import 'package:flutter/material.dart';

import '../database/log_repository.dart';
import 'photo_store.dart';

/// A small cached thumbnail for a stored photo, used in entry
/// lists. Renders nothing when the photo or its file is gone (an old
/// backup can restore one without the other): a missing thumbnail
/// never breaks the entry it decorates.
class PhotoThumb extends StatelessWidget {
  const PhotoThumb({
    super.key,
    required this.repository,
    required this.photoId,
    this.size = 40,
  });

  final LogRepository repository;
  final String photoId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File?>(
      future: PhotoStore(repository).fileFor(photoId, thumbnail: true),
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null) return const SizedBox.shrink();
        return ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.file(
            file,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
