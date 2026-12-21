import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'png_exporter.dart';
import 'export_image.dart';

class PngExporterWeb implements PngExporter {
  web.Blob _blob(ExportImage image) => web.Blob(
    [image.bytes.toJS].toJS,
    web.BlobPropertyBag(type: image.mimeType),
  );

  bool get _isIos {
    final navigator = web.window.navigator;
    final agent = navigator.userAgent;
    return agent.contains('iPhone') ||
        agent.contains('iPad') ||
        agent.contains('iPod') ||
        (agent.contains('Macintosh') && navigator.maxTouchPoints > 1);
  }

  void _releaseLater(String url) {
    Timer(const Duration(minutes: 5), () => web.URL.revokeObjectURL(url));
  }

  @override
  Future<PngExportResult> export(List<ExportImage> images) async {
    if (images.isEmpty) throw ArgumentError('Nenhuma imagem para salvar.');
    final files = [
      for (final image in images)
        web.File(
          [_blob(image)].toJS,
          image.filename,
          web.FilePropertyBag(type: image.mimeType),
        ),
    ];
    final data = web.ShareData(files: files.toJS);
    var canShareFile = false;
    try {
      canShareFile = web.window.navigator.canShare(data);
    } catch (_) {
      // Some browsers do not expose the Web Share API.
    }
    if (canShareFile) {
      try {
        // Call share before the first await to preserve the user activation.
        await web.window.navigator.share(data).toDart;
        return PngExportResult.shared;
      } catch (error) {
        if (error.toString().contains('AbortError')) {
          return PngExportResult.cancelled;
        }
        return PngExportResult.previewRequired;
      }
    }
    if (_isIos || images.length > 1) return PngExportResult.previewRequired;

    final image = images.single;
    final blob = _blob(image);
    final url = web.URL.createObjectURL(blob);
    final link = web.HTMLAnchorElement()
      ..href = url
      ..download = image.filename;
    web.document.body?.appendChild(link);
    link.click();
    link.remove();
    _releaseLater(url);
    return PngExportResult.downloadRequested;
  }

  @override
  void openImage(ExportImage image) {
    final url = web.URL.createObjectURL(_blob(image));
    final link = web.HTMLAnchorElement()
      ..href = url
      ..target = '_blank'
      ..rel = 'noopener';
    web.document.body?.appendChild(link);
    link.click();
    link.remove();
    _releaseLater(url);
  }
}
