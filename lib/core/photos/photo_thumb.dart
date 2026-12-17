import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../database/log_repository.dart';
import 'photo_store.dart';

class PhotoThumb extends StatefulWidget {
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
  State<PhotoThumb> createState() => _PhotoThumbState();
}

class _PhotoThumbState extends State<PhotoThumb> {
  late Future<Uint8List?> _future;
  @override
  void initState() {
    super.initState();
    _future = PhotoStore(
      widget.repository,
    ).bytesFor(widget.photoId, thumbnail: true);
  }

  @override
  void didUpdateWidget(PhotoThumb old) {
    super.didUpdateWidget(old);
    if (old.photoId != widget.photoId) {
      _future = PhotoStore(
        widget.repository,
      ).bytesFor(widget.photoId, thumbnail: true);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: _future,
    builder: (context, snapshot) {
      final bytes = snapshot.data;
      if (bytes == null) return const SizedBox.shrink();
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.memory(
          bytes,
          width: widget.size,
          height: widget.size,
          cacheWidth: (widget.size * 3).round(),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      );
    },
  );
}
