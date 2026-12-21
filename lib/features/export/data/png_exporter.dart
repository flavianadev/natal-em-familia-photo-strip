import 'dart:typed_data';

abstract interface class PngExporter {
  Future<PngExportResult> export(Uint8List bytes);

  void openImage(Uint8List bytes);
}

enum PngExportResult { shared, downloadRequested, cancelled, previewRequired }
