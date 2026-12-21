import 'package:flutter/foundation.dart';

import '../../export/data/png_exporter.dart';
import '../../photo_strip/domain/strip_composer.dart';
import '../../photo_strip/domain/strip_layout.dart';
import '../data/photo_source.dart';
import '../domain/photo.dart';

class SessionViewModel extends ChangeNotifier {
  SessionViewModel({
    required PhotoSourceService photos,
    required this._composer,
    required this._exporter,
  }) : _source = photos;

  final PhotoSourceService _source;
  final StripComposer _composer;
  final PngExporter _exporter;
  final _photos = List<Photo?>.filled(3, null);
  Uint8List? _strip;
  String? _error;
  bool _busy = false;
  bool _disposed = false;

  List<Photo?> get photos => List.unmodifiable(_photos);
  Uint8List? get strip => _strip;
  String? get error => _error;
  bool get busy => _busy;
  bool get canCompose => _photos.every((photo) => photo != null) && !_busy;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> pick(int index, PhotoSource source) async {
    if (_busy || index < 0 || index >= 3) return;
    _busy = true;
    _error = null;
    _notify();
    try {
      final bytes = await _source.pick(source);
      if (bytes != null && !_disposed) {
        _photos[index] = Photo(bytes);
        _strip = null;
      }
    } catch (_) {
      _error = 'Não foi possível abrir a foto. Tente novamente.';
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
      final result = await _composer.compose(
        _photos.cast<Photo>(),
        const StripLayout(),
      );
      if (!_disposed) _strip = result;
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
    _notify();
    try {
      await _exporter.export(_strip!);
    } catch (_) {
      _error = 'Não foi possível baixar a imagem.';
    } finally {
      _busy = false;
      _notify();
    }
  }

  void edit() {
    if (_busy) return;
    _strip = null;
    _error = null;
    _notify();
  }

  void reset() {
    if (_busy) return;
    _photos.fillRange(0, 3, null);
    _strip = null;
    _error = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
