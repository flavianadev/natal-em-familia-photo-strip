import 'package:material_ui/material_ui.dart';

import '../data/photo_source.dart';
import '../domain/photo.dart';
import 'session_view_model.dart';

class SessionView extends StatelessWidget {
  const SessionView({super.key, required this.model});
  final SessionViewModel model;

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
                    'Escolha três fotos para montar uma faixa vertical.',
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
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 600 ? 3 : 1;
                        final width =
                            (constraints.maxWidth - (columns - 1) * 12) /
                            columns;
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (var i = 0; i < 3; i++)
                              SizedBox(
                                width: width,
                                child: PhotoSlot(
                                  index: i,
                                  photo: model.photos[i],
                                  busy: model.busy,
                                  onPick: (source) => model.pick(i, source),
                                ),
                              ),
                          ],
                        );
                      },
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

class PhotoSlot extends StatelessWidget {
  const PhotoSlot({
    super.key,
    required this.index,
    required this.photo,
    required this.busy,
    required this.onPick,
  });
  final int index;
  final Photo? photo;
  final bool busy;
  final ValueChanged<PhotoSource> onPick;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: photo == null
                  ? const Center(
                      child: Icon(Icons.add_a_photo_outlined, size: 36),
                    )
                  : Image.memory(
                      photo!.bytes,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const Center(child: Text('Imagem indisponível')),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Foto ${index + 1}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          PopupMenuButton<PhotoSource>(
            enabled: !busy,
            onSelected: onPick,
            itemBuilder: (_) => const [
              PopupMenuItem(value: PhotoSource.camera, child: Text('Câmera')),
              PopupMenuItem(value: PhotoSource.gallery, child: Text('Galeria')),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(photo == null ? 'Adicionar foto' : 'Trocar foto'),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
