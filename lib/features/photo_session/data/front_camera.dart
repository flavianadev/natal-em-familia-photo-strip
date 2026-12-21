import 'package:camera/camera.dart';

/// Never silently substitute a rear camera for a requested selfie.
CameraDescription? selectFrontCamera(Iterable<CameraDescription> cameras) {
  for (final camera in cameras) {
    if (camera.lensDirection == CameraLensDirection.front) return camera;
  }
  return null;
}

/// Wait for a previous dialog to release its camera before opening another.
abstract final class CameraRelease {
  static Future<void> _pending = Future<void>.value();

  static Future<void> wait() => _pending;

  static Future<void> release(CameraController controller) {
    final release = _pending.then((_) async {
      try {
        await controller.dispose();
      } catch (_) {
        // A partially initialized camera may already have been closed.
      }
    });
    _pending = release;
    return release;
  }
}
