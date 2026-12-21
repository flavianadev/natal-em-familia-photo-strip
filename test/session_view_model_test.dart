import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:photo_strip/features/export/data/png_exporter.dart';
import 'package:photo_strip/features/photo_session/data/photo_source.dart';
import 'package:photo_strip/features/photo_session/domain/photo.dart';
import 'package:photo_strip/features/photo_session/presentation/session_view_model.dart';
import 'package:photo_strip/features/photo_strip/domain/strip_composer.dart';
import 'package:photo_strip/features/photo_strip/domain/strip_decorator.dart';
import 'package:photo_strip/features/photo_strip/domain/strip_layout.dart';
import 'package:photo_strip/features/photo_strip/domain/strip_style.dart';

class FakeSource implements PhotoSourceService {
  List<Uint8List> result = [];

  @override
  Future<List<Uint8List>> pickGallery() async => result;
}

class FakeComposer implements StripComposer {
  @override
  Future<Uint8List> compose(List<Photo> photos, StripLayout layout) async =>
      Uint8List.fromList([9]);
}

class FakeExporter implements PngExporter {
  PngExportResult result = PngExportResult.downloadRequested;
  bool opened = false;

  @override
  Future<PngExportResult> export(Uint8List bytes) async => result;

  @override
  void openImage(Uint8List bytes) => opened = true;
}

class FakeDecorator implements StripDecorator {
  StripStyle? lastStyle;
  StripLayout? lastLayout;
  @override
  Future<Uint8List> decorate(
    Uint8List strip,
    StripLayout layout,
    StripStyle style,
  ) async {
    lastStyle = style;
    lastLayout = layout;
    return strip;
  }
}

void main() {
  late FakeSource source;
  late SessionViewModel model;
  late FakeDecorator decorator;

  List<Uint8List> photos() => [
    Uint8List.fromList([1]),
    Uint8List.fromList([2]),
    Uint8List.fromList([3]),
  ];

  setUp(() {
    source = FakeSource();
    decorator = FakeDecorator();
    model = SessionViewModel(
      photos: source,
      composer: FakeComposer(),
      decorator: decorator,
      exporter: FakeExporter(),
    );
  });

  tearDown(() => model.dispose());

  test('requires three photos before composing', () {
    model.acceptPhotos(photos().take(2).toList());
    expect(model.canCompose, isFalse);
    model.acceptPhotos(photos());
    expect(model.canCompose, isTrue);
  });

  test('gallery replaces the session only with three photos', () async {
    model.acceptPhotos(photos());
    source.result = [
      Uint8List.fromList([7]),
    ];
    await model.pickGallery();
    expect(model.photos.first!.bytes, [1]);
    source.result = photos().reversed.toList();
    await model.pickGallery();
    expect(model.photos.first!.bytes, [3]);
  });

  test('new photos clear a previously composed strip', () async {
    model.acceptPhotos(photos());
    await model.compose();
    expect(model.strip, isNotNull);
    model.acceptPhotos(photos());
    expect(model.strip, isNull);
  });

  test('reports export outcomes and offers an image fallback', () async {
    model.acceptPhotos(photos());
    await model.compose();
    await model.export();
    expect(model.exportMessage, contains('Download solicitado'));
    model.openImage();
    expect(model.exportMessage, contains('outra aba'));
    model.edit();
    expect(model.exportMessage, isNull);
  });

  test('recomposes with the selected Christmas layout', () async {
    model.acceptPhotos(photos());
    model.selectStyle(StripStyle.sky);
    await model.compose();
    expect(decorator.lastStyle, StripStyle.sky);
    expect(decorator.lastLayout!.length, 154);
    expect(model.strip, isNotNull);
    model.selectStyle(StripStyle.forest);
    expect(model.strip, isNull);
    await model.compose();
    expect(decorator.lastStyle, StripStyle.forest);
  });
}
