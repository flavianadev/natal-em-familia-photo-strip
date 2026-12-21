# Natal em Família Photo Strip

Aplicativo Flutter Web para montar uma faixa vertical de três fotos e baixar um PNG para impressão no aplicativo da mini impressora MARCAMI.

## Estado atual

A primeira implementação permite selecionar fotos da galeria ou solicitar a câmera pelo seletor do navegador, fazer recorte quadrado central, visualizar a faixa e baixar o PNG. A disponibilidade da câmera depende do navegador.

Ainda faltam a câmera com prévia ao vivo, a contagem regressiva, o ajuste manual do recorte e o compartilhamento direto. A impressão real e a escala aplicada pelo aplicativo da impressora precisam ser testadas.

## Executar

Ambiente validado com Flutter 3.50.3 e o Dart incluído no SDK.

```sh
flutter pub get
flutter run -d chrome
```

Para verificar e gerar os arquivos estáticos

```sh
flutter analyze
flutter test
flutter build web
```

O resultado fica em `build/web`. A câmera exige HTTPS ou localhost.

## Arquitetura

MVVM com estado de sessão no ViewModel, contratos para seleção de fotos, composição e exportação, e injeção por construtor em `lib/app/app.dart`. Os componentes ficam organizados por funcionalidade em `lib/features`.

A decisão e as regras estão em [ADR-001](docs/adr/001-arquitetura.md).

## Medidas iniciais

Papel nominal de 50 mm, fotos de 40 × 40 mm, bordas laterais de 5 mm, espaços e margens de 3 mm. A imagem gerada tem 400 × 1056 pixels, usando 8 pixels/mm como referência. O PNG não garante o tamanho físico na impressão. Validar a área imprimível e a escala no aplicativo da impressora.

## GitHub Pages

O workflow `.github/workflows/pages.yml` analisa, testa, compila e publica o site de projeto após um push em `main` ou execução manual.

No repositório remoto, selecionar **Settings → Pages → Build and deployment → GitHub Actions**. O workflow usa o nome do repositório como caminho base. Para um site na raiz ou domínio personalizado, ajustar `--base-href /` e a configuração do Pages.

Este projeto não inclui servidor de fotos, cadastro ou conexão Bluetooth. As imagens são processadas no navegador.
