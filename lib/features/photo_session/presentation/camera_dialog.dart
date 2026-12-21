import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../data/front_camera.dart';
import 'camera_error.dart';

class CameraDialog extends StatefulWidget {
  const CameraDialog({super.key});

  @override
  State<CameraDialog> createState() => _CameraDialogState();
}

class _CameraDialogState extends State<CameraDialog> {
  CameraController? _controller;
  final List<Uint8List> _photos = [];
  bool _loading = false;
  bool _taking = false;
  String? _error;

  Future<void> _start() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cameras = await availableCameras();
      if (!mounted) return;
      if (cameras.isEmpty) {
        setState(() => _error = cameraErrorMessage('notFound'));
        return;
      }
      final camera = selectFrontCamera(cameras);
      if (camera == null) {
        setState(
          () => _error = 'Não foi possível identificar a câmera frontal neste navegador. Verifique a permissão ou escolha fotos da galeria.',
        );
        return;
      }
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      _controller = controller;
      await controller.initialize();
      if (mounted) setState(() {});
    } on CameraException catch (error) {
      if (mounted) {
        setState(() => _error = cameraErrorMessage(error.code));
      }
      await _releaseFailedController();
    } catch (_) {
      if (mounted) {
        setState(() => _error = cameraErrorMessage('unknown'));
      }
      await _releaseFailedController();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _releaseFailedController() async {
    if (!mounted) return;
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      try {
        await controller.dispose();
      } catch (_) {
        // Initialization may have failed before a platform camera existed.
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _taking ||
        _photos.length >= 3) {
      return;
    }
    setState(() {
      _taking = true;
      _error = null;
    });
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => _photos.add(bytes));
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Não foi possível tirar a foto. Tente novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _taking = false);
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    if (controller != null) unawaited(controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _controller?.value.isInitialized == true;
    return AlertDialog(
      scrollable: true,
      title: Text('Tirar fotos · ${_photos.length} de 3'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ready)
              AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: ClipRect(child: CameraPreview(_controller!)),
              )
            else
              const Text(
                'Permita o acesso à câmera frontal quando o navegador solicitar. O microfone não será usado.',
              ),
            if (ready && _photos.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final photo in _photos)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Image.memory(photo, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            if (_loading || _taking) const LinearProgressIndicator(),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _taking ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        if (!ready)
          FilledButton(
            onPressed: _loading ? null : _start,
            child: const Text('Permitir e abrir câmera'),
          )
        else ...[
          if (_photos.isNotEmpty)
            TextButton(
              onPressed: _taking
                  ? null
                  : () => setState(() => _photos.removeLast()),
              child: const Text('Refazer última'),
            ),
          if (_photos.length < 3)
            FilledButton(
              onPressed: _taking ? null : _capture,
              child: const Text('Tirar foto'),
            )
          else
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop<List<Uint8List>>(_photos),
              child: const Text('Usar estas fotos'),
            ),
        ],
      ],
    );
  }
}

Future<List<Uint8List>?> showCameraDialog(BuildContext context) =>
    showDialog<List<Uint8List>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const CameraDialog(),
    );
