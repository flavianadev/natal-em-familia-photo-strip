import 'dart:typed_data';

enum PhotoSource { camera, gallery }

abstract interface class PhotoSourceService {
  Future<Uint8List?> pick(PhotoSource source);
}
