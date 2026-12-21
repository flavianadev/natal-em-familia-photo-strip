import 'package:flutter/foundation.dart';

import '../../export/data/png_exporter.dart';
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
  bool _disposed = false;
  StripStyle _style = StripStyle.holly;

  List<Photo?> get photos => List.unmodifiable(_photos);
  Uint8List? get strip => _strip;
  String? get error => _error;
  String? get exportMessage => _exportMessage;
  bool get busy => _busy;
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

  void acceptPhotos(List<Uint8List> photos) {
    if (_busy || photos.length != 3 || photos.any((bytes) => bytes.isEmpty)) {
      return;
    }
    for (var i = 0; i < 3; i++) {
      _photos[i] = Photo(photos[i]);
    }
    _strip = null;
    _error = null;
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

  Future<void> export() async {
    if (_strip == null || _busy) return;
    _busy = true;
    _error = null;
    _exportMessage = null;
    _notify();
    try {
      final result = await _exporter.export(_strip!);
      _exportMessage = switch (result) {
        PngExportResult.shared => 'Compartilhamento encerrado. Se escolheu Salvar Imagem, confira o app Fotos.',
        PngExportResult.downloadRequested =>
          'Download solicitado. Confira os downloads do navegador.',
        PngExportResult.cancelled => 'Compartilhamento cancelado.',
        PngExportResult.previewRequired => 'Abra a imagem abaixo e mantenha o dedo sobre ela para salvar em Fotos.',
      };
    } catch (_) {
      _error = 'Não foi possível salvar a imagem. Tente abrir a imagem abaixo.';
    } finally {
      _busy = false;
      _notify();
    }
  }

  void openImage() {
    if (_strip == null || _busy) return;
    try {
      _exporter.openImage(_strip!);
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
    _notify();
  }

  void reset() {
    if (_busy) return;
    _photos.fillRange(0, 3, null);
    _strip = null;
    _error = null;
    _exportMessage = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
