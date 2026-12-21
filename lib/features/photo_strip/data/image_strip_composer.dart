import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../photo_session/domain/photo.dart';
import '../domain/strip_composer.dart';
import '../domain/strip_layout.dart';

class ImageStripComposer implements StripComposer {
  @override
  Future<Uint8List> compose(List<Photo> photos, StripLayout layout) async {
    layout.validate();
    if (photos.length != 3) throw ArgumentError('São necessárias três fotos.');
    final scale = layout.pixelsPerMm;
    final size = layout.photoSize * scale;
    final canvas = img.Image(
      width: layout.paperWidth * scale,
      height: layout.length * scale,
    );
    img.fill(canvas, color: img.ColorRgb8(255, 255, 255));
    for (var i = 0; i < photos.length; i++) {
      final decoded = img.decodeImage(photos[i].bytes);
      if (decoded == null) throw const FormatException('Imagem inválida.');
      final oriented = img.bakeOrientation(decoded);
      final cropSize = oriented.width < oriented.height
          ? oriented.width
          : oriented.height;
      final crop = img.copyCrop(
        oriented,
        x: (oriented.width - cropSize) ~/ 2,
        y: (oriented.height - cropSize) ~/ 2,
        width: cropSize,
        height: cropSize,
      );
      final resized = img.copyResize(
        crop,
        width: size,
        height: size,
        interpolation: img.Interpolation.average,
      );
      img.compositeImage(
        canvas,
        resized,
        dstX: layout.side * scale,
        dstY:
            (layout.end + layout.header + i * (layout.photoSize + layout.gap)) *
            scale,
      );
    }
    return Uint8List.fromList(img.encodePng(canvas));
  }
}
