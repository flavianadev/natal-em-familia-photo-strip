import 'package:material_ui/material_ui.dart';

import '../features/photo_session/data/image_picker_service.dart';
import '../features/photo_session/presentation/session_view.dart';
import '../features/photo_session/presentation/session_view_model.dart';
import '../features/photo_strip/data/image_strip_composer.dart';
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
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff79563b)),
      useMaterial3: true,
    ),
    home: SessionView(model: model),
  );
}
