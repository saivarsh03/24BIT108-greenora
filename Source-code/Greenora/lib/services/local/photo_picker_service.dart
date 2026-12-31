import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Cross-platform selected image payload (`bytes` works on Web & native).
class PickedPhoto {
  const PickedPhoto({
    required this.name,
    required this.bytes,
    this.path,
  });

  final String name;
  final Uint8List bytes;
  final String? path;
}

/// Abstraction over device photo selection for clean test overrides.
abstract class PhotoPickerService {
  Future<PickedPhoto?> pickFromGallery();

  Future<PickedPhoto?> pickFromCamera();
}

/// Default [PhotoPickerService] backed by `image_picker`.
class ImagePickerPhotoService implements PhotoPickerService {
  ImagePickerPhotoService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PickedPhoto?> _pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1440,
      imageQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return PickedPhoto(
      name: file.name,
      bytes: bytes,
      path: file.path,
    );
  }

  @override
  Future<PickedPhoto?> pickFromGallery() => _pick(ImageSource.gallery);

  @override
  Future<PickedPhoto?> pickFromCamera() => _pick(ImageSource.camera);
}

final photoPickerServiceProvider = Provider<PhotoPickerService>(
  (ref) => ImagePickerPhotoService(),
);
