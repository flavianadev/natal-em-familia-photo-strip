import 'package:material_ui/material_ui.dart';

import '../features/photo_session/data/image_picker_service.dart';
import '../features/photo_session/presentation/session_view.dart';
import '../features/photo_session/presentation/session_view_model.dart';
import '../features/photo_strip/data/image_strip_composer.dart';
import '../features/photo_strip/data/canvas_strip_decorator.dart';
import '../features/export/data/png_exporter_web.dart';

class PhotoStripApp extends StatefulWidget {
  const PhotoStripApp({super.key});
  @override
  State<PhotoStripApp> createState() => _PhotoStripAppState();
}

class _PhotoStripAppState extends State<PhotoStripApp> {
  late final SessionViewModel model = SessionViewModel(
    photos: ImagePickerService(),
    composer: ImageStripComposer(),
    decorator: CanvasStripDecorator(),
    exporter: PngExporterWeb(),
  );

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Natal em Família Photo Strip',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff23634f),
        primary: const Color(0xff23634f),
        secondary: const Color(0xffa54d40),
        tertiary: const Color(0xff98612b),
        surface: const Color(0xfffffbf4),
      ),
      scaffoldBackgroundColor: const Color(0xfff7f2e9),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          minimumSize: const Size(0, 52),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          minimumSize: const Size(0, 52),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      useMaterial3: true,
    ),
    home: SessionView(model: model),
  );
}
