import 'export_image.dart';

abstract interface class PngExporter {
  Future<PngExportResult> export(List<ExportImage> images);

  void openImage(ExportImage image);
}

enum PngExportResult { shared, downloadRequested, cancelled, previewRequired }
