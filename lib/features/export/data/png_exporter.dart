import 'dart:typed_data';

abstract interface class PngExporter {
  Future<void> export(Uint8List bytes);
}
