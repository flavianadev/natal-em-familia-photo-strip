import 'dart:typed_data';

import '../../photo_session/domain/photo.dart';
import 'strip_layout.dart';

abstract interface class StripComposer {
  Future<Uint8List> compose(List<Photo> photos, StripLayout layout);
}
