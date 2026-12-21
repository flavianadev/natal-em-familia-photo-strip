import 'dart:typed_data';

import 'strip_layout.dart';
import 'strip_style.dart';

abstract interface class StripDecorator {
  Future<Uint8List> decorate(
    Uint8List strip,
    StripLayout layout,
    StripStyle style,
  );
}
