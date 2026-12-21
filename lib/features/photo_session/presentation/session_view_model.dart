import 'package:flutter/foundation.dart';

import '../../export/data/png_exporter.dart';
import '../../export/data/export_image.dart';
import '../../photo_strip/domain/strip_composer.dart';
import '../../photo_strip/domain/strip_decorator.dart';
import '../../photo_strip/domain/strip_layout.dart';
import '../../photo_strip/domain/strip_style.dart';
import '../data/photo_source.dart';
import '../domain/photo.dart';

class SessionViewModel extends ChangeNotifier {
  SessionViewModel({
    required PhotoSourceService photos,
    required this._composer,
    required this._decorator,
    required this._exporter,
  }) : _source = photos;

  final PhotoSourceService _source;
  final StripComposer _composer;
  final StripDecorator _decorator;
  final PngExporter _exporter;
  final _photos = List<Photo?>.filled(3, null);
  Uint8List? _strip;
  String? _error;
  String? _exportMessage;
  bool _busy = false;
  bool _choosingStyle = false;
  bool _disposed = false;
  StripStyle _style = StripStyle.holly;

  List<Photo?> get photos => List.unmodifiable(_photos);
  Uint8List? get strip => _strip;
  String? get error => _error;
  String? get exportMessage => _exportMessage;
  bool get busy => _busy;
  bool get choosingStyle => _choosingStyle;
  StripStyle get style => _style;
  bool get canCompose => _photos.every((photo) => photo != null) && !_busy;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void selectStyle(StripStyle style) {
    if (_busy || style == _style) return;
    _style = style;
    _strip = null;
    _error = null;
    _notify();
  }

  void chooseStyle() {
    if (!canCompose) return;
    _choosingStyle = true;
    _notify();
  }

  void backToPhotos() {
    if (_busy) return;
    _choosingStyle = false;
    _strip = null;
    _error = null;
    _exportMessage = null;
    _notify();
  }

  void acceptPhotos(List<Uint8List> photos) {
    if (_busy || photos.length != 3 || photos.any((bytes) => bytes.isEmpty)) {
      return;
    }
    for (var i = 0; i < 3; i++) {
      _photos[i] = Photo(photos[i]);
    }
    _strip = null;
    _error = null;
    _choosingStyle = true;
    _notify();
  }

  Future<void> pickGallery() async {
    if (_busy) return;
    _busy = true;
    _error = null;
    _notify();
    try {
      final photos = await _source.pickGallery();
      if (_disposed) return;
      if (photos.length == 3 && photos.every((bytes) => bytes.isNotEmpty)) {
        for (var i = 0; i < 3; i++) {
          _photos[i] = Photo(photos[i]);
        }
        _strip = null;
        _choosingStyle = true;
      } else if (photos.isEmpty) {
        _error = 'Selecione três fotos para continuar.';
      }
    } catch (_) {
      _error = 'Não foi possível abrir as fotos. Tente novamente.';
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> compose() async {
    if (!canCompose) return;
    _busy = true;
    _error = null;
    _notify();
    try {
      const layout = StripLayout(header: 13, footer: 9);
      final result = await _composer.compose(_photos.cast<Photo>(), layout);
      final decorated = await _decorator.decorate(result, layout, _style);
      if (!_disposed) _strip = decorated;
    } catch (_) {
      _error = 'Não foi possível montar a faixa. Confira as fotos.';
    } finally {
      _busy = false;
      _notify();
    }
  }

  ExportImage get _stripImage =>
      ExportImage(_strip!, 'natal-em-familia-photo-strip.png', 'image/png');

  ExportImage _photoImage(int index) =>
      ExportImage.photo(_photos[index]!.bytes, index);

  Future<void> export({bool includePhotos = false, int? photoIndex}) async {
    if (_strip == null || _busy) return;
    _busy = true;
    _error = null;
    _exportMessage = null;
    _notify();
    try {
      final images = photoIndex != null
          ? [_photoImage(photoIndex)]
          : [
              _stripImage,
              if (includePhotos)
                for (var i = 0; i < 3; i++) _photoImage(i),
            ];
      final result = await _exporter.export(images);
      _exportMessage = switch (result) {
        PngExportResult.shared => 'No menu do iPhone, escolha Salvar Imagem ou Salvar Imagens. Confira depois no app Fotos.',
        PngExportResult.downloadRequested =>
          'Download solicitado. Confira os downloads do navegador.',
        PngExportResult.cancelled => 'Compartilhamento cancelado.',
        PngExportResult.previewRequired => 'O navegador não abriu o compartilhamento. Use as opções individuais abaixo para abrir e salvar cada imagem.',
      };
    } catch (_) {
      _error = 'Não foi possível salvar a imagem. Tente abrir a imagem abaixo.';
    } finally {
      _busy = false;
      _notify();
    }
  }

  void openImage([int? photoIndex]) {
    if (_strip == null || _busy) return;
    try {
      _exporter.openImage(
        photoIndex == null ? _stripImage : _photoImage(photoIndex),
      );
      _exportMessage = 'Imagem solicitada em outra aba. No iPhone, toque e segure a imagem para salvar em Fotos.';
      _error = null;
    } catch (_) {
      _error = 'Não foi possível abrir a imagem. Tente novamente no Safari.';
    }
    _notify();
  }

  void edit() {
    if (_busy) return;
    _strip = null;
    _error = null;
    _exportMessage = null;
    _choosingStyle = false;
    _notify();
  }

  void reset() {
    if (_busy) return;
    _photos.fillRange(0, 3, null);
    _strip = null;
    _error = null;
    _exportMessage = null;
    _choosingStyle = false;
    _style = StripStyle.holly;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
