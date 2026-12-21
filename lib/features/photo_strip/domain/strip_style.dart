/// Approved Christmas layouts. Artwork and text are printed together.
enum StripStyle {
  holly(
    'Azevinho clássico',
    'Feliz Natal',
    'Com carinho',
    'MountainsOfChristmas',
    true,
    'holly',
  ),
  forest(
    'Bosque de Natal',
    'Natal em família',
    'Memórias de Natal',
    'BerkshireSwash',
    false,
    'forest',
  ),
  sky(
    'Feliz Natal',
    'Feliz Natal',
    'Boas festas',
    'CinzelDecorative',
    true,
    'sky',
  );

  const StripStyle(
    this.label,
    this.caption,
    this.footer,
    this.font,
    this.bold,
    this.art,
  );

  final String label;
  final String caption;
  final String footer;
  final String font;
  final bool bold;
  final String art;

  String get headerAsset => 'assets/art/$art.svg';
  String get footerAsset => 'assets/art/$art-footer.svg';
}
