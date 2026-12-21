import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'png_exporter.dart';

class PngExporterWeb implements PngExporter {
  static const _filename = 'natal-em-familia-photo-strip.png';

  web.Blob _blob(Uint8List bytes) =>
      web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: 'image/png'));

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
  Future<PngExportResult> export(Uint8List bytes) async {
    final file = web.File(
      [_blob(bytes)].toJS,
      _filename,
      web.FilePropertyBag(type: 'image/png'),
    );
    final data = web.ShareData(files: [file].toJS);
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
    if (_isIos) return PngExportResult.previewRequired;

    final blob = _blob(bytes);
    final url = web.URL.createObjectURL(blob);
    final link = web.HTMLAnchorElement()
      ..href = url
      ..download = _filename;
    web.document.body?.appendChild(link);
    link.click();
    link.remove();
    _releaseLater(url);
    return PngExportResult.downloadRequested;
  }

  @override
  void openImage(Uint8List bytes) {
    final url = web.URL.createObjectURL(_blob(bytes));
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
