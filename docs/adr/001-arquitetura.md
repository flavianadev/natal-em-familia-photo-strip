# ADR-001 · Arquitetura do Photo Strip

- **Status** — Proposta para aprovação
- **Data** — 21/12/2026
- **Projeto** — Photo Strip em Flutter Web
- **Decisão** — MVVM com organização por funcionalidade e dependências explícitas

## 1. Contexto

O aplicativo permite capturar ou selecionar três fotos, ajustar recortes quadrados, montar uma faixa vertical e exportar um PNG. A impressão ocorre no aplicativo da mini impressora MARCAMI. A primeira versão será hospedada no Vercel e terá código versionado no GitHub.

O código deve permitir trocar a integração de câmera e exportação, adicionar molduras e eventualmente oferecer versões móveis nativas. A primeira versão não exige servidor de fotos, contas ou Bluetooth direto.

## 2. Decisão

Adotar **MVVM (Model–View–ViewModel)** na interface, com modelos de domínio independentes de widgets e adaptadores para recursos do navegador.

- **View** — widgets que renderizam o estado e encaminham ações.
- **ViewModel** — mantém o estado da tela, valida ações e coordena operações assíncronas.
- **Model** — representa fotos, recortes, sessão e dimensões da faixa.
- **Serviços e repositórios** — encapsulam integrações externas e dados compartilhados quando necessários.

Usar `ChangeNotifier` e estados imutáveis como ponto de partida. Injetar dependências por construtor na composição da aplicação. Evitar criar repositórios ou camadas sem responsabilidade concreta.

## 3. Alternativas consideradas

| Critério | MVC | MVVM |
|---|---|---|
| Organização | Controllers coordenam ações e atualizações do modelo e da view | ViewModels expõem estado de apresentação e ações |
| Flutter | Viável com convenções próprias para sincronizar estado e widgets | Alinhado ao fluxo declarativo de widgets e estado |
| Testes | Controllers podem ser testados isoladamente com fronteiras claras | ViewModels podem ser testados sem renderizar widgets |
| Evolução | Requer disciplina para evitar controllers muito amplos | Favorece estado por funcionalidade, com risco de ViewModels muito amplos |
| Custo inicial | Baixo em fluxos pequenos | Pequena estrutura adicional para estado e injeção |

Escolhemos MVVM pela separação explícita do estado de apresentação e pelo alinhamento com o guia do Flutter. MVC também poderia atender ao projeto com disciplina equivalente.

## 4. Organização proposta

```text
lib/
  app/
    app.dart                    # raiz da interface
    composition_root.dart       # criação e injeção de dependências
  core/
    theme/                      # cores, tipografia e temas
    ui/                         # widgets realmente compartilhados
  features/
    photo_session/
      domain/
        photo.dart
        square_crop.dart
        photo_session.dart
      data/
        camera_service.dart     # contrato de captura
        gallery_service.dart    # contrato de seleção
        web/                    # adaptadores dos plugins web
        session_repository.dart # estado compartilhado da sessão em memória
      presentation/
        session_view.dart
        session_view_model.dart
        session_state.dart
        widgets/                # câmera, contador e revisão
    photo_strip/
      domain/
        strip_layout.dart       # medidas e validação
        strip_composer.dart     # contrato de composição
      data/
        image_strip_composer.dart
      presentation/
        strip_view.dart
        strip_view_model.dart
        strip_state.dart
        widgets/
    export/
      data/
        image_exporter.dart     # contrato de exportação
        web/                    # compartilhamento e download
test/
  features/                     # espelha as funcionalidades
```

A árvore indica responsabilidades e nomes sugeridos. Criar arquivos conforme forem necessários. Se a sessão ficar restrita a uma única tela, o estado pode permanecer no ViewModel até surgir necessidade de compartilhamento.

## 5. Regras de dependência

1. Widgets recebem estado e callbacks. A lógica de recorte e composição permanece fora dos widgets.
2. ViewModels dependem de contratos e modelos. Não importam APIs do navegador, plugins de câmera ou widgets de outras telas.
3. Adaptadores implementam contratos e traduzem falhas de plugins em erros compreensíveis pela aplicação.
4. Modelos e algoritmos de domínio usam Dart independente de Flutter e do navegador.
5. A composição da aplicação cria as implementações e as injeta por construtor. Evitar instâncias globais mutáveis.
6. Widgets compartilhados ficam em `core/ui` quando forem usados por mais de uma funcionalidade. Componentes específicos permanecem próximos da tela.
7. Funcionalidades trocam dados por contratos e modelos definidos. Evitar dependências circulares.

