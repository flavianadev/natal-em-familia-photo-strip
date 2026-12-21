import 'package:material_ui/material_ui.dart';

import '../domain/photo.dart';
import 'camera_dialog.dart';
import 'session_view_model.dart';
import 'session_header.dart';
import 'strip_style_picker.dart';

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
        title: const Text('Limpar tudo?'),
        content: const Text(
          'As fotos e a faixa desta sessão serão descartadas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpar tudo'),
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
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: SingleChildScrollView(
              key: ValueKey(
                model.strip != null
                    ? 'result'
                    : model.choosingStyle ? 'style' : 'photos',
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SessionHeader(),
                  const SizedBox(height: 24),
                  SessionSectionHeading(
                    number: model.strip != null
                        ? '03'
                        : model.choosingStyle
                        ? '02'
                        : '01',
                    title: model.strip == null
                        ? model.choosingStyle
                              ? 'Estilo de Natal'
                              : 'Suas fotos'
                        : 'Sua faixa pronta',
                    icon: model.strip == null
                        ? model.choosingStyle
                              ? Icons.palette
                              : Icons.photo_camera
                        : Icons.auto_awesome,
                  ),
                  const SizedBox(height: 8),
                  if (model.photos.any((photo) => photo != null))
                    TextButton.icon(
                      onPressed: model.busy ? null : () => _reset(context),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Limpar tudo'),
                    ),
                  if (model.strip == null && !model.choosingStyle)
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
                        decoration: BoxDecoration(
                          color: const Color(0xffdcece1),
                          borderRadius: BorderRadius.circular(20),
                        ),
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
                          onPressed: model.busy
                              ? null
                              : () => model.export(includePhotos: true),
                          icon: const Icon(Icons.ios_share),
                          label: const Text('Salvar faixa e fotos'),
                        ),
                        OutlinedButton.icon(
                          onPressed: model.busy ? null : model.export,
                          icon: const Icon(Icons.download_outlined),
                          label: const Text('Salvar só a faixa'),
                        ),
                        OutlinedButton.icon(
                          onPressed: model.busy ? null : model.edit,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Editar fotos'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No iPhone, escolha Salvar Imagens no menu de compartilhamento para enviar a faixa e as três fotos ao app Fotos.',
                    ),
                    if (model.exportMessage case final message?)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(message),
                        ),
                      ),
                    const SizedBox(height: 8),
                    ExpansionTile(
                      title: const Text('Salvar imagens individualmente'),
                      children: [
                        for (var i = -1; i < 3; i++)
                          ListTile(
                            title: Text(i < 0 ? 'Faixa' : 'Foto ${i + 1}'),
                            trailing: Wrap(
                              children: [
                                IconButton(
                                  tooltip: 'Salvar',
                                  onPressed: model.busy
                                      ? null
                                      : () => model.export(
                                          photoIndex: i < 0 ? null : i,
                                        ),
                                  icon: const Icon(Icons.ios_share),
                                ),
                                IconButton(
                                  tooltip: 'Abrir imagem',
                                  onPressed: model.busy
                                      ? null
                                      : () => model.openImage(i < 0 ? null : i),
                                  icon: const Icon(Icons.open_in_new),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ] else if (model.choosingStyle) ...[
                    const Text('Escolha a moldura para suas três fotos.'),
                    const SizedBox(height: 16),
                    StripStylePicker(
                      selected: model.style,
                      onSelected: model.busy ? null : model.selectStyle,
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: model.canCompose ? model.compose : null,
                          icon: const Icon(Icons.view_agenda_outlined),
                          label: const Text('Montar faixa'),
                        ),
                        OutlinedButton.icon(
                          onPressed: model.busy ? null : model.backToPhotos,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Voltar às fotos'),
                        ),
                      ],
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
                      onPressed: model.canCompose ? model.chooseStyle : null,
                      icon: const Icon(Icons.palette_outlined),
                      label: const Text('Escolher modelo'),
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
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const [
              Color(0xffdcece1),
              Color(0xfff4dfd5),
              Color(0xfff2e4c8),
            ][index],
            borderRadius: BorderRadius.circular(14),
          ),
          child: photo == null
              ? Center(
                  child: Icon(
                    Icons.add_a_photo_outlined,
                    color: const Color(0xff35644f),
                    size: 28,
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(
                    photo!.bytes,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Center(child: Text('Imagem indisponível')),
                  ),
                ),
        ),
      ),
      const SizedBox(height: 4),
      Text('Foto ${index + 1}', textAlign: TextAlign.center),
    ],
  );
}
