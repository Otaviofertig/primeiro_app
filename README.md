# Suprindus — Catálogo Digital de Suprimentos Industriais

Protótipo funcional em Flutter de um **catálogo digital de suprimentos
industriais** (Opção B do desafio), pensado para uma distribuidora de
Jaraguá do Sul que atende o parque metalmecânico e têxtil da região —
o tipo de fornecedor que abastece empresas como WEG, Marisol e Malwee.

O comprador da indústria navega pelo catálogo por linha de produto, abre a
ficha técnica do item, escolhe a quantidade e monta um orçamento — tudo
offline, com os dados em memória.

## Demonstração

![Demonstração do app: filtro por categoria, curtidas, navegação para os detalhes, seletor de quantidade, orçamento e troca de tema](docs/demo.gif)

O GIF mostra, em ordem: filtro por linha de produto, curtir um item e filtrar
pelos curtidos, `Navigator.push` para os detalhes, rolagem até a ficha técnica,
seletor de quantidade recalculando o subtotal, retorno para a Home com
`Navigator.pop` levando a quantidade, folha do orçamento, troca de tema e envio.

| Vitrine (tema claro) | Detalhes do item | Vitrine (tema escuro) |
| --- | --- | --- |
| ![Tela inicial no tema claro](docs/home-claro.png) | ![Tela de detalhes do produto](docs/detalhes.png) | ![Tela inicial no tema escuro](docs/home-escuro.png) |

## O que o app faz

**Tela 1 — Vitrine (`HomeScreen`)**

- Cabeçalho institucional com indicadores do catálogo (itens, linhas, retirada).
- Filtro horizontal por linha de produto: Motores, Automação, Transmissão,
  Elétrica e EPI. Tocar na linha já ativa limpa o filtro.
- Ordenação por menor preço e recorte "somente curtidos", com estado vazio
  e botão para limpar os filtros.
- Cartão de produto com capa colorida por categoria, marca, selo de estoque
  (verde / âmbar para estoque crítico / vermelho para sob encomenda),
  avaliação, preço por unidade e botão de curtir.
- Rodapé com o resumo do orçamento em montagem, folha inferior com os itens
  (e remoção individual) e envio ao comercial.
- Botão na `AppBar` que alterna entre tema claro e escuro.

**Tela 2 — Detalhes (`DetalhesScreen`)**

- Capa em gradiente com a cor da linha de produto e selos de destaque/curtido.
- Preço unitário, avaliação e saldo de estoque.
- Texto de aplicação industrial e ficha técnica completa (potência, tensão,
  grau de proteção, certificado do EPI, etc.).
- Prazo de entrega e condição de retirada.
- Rodapé com seletor de quantidade (limitado pelo saldo em estoque), subtotal
  recalculado a cada toque e botão que devolve o item para o orçamento.
  Itens esgotados aparecem como "Item sob encomenda", com o botão desabilitado.

O catálogo tem 14 itens reais do dia a dia industrial, com dados coerentes
(um redutor sob encomenda, EPIs em grande volume, motores WEG em estoque).

## Requisitos do desafio e onde eles estão

