import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/strip_decorator.dart';
import '../domain/strip_layout.dart';
import '../domain/strip_style.dart';
import 'strip_side_motifs.dart';

/// Renders the approved vector artwork and type directly into the export.
class CanvasStripDecorator implements StripDecorator {
  @override
  Future<Uint8List> decorate(
    Uint8List strip,
    StripLayout layout,
    StripStyle style,
  ) async {
    layout.validate();
    if (layout.paperWidth != 50 ||
        layout.side != 5 ||
        layout.gap != 3 ||
        layout.end != 3 ||
        layout.header != 13 ||
        layout.footer != 9) {
      throw ArgumentError('O layout não corresponde às molduras natalinas.');
    }
    final codec = await ui.instantiateImageCodec(strip);
    final ui.Image image;
    try {
      image = (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
    PictureInfo? header;
    PictureInfo? footer;
    try {
      final scale = layout.pixelsPerMm;
      final width = layout.paperWidth * scale;
      final height = layout.length * scale;
      if (image.width != width || image.height != height) {
        throw ArgumentError('Dimensões da faixa incompatíveis.');
      }
      header = await vg.loadPicture(SvgAssetLoader(style.headerAsset), null);
      footer = await vg.loadPicture(SvgAssetLoader(style.footerAsset), null);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..drawImage(image, Offset.zero, Paint());
      StripSideMotifs(
        style,
        layout: layout,
      ).paintOn(canvas, Size(width.toDouble(), height.toDouble()));
      // Artwork uses a 200-unit-wide coordinate system.
      final unit = width / 200;
      void artwork(PictureInfo art, double y) {
        canvas.save();
        canvas.translate(0, y);
        canvas.scale(unit);
        canvas.drawPicture(art.picture);
        canvas.restore();
      }

      void caption(
        String value,
        String font,
        FontWeight weight,
        double size,
        double baseline, {
        bool italic = false,
      }) {
        final text = TextPainter(
          text: TextSpan(
            text: value,
            style: TextStyle(
              fontFamily: font,
              fontWeight: weight,
              fontStyle: italic ? FontStyle.italic : FontStyle.normal,
              fontSize: size * unit,
              color: const Color(0xff171717),
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          textScaler: TextScaler.noScaling,
        )..layout();
        final maxWidth = (italic ? 112 : 184) * unit;
        final fit = text.width > maxWidth ? maxWidth / text.width : 1.0;
        canvas.save();
        canvas.translate(width / 2, baseline * unit);
        canvas.scale(fit);
        final ascent = text.computeDistanceToActualBaseline(
          TextBaseline.alphabetic,
        );
        text.paint(canvas, Offset(-text.width / 2, -ascent));
        canvas.restore();
        text.dispose();
      }

      artwork(header, 0);
      artwork(footer, 568 * unit);
      caption(
        style.caption,
        style.font,
        style.bold ? FontWeight.w700 : FontWeight.w400,
        style.caption.length > 13 ? 15 : 18,
        55,
      );
      caption(
        style.footer,
        'BerkshireSwash',
        FontWeight.w400,
        11,
        597,
        italic: true,
      );
      final picture = recorder.endRecording();
      try {
        final result = await picture.toImage(width, height);
        try {
          final data = await result.toByteData(format: ui.ImageByteFormat.png);
          if (data == null) throw StateError('Falha ao gerar PNG.');
          return data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
        } finally {
          result.dispose();
        }
      } finally {
        picture.dispose();
      }
    } finally {
      image.dispose();
      header?.picture.dispose();
      footer?.picture.dispose();
    }
  }
}