## 6. Estado e fluxo

```text
Interação → ViewModel → contrato → adaptador
                ↓                     ↓
          novo estado ← resultado ou falha
                ↓
              View
```

Estados de sessão previstos

- Inicial, solicitando permissão, câmera pronta, contagem, revisão, erro.
- Cada foto contém bytes ou referência em memória e dados do recorte quadrado.
- A sessão aceita até três fotos. Refazer uma preserva as outras.
- A composição recebe três recortes e um `StripLayout` validado.
- A exportação recebe os bytes PNG e informa sucesso, cancelamento ou falha.

Bloquear ações duplicadas durante operações em andamento. Cancelar a contagem e liberar a câmera ao sair da tela. Descartar dados da sessão ao iniciar outra, com aviso se houver trabalho não salvo.

## 7. Componentização e formato

Componentes de interface previstos

- `CameraPreviewFrame` — prévia e guia quadrada.
- `CaptureCountdown` — contagem regressiva.
- `PhotoReviewCard` — revisão e ação de refazer.
- `SquareCropEditor` — ajuste de enquadramento.
- `StripPreview` — exibição da faixa pronta.
- `ExportButton` — ação e estado de exportação.

O compositor produz uma imagem única a partir de três recortes 1:1. As medidas iniciais são papel de 50 mm, fotos de 40 × 40 mm, bordas laterais de 5 mm, espaços de 3 mm e margens superior e inferior de 3 mm. O comprimento nominal é 132 mm.

As medidas são configuráveis e validadas. A resolução de exportação deriva da escala escolhida em pixels por milímetro. A largura imprimível e a escala aplicada pelo aplicativo da impressora serão confirmadas em teste físico. A imagem pode ser redimensionada pelo aplicativo de impressão.

## 8. Integrações e publicação

- Câmera por adaptador do plugin `camera`, com alternativa de seleção pela galeria.
- Exportação web por compartilhamento de arquivo quando suportado e download como alternativa.
- Câmera exige contexto seguro, como HTTPS ou localhost.
- Fotos processadas no dispositivo, sem envio ao servidor na primeira versão.
- Build com `flutter build web`; publicar `build/web` no Vercel após configurar o SDK no ambiente de build.
- Fixar a versão do Flutter no projeto e versionar o arquivo de dependências do aplicativo.

## 9. Estratégia de testes

| Nível | Cobertura |
|---|---|
| Unitário | Validação das medidas, geometria dos recortes, três fotos, estados e erros dos ViewModels |
| Composição | Dimensões em pixels, posições dos quadrados e margens com imagens de teste |
| Widget | Contagem, revisão individual, botões desabilitados e mensagens de erro |
| Integração web | Permissões, câmera, galeria e exportação no Chrome Android e Safari iPhone |
| Aceite físico | Abrir o PNG no app da impressora e conferir escala, bordas e legibilidade |

Usar implementações falsas dos contratos de câmera e exportação nos testes. Executar análise estática e testes no fluxo de integração contínua.

## 10. Consequências

**Benefícios** — componentes reutilizáveis, regras testáveis, integrações substituíveis e evolução por funcionalidade.

**Custos** — mais arquivos e contratos; é necessário administrar o ciclo de vida dos ViewModels e evitar abstrações prematuras.

**Limites** — a arquitetura não garante compatibilidade da impressora ou salvamento direto na galeria. A validação depende dos navegadores e do aplicativo de impressão.

## 11. Quando revisar a decisão

Reavaliar a estrutura se houver múltiplos projetos de moldura, armazenamento persistente, impressão Bluetooth direta ou compartilhamento de estado entre muitas funcionalidades. Extrair casos de uso quando a lógica se tornar complexa ou reutilizada. Registrar mudanças relevantes em nova ADR.

## 12. Referências

- [Guia de arquitetura do Flutter](https://docs.flutter.dev/app-architecture/guide)
- [Recomendações de arquitetura do Flutter](https://docs.flutter.dev/app-architecture/recommendations)
- [Testes por camada](https://docs.flutter.dev/app-architecture/case-study/testing)
- [Camera Web](https://pub.dev/packages/camera_web)
- [Publicação Flutter Web](https://docs.flutter.dev/deployment/web)