| Requisito | Onde está |
| --- | --- |
| 2 telas distintas | [home_screen.dart](lib/screens/home_screen.dart) e [detalhes_screen.dart](lib/screens/detalhes_screen.dart) |
| `Navigator.push()` | [home_screen.dart:210](lib/screens/home_screen.dart#L210) — a rota é aguardada com `await` para receber o resultado |
| `Navigator.pop()` | [detalhes_screen.dart:59](lib/screens/detalhes_screen.dart#L59) e [detalhes_screen.dart:64](lib/screens/detalhes_screen.dart#L64) — voltar e adicionar ao orçamento |
| `Scaffold` nas duas telas | [home_screen.dart:124](lib/screens/home_screen.dart#L124) e [detalhes_screen.dart:75](lib/screens/detalhes_screen.dart#L75) |
| `Row`, `Column` e `Container` | Toda a estruturação visual: cartões, etiquetas, ficha técnica, barras e cabeçalhos |
| `StatefulWidget` + `setState()` | `AppCatalogo` (tema), `HomeScreen` (filtros, curtidas, orçamento) e `DetalhesScreen` (quantidade, curtida) |

Interações com `setState()`, em ordem de complexidade:

1. **Troca de tema** — [main.dart:26](lib/main.dart#L26): a raiz do app guarda um
   `bool` e o `MaterialApp` troca de `ThemeData`.
2. **Curtir** — [home_screen.dart:82](lib/screens/home_screen.dart#L82): um
   `Set<String>` com os códigos curtidos.
3. **Filtro e ordenação** — [home_screen.dart:78](lib/screens/home_screen.dart#L78)
   e [home_screen.dart:168](lib/screens/home_screen.dart#L168).
4. **Seletor de quantidade** — [detalhes_screen.dart:54](lib/screens/detalhes_screen.dart#L54):
   o subtotal é recalculado no `build` a cada toque no `+` / `-`.
5. **Orçamento** — [home_screen.dart:224](lib/screens/home_screen.dart#L224): a
   quantidade volta da segunda tela dentro de um `RetornoDetalhes` e alimenta um
   `Map<String, int>` que redesenha o cartão, o rodapé e a folha de itens.

## Estrutura do projeto

```
lib/
├── main.dart                     # raiz do app e troca de tema (StatefulWidget)
├── models/
│   ├── categoria.dart            # enum das linhas de produto (rótulo, ícone, cor)
│   ├── produto.dart              # item imutável do catálogo
│   └── retorno_detalhes.dart     # objeto devolvido no Navigator.pop
├── data/
│   └── catalogo.dart             # os 14 itens em memória + filtros
├── screens/
│   ├── home_screen.dart          # tela 1: vitrine
│   └── detalhes_screen.dart      # tela 2: ficha do produto
├── widgets/
│   ├── cartao_produto.dart       # cartão da listagem
│   ├── filtro_categorias.dart    # faixa de filtros
│   ├── seletor_quantidade.dart   # - / valor / +
│   ├── barra_orcamento.dart      # resumo no rodapé da Home
│   ├── folha_orcamento.dart      # folha inferior com os itens
│   ├── etiqueta.dart             # selo genérico
│   └── etiqueta_estoque.dart     # selo de estoque com cor de semáforo
├── theme/
│   └── app_theme.dart            # temas claro e escuro, gradientes, contraste
└── utils/
    └── formato.dart              # formatação de real e plural em pt-BR

tool/
└── servir.dart                   # servidor estático para abrir o build web
```

Decisões que valem registro:

- **O estado mora na tela, não nos widgets de apresentação.** `CartaoProduto`,
  `SeletorQuantidade` e `FiltroCategorias` são `StatelessWidget` que recebem o
  valor atual e devolvem a intenção por callback. Quem chama `setState()` é
  sempre a tela dona daquele estado.
- **A comunicação entre as telas usa a própria pilha de navegação.** Em vez de
  um gerenciador de estado global, a tela de detalhes devolve um
  `RetornoDetalhes` no `pop` e a Home aplica o resultado. Por isso a `AppBar`
  da segunda tela tem um botão de voltar próprio: o botão padrão fecharia a
  rota sem resultado.
- **Sem dependências externas** além do Flutter: o catálogo é `const`, o preço é
  formatado à mão e a identidade visual sai de `ColorScheme.fromSeed`.

## Como rodar

Requer Flutter 3.44 ou superior (o projeto foi feito no 3.44.9 / Dart 3.12.2).

```bash
flutter pub get
flutter run              # escolha o dispositivo (Android, iOS, Chrome)
flutter run -d chrome    # abre direto numa aba do navegador
```

### No navegador, a partir do build

```bash
flutter build web                  # gera build/web
dart run tool/servir.dart          # http://localhost:8080
dart run tool/servir.dart 9000     # outra porta
```

**Abrir o `index.html` com dois cliques não funciona** — nem o de `web/`, nem o
de `build/web/`:

- `web/index.html` é o **template** do Flutter. Ele tem
  `<base href="$FLUTTER_BASE_HREF">`, um marcador substituído durante o build, e
  carrega `flutter_bootstrap.js`, arquivo que só passa a existir depois de
  `flutter build web`.
- Já o `build/web/index.html` é a página real, mas o navegador recusa carregar
  os módulos e o WebAssembly por `file://`: é preciso servir por HTTP.

Daí o [tool/servir.dart](tool/servir.dart): um servidor estático escrito só com
`dart:io`, sem dependências, que entrega a pasta `build/web` com os tipos de
conteúdo corretos (inclusive `application/wasm`) e reescreve o `<base href>`
para `/` — assim o mesmo build serve para o GitHub Pages e para a máquina local.

### Versão publicada

O build de produção fica na branch `gh-pages`, servido pelo GitHub Pages em
**https://otaviofertig.github.io/primeiro_app/** — abre em qualquer navegador,
sem instalar nada. Para regerar:

```bash
flutter build web --release --base-href /primeiro_app/
```

Testes de widget:

```bash
flutter test
```

São 8 testes cobrindo a listagem, o filtro, a troca de tema, o
`push`/`pop` entre as telas, o seletor de quantidade e o ciclo do orçamento:

```
test/widget_test.dart      # vitrine, filtro e tema
test/navegacao_test.dart   # pilha de navegação e retorno do pop
test/orcamento_test.dart   # seletor de quantidade e orçamento
```

## Organização do repositório

O trabalho foi feito em branches curtas, uma por etapa, com merge na `main`:

| Branch | Etapa |
| --- | --- |
| `feat/modelo-dados` | modelo de produto, catálogo e tema |
| `feat/tela-home` | primeira tela, filtros e curtidas |
| `feat/tela-detalhes` | segunda tela e navegação em pilha |
| `feat/orcamento` | seletor de quantidade e orçamento |
| `fix/acabamento-visual` | contraste, botão principal e identidade |
| `docs/readme` | esta documentação e as mídias |
| `feat/servidor-web` | servidor local do build e publicação no Pages |
| `gh-pages` | apenas o build de produção servido pelo GitHub Pages |

---

Protótipo acadêmico — Desenvolvimento de Sistemas Móveis.
As marcas citadas nos itens servem apenas para dar realismo ao catálogo.
