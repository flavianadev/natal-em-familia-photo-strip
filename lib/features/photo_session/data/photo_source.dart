import 'dart:typed_data';

abstract interface class PhotoSourceService {
  Future<List<Uint8List>> pickGallery();
}
