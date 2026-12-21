String cameraErrorMessage(String code) {
  final normalized = code.toLowerCase();
  if (normalized.contains('denied') ||
      normalized.contains('notallowed') ||
      normalized.contains('permission')) {
    return 'A câmera foi bloqueada. Permita o acesso nas configurações do site e tente novamente.';
  }
  if (normalized.contains('notfound') || normalized.contains('no camera')) {
    return 'Nenhuma câmera disponível foi encontrada neste dispositivo.';
  }
  if (normalized.contains('notreadable') || normalized.contains('in use')) {
    return 'A câmera pode estar em uso por outro aplicativo. Feche-o e tente novamente.';
  }
  return 'Não foi possível abrir a câmera. Verifique as permissões e tente novamente.';
}
