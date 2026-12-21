class StripLayout {
  const StripLayout({
    this.paperWidth = 50,
    this.side = 5,
    this.gap = 3,
    this.end = 3,
    this.pixelsPerMm = 8,
  });
  final int paperWidth;
  final int side;
  final int gap;
  final int end;
  final int pixelsPerMm;
  int get photoSize => paperWidth - 2 * side;
  int get length => 3 * photoSize + 2 * gap + 2 * end;

  void validate() {
    if (paperWidth <= 0 ||
        side < 0 ||
        photoSize <= 0 ||
        gap < 0 ||
        end < 0 ||
        pixelsPerMm <= 0) {
      throw ArgumentError('Medidas inválidas para a faixa.');
    }
  }
}
