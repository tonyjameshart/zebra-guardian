import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_language.dart';
import '../../theme.dart';

/// Camera capture foundation (v17 change set 2): the one place the
/// app asks for a photo, shared by every capture surface (universal
/// import, dose by bottle, cuff vitals, photo attach). Backed by
/// image_picker, which carries the platform permission strings
/// (Android needs no runtime permission for the camera intent it
/// uses; iOS carries NSCameraUsageDescription / photo-library text
/// in Info.plist, localized in the app's .lproj folders).
///
/// Returns the picked image's bytes and file extension, or null when
/// the user cancels or the platform cannot provide an image: every
/// caller treats null as "no photo", never as an error worth
/// blocking the flow over.
class CapturedPhoto {
  const CapturedPhoto({required this.bytes, required this.extension});

  final Uint8List bytes;

  /// Lowercase file extension without the dot ('jpg', 'png').
  final String extension;
}

final ImagePicker _picker = ImagePicker();

Future<CapturedPhoto?> _pick(ImageSource source) async {
  try {
    final file = await _picker.pickImage(
      source: source,
      // Captures are evidence photos and label shots; the store
      // downscales on save anyway, so no picker-side cap is needed.
      imageQuality: 100,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final dot = file.name.lastIndexOf('.');
    final extension =
        dot >= 0 ? file.name.substring(dot + 1).toLowerCase() : 'jpg';
    return CapturedPhoto(bytes: bytes, extension: extension);
  } catch (_) {
    return null;
  }
}

/// Opens the camera for one photo.
Future<CapturedPhoto?> takePhoto() => _pick(ImageSource.camera);

/// Opens the photo gallery for one existing photo.
Future<CapturedPhoto?> chooseFromGallery() => _pick(ImageSource.gallery);

/// The standard "where from" sheet every capture surface uses:
/// camera or gallery, in the app language. Returns null when the
/// user backs out of either step.
Future<CapturedPhoto?> showPhotoSourceSheet(
  BuildContext context,
  AppStrings s,
) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(s.takePhotoAction),
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(s.chooseFromGalleryAction),
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;
  return _pick(source);
}

/// The opening view of the photo import pages (medications, pantry,
/// recipe): an explanation, then a spinner while a photo is being
/// read, or the take-photo / choose-photo buttons, then any error.
/// The three pages share the layout; only the body text and the
/// choose-photo label differ. (The receipt page looks similar but is
/// centered with its own spacing, so it keeps its own view.)
class PhotoImportStartView extends StatelessWidget {
  const PhotoImportStartView({
    super.key,
    required this.body,
    required this.busy,
    required this.error,
    required this.chooseLabel,
    required this.onTakePhoto,
    required this.onChoosePhoto,
  });

  final String body;
  final bool busy;
  final String? error;
  final String chooseLabel;
  final VoidCallback onTakePhoto;
  final VoidCallback onChoosePhoto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(body),
          const SizedBox(height: AppSpacing.lg),
          if (busy)
            const Center(child: CircularProgressIndicator())
          else ...[
            FilledButton.icon(
              onPressed: onTakePhoto,
              icon: const Icon(Icons.photo_camera),
              label: Text(context.strings.takePhotoAction),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: onChoosePhoto,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(chooseLabel),
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
