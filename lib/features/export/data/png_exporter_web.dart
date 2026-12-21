import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'png_exporter.dart';

class PngExporterWeb implements PngExporter {
  @override
  Future<void> export(Uint8List bytes) async {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'image/png'),
    );
    final url = web.URL.createObjectURL(blob);
    final link = web.HTMLAnchorElement()
      ..href = url
      ..download = 'photo-strip.png';
    web.document.body?.appendChild(link);
    link.click();
    link.remove();
    // Keep the object URL alive briefly while the browser starts the download.
    Future<void>.delayed(
      const Duration(seconds: 10),
      () => web.URL.revokeObjectURL(url),
    );
  }
}
