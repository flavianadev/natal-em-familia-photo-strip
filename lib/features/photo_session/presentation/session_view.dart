import 'package:material_ui/material_ui.dart';

import '../domain/photo.dart';
import 'camera_dialog.dart';
import 'session_view_model.dart';

class SessionView extends StatelessWidget {
  const SessionView({super.key, required this.model});
  final SessionViewModel model;

  Future<void> _camera(BuildContext context) async {
    final photos = await showCameraDialog(context);
    if (photos != null) model.acceptPhotos(photos);
  }

  Future<void> _gallery(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Abrir da galeria'),
        content: const Text(
          'Escolha três fotos no seletor do navegador. Você decide quais arquivos compartilhar com esta página.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              model.pickGallery();
            },
            child: const Text('Escolher três fotos'),
          ),
        ],
      ),
    );
  }

  Future<void> _reset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Iniciar nova sessão?'),
        content: const Text('As fotos desta sessão serão descartadas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (confirmed == true) model.reset();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NATAL EM FAMÍLIA · PHOTO STRIP',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Sua faixa de fotos',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tire três fotos seguidas ou escolha três imagens da galeria.',
                  ),
                  const SizedBox(height: 24),
                  if (model.busy) const LinearProgressIndicator(),
                  if (model.error case final error?)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (model.strip case final strip?) ...[
                    Center(
                      child: Container(
                        color: const Color(0xffe5dfd6),
                        padding: const EdgeInsets.all(20),
                        child: Image.memory(
                          strip,
                          height: 440,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: model.busy ? null : model.export,
                          icon: const Icon(Icons.download),
                          label: const Text('Baixar PNG'),
                        ),
                        OutlinedButton(
                          onPressed: model.busy ? null : model.edit,
                          child: const Text('Editar fotos'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Abra o PNG no aplicativo da impressora para imprimir.',
                    ),
                  ] else ...[
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: model.busy ? null : () => _camera(context),
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: const Text('Tirar fotos'),
                        ),
                        OutlinedButton.icon(
                          onPressed: model.busy
                              ? null
                              : () => _gallery(context),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Abrir da galeria'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: PhotoPreview(
                                index: i,
                                photo: model.photos[i],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: model.canCompose ? model.compose : null,
                      icon: const Icon(Icons.view_agenda_outlined),
                      label: const Text('Montar faixa'),
                    ),
                  ],
                  if (model.photos.any((photo) => photo != null)) ...[
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: model.busy ? null : () => _reset(context),
                      child: const Text('Nova sessão'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class PhotoPreview extends StatelessWidget {
  const PhotoPreview({super.key, required this.index, required this.photo});
  final int index;
  final Photo? photo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AspectRatio(
        aspectRatio: 1,
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: photo == null
              ? const Center(child: Icon(Icons.add_a_photo_outlined))
              : Image.memory(
                  photo!.bytes,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Center(child: Text('Imagem indisponível')),
                ),
        ),
      ),
      const SizedBox(height: 4),
      Text('Foto ${index + 1}', textAlign: TextAlign.center),
    ],
  );
}
