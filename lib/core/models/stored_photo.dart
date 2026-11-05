/// Metadata for one stored photo (schema v9): the record half of the
/// photo-storage foundation. The image bytes live as a file in the
/// app's documents folder (see PhotoStore); this is what log entries
/// reference, what the backup format records, and what restore uses
/// to write files back.
class StoredPhoto {
  const StoredPhoto({
    required this.id,
    required this.fileName,
    required this.byteSize,
    required this.createdAt,
  });

  final String id;

  /// File name inside the photos folder (the photo's id with a .jpg
  /// extension). The cached thumbnail appends _thumb before the
  /// extension.
  final String fileName;

  /// Byte size of the stored (downscaled) image file.
  final int byteSize;

  final DateTime createdAt;

  /// The thumbnail's file name, derived from [fileName].
  String get thumbFileName {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0) return '${fileName}_thumb';
    return '${fileName.substring(0, dot)}_thumb${fileName.substring(dot)}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fileName': fileName,
        'byteSize': byteSize,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  factory StoredPhoto.fromJson(Map<String, dynamic> json) => StoredPhoto(
        id: json['id'] as String,
        fileName: json['fileName'] as String,
        byteSize: (json['byteSize'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
