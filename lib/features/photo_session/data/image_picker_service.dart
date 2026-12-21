import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'photo_source.dart';

class ImagePickerService implements PhotoSourceService {
  ImagePickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;

  @override
  Future<List<Uint8List>> pickGallery() async {
    final files = await _picker.pickMultiImage(
      limit: 3,
      maxWidth: 2000,
      maxHeight: 2000,
      requestFullMetadata: false,
    );
    if (files.length != 3) return [];
    return Future.wait(files.map((file) => file.readAsBytes()));
  }
}
