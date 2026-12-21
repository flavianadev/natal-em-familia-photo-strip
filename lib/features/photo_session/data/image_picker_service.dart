import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'photo_source.dart';

class ImagePickerService implements PhotoSourceService {
  ImagePickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 2000,
      maxHeight: 2000,
    );
    return file?.readAsBytes();
  }
}
