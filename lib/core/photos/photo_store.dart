import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/log_repository.dart';
import '../models/stored_photo.dart';

/// The photo-storage foundation (v17): where attached photos live.
///
/// Design (senior-developer call, recorded in PENDING-CHANGES):
/// - Bytes are files in `<app documents>/photos/`; the encrypted
///   store holds only the [StoredPhoto] metadata row. Log entries
///   reference photos by id, so the store stays lean and the backup
///   format can record photo sizes before moving any bytes.
/// - Every photo is downscaled on save to a 1600 px long edge and
///   re-encoded as JPEG (quality 82): big enough that a pill-bottle
///   label or a cuff display stays legible, small enough that a year
///   of attachments does not become a storage problem. A 320 px
///   thumbnail is generated once, at save time, and cached beside
///   the original; lists never decode the full image.
/// - Everything is best-effort by contract: any file or platform
///   failure returns null / does nothing instead of throwing into a
///   logging flow. A photo is evidence attached to a record; losing
///   the photo must never lose the record.
///
/// The root-directory provider is injectable so tests can point the
/// store at a temp directory instead of the platform folders.
class PhotoStore {
  PhotoStore(
    this._repository, {
    Future<Directory> Function()? photosDir,
  }) : _photosDir = photosDir ?? _defaultPhotosDir;

  final LogRepository _repository;
  final Future<Directory> Function() _photosDir;
  final Random _random = Random.secure();

  /// Long edge cap for stored photos, px.
  static const int maxLongEdge = 1600;

  /// Long edge for cached thumbnails, px.
  static const int thumbLongEdge = 320;

  static Future<Directory> _defaultPhotosDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'photos'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  String _newId() =>
      'ph${DateTime.now().toUtc().microsecondsSinceEpoch}-'
      '${_random.nextInt(1 << 32)}';

  /// Downscales (when needed) and stores [bytes] as a new photo,
  /// returning its metadata, or null when the platform folders are
  /// unavailable (tests without platform channels land here too).
  Future<StoredPhoto?> savePhoto(Uint8List bytes, {DateTime? at}) async {
    try {
      final dir = await _photosDir();
      if (!await dir.exists()) await dir.create(recursive: true);
      final id = _newId();
      final encoded = _encodeDownscaled(bytes);
      final file = File(p.join(dir.path, '$id.jpg'));
      await file.writeAsBytes(encoded, flush: true);
      final thumb = _encodeThumbnail(encoded);
      if (thumb != null) {
        await File(p.join(dir.path, '${id}_thumb.jpg'))
            .writeAsBytes(thumb, flush: true);
      }
      final photo = StoredPhoto(
        id: id,
        fileName: '$id.jpg',
        byteSize: encoded.length,
        createdAt: at ?? DateTime.now(),
      );
      await _repository.addPhotoRow(photo);
      return photo;
    } catch (_) {
      return null;
    }
  }

  /// The stored image file for [photoId], or null when the metadata
  /// or the file is gone (an old backup can restore one without the
  /// other; callers render "no photo" then).
  Future<File?> fileFor(String photoId, {bool thumbnail = false}) async {
    try {
      final meta = await _repository.photoRow(photoId);
      if (meta == null) return null;
      final dir = await _photosDir();
      final file = File(
        p.join(dir.path, thumbnail ? meta.thumbFileName : meta.fileName),
      );
      return await file.exists() ? file : null;
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List?> bytesFor(String photoId) async {
    final file = await fileFor(photoId);
    if (file == null) return null;
    try {
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  /// Deletes the files and the metadata row. Missing pieces are fine.
  Future<void> deletePhoto(String photoId) async {
    try {
      final meta = await _repository.photoRow(photoId);
      final dir = await _photosDir();
      if (meta != null) {
        for (final name in [meta.fileName, meta.thumbFileName]) {
          final file = File(p.join(dir.path, name));
          if (await file.exists()) await file.delete();
        }
      }
    } catch (_) {
      // Files are best-effort; the row delete below is the record.
    }
    await _repository.deletePhotoRow(photoId);
  }

  /// Writes [bytes] back as the file for an existing (restored)
  /// metadata row, regenerating the thumbnail. Used by backup
  /// restore; the bytes are stored as given (they were downscaled
  /// when first saved).
  Future<void> restoreFile(StoredPhoto meta, Uint8List bytes) async {
    try {
      final dir = await _photosDir();
      if (!await dir.exists()) await dir.create(recursive: true);
      await File(p.join(dir.path, meta.fileName))
          .writeAsBytes(bytes, flush: true);
      final thumb = _encodeThumbnail(bytes);
      if (thumb != null) {
        await File(p.join(dir.path, meta.thumbFileName))
            .writeAsBytes(thumb, flush: true);
      }
    } catch (_) {
      // A photo that fails to restore leaves a dangling reference,
      // which every reader treats as "no photo". The record stands.
    }
  }

  /// Total stored bytes across all photos (backup size warnings).
  Future<int> totalBytes() async {
    final rows = await _repository.photoRows();
    return rows.fold<int>(0, (sum, r) => sum + r.byteSize);
  }

  /// JPEG-encodes [bytes] with the long edge capped at
  /// [maxLongEdge]. Undecodable input is stored as given (the file
  /// is evidence; a format the decoder dislikes may still open in a
  /// viewer later).
  Uint8List _encodeDownscaled(Uint8List bytes) {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return bytes;
      var image = decoded;
      final longEdge = max(image.width, image.height);
      if (longEdge > maxLongEdge) {
        image = image.width >= image.height
            ? img.copyResize(image, width: maxLongEdge)
            : img.copyResize(image, height: maxLongEdge);
      }
      return img.encodeJpg(image, quality: 82);
    } catch (_) {
      return bytes;
    }
  }

  Uint8List? _encodeThumbnail(Uint8List jpegBytes) {
    try {
      final decoded = img.decodeImage(jpegBytes);
      if (decoded == null) return null;
      final thumb = decoded.width >= decoded.height
          ? img.copyResize(decoded, width: thumbLongEdge)
          : img.copyResize(decoded, height: thumbLongEdge);
      return img.encodeJpg(thumb, quality: 70);
    } catch (_) {
      return null;
    }
  }
}
