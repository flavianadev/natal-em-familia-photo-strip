import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../data/front_camera.dart';
import '../data/page_hide_listener.dart';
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
  int _cameraAttempt = 0;
  String? _error;
  late final void Function() _removePageListener;

  @override
  void initState() {
    super.initState();
    _removePageListener = listenForPageHide(() {
      unawaited(_closeCamera());
      if (mounted) setState(() {});
    });
  }

  Future<void> _start() async {
    if (_loading) return;
    final attempt = ++_cameraAttempt;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await CameraRelease.wait();
      if (!mounted || attempt != _cameraAttempt || _controller != null) return;
      final cameras = await availableCameras();
      if (!mounted || attempt != _cameraAttempt) return;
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
      await _closeCamera();
    } catch (_) {
      if (mounted) {
        setState(() => _error = cameraErrorMessage('unknown'));
      }
      await _closeCamera();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _closeCamera() async {
    _cameraAttempt++;
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      await CameraRelease.release(controller);
    }
  }

  Future<void> _cancel() async {
    setState(() => _taking = true);
    await _closeCamera();
    if (mounted) Navigator.of(context).pop();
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
      // Keep the original for saving. The print composer uses the centered square.
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      _photos.add(bytes);
      if (_photos.length == 3) {
        await _closeCamera();
        if (mounted) {
          Navigator.of(context).pop<List<Uint8List>>(List.of(_photos));
        }
        return;
      }
      setState(() {});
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
    _removePageListener();
    unawaited(_closeCamera());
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
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CameraPreview(_controller!),
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xfff4cd8d),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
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
          onPressed: _taking || _loading ? null : _cancel,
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
