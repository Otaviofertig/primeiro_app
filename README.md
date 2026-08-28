# Supervisão Industrial — Protótipo de Supervisório de Máquinas

Protótipo funcional em Flutter para **supervisão de máquinas**: o operador
entra pelo portal de acesso, acompanha a telemetria dos sensores da planta em
uma grade que se atualiza sozinha, abre o histórico de ocorrências e filtra os
registros por gravidade.

Desafio de aplicação integrada da disciplina de Desenvolvimento de Sistemas
Móveis — reúne performance de scroll, fluxo assíncrono de dados, gerenciamento
de ciclo de vida e componentização.

## Demonstração

<!-- Grave a tela e salve o arquivo como docs/demo.gif (ou docs/demo.mp4),
     depois descomente a linha abaixo. -->
<!-- ![Demonstração: login, dashboard, carregamento dos logs, filtro e SnackBar](docs/demo.gif) -->

## As quatro telas

**Tela 1 — Portal de acesso ([login_screen.dart](lib/screens/login_screen.dart))**

Formulário com usuário e senha, validação antes de navegar e botão de ver/
ocultar a senha. Qualquer usuário e senha preenchidos liberam o acesso — é um
protótipo, não há autenticação real.

**Tela 2 — Dashboard de sensores ([dashboard_screen.dart](lib/screens/dashboard_screen.dart))**

Dez pontos de telemetria da planta em `GridView.builder`. O cabeçalho mostra o
operador do turno e quantos sensores estão respondendo ao CLP; os valores se
atualizam a cada 3 segundos. Tocar num cartão mostra a leitura completa.

**Tela 3 — Histórico de logs ([logs_screen.dart](lib/screens/logs_screen.dart))**

Sessenta ocorrências em `ListView.builder`, cada uma num `ListTile` completo.
Ao abrir, a tela consulta o "servidor de logs" com 2 segundos de atraso
simulado e mostra um `CircularProgressIndicator` centralizado. O botão de
filtro abre a tela 4 e aguarda o resultado.

**Tela 4 — Filtro por gravidade ([filtro_screen.dart](lib/screens/filtro_screen.dart))**

Crítico, Alerta ou Info. Tocar numa categoria fecha a rota devolvendo o valor
escolhido; voltar pela seta encerra sem resultado e nada muda na tela 3.

## Requisitos do desafio e onde eles estão

### 1. Arquitetura e organização

| Requisito | Onde está |
| --- | --- |
| `/models` — classes de negócio | [ocorrencia_model.dart](lib/models/ocorrencia_model.dart), [sensor_model.dart](lib/models/sensor_model.dart) |
| `/themes` — estilos globais | [app_theme.dart](lib/themes/app_theme.dart) |
| `/widgets` — componentes compartilhados | [botao_acao.dart](lib/widgets/botao_acao.dart), [cartao_indicador.dart](lib/widgets/cartao_indicador.dart), [campo_formulario.dart](lib/widgets/campo_formulario.dart), [linha_ocorrencia.dart](lib/widgets/linha_ocorrencia.dart) |
| `/screens` — telas | as quatro telas acima |
| Design system centralizado no `MaterialApp` | [main.dart:23-25](lib/main.dart#L23-L25) recebe `AppTheme.claro` / `AppTheme.escuro` |
| Nenhuma cor ou raio codificado nas telas | conferível com `grep -rn "Colors\.\|Color(0x\|circular([0-9]" lib --include=*.dart \| grep -v "^lib/themes/"` — não retorna nada |
| Componentização (DRY) | quatro widgets reutilizáveis, todos `StatelessWidget` com callback |

### 2. Telas e fluxo de navegação

| Requisito | Onde está |
| --- | --- |
| Login com inputs e `Navigator.push` | [login_screen.dart:46](lib/screens/login_screen.dart#L46) |
| `GridView.builder` com 6+ cartões dinâmicos | [dashboard_screen.dart:124](lib/screens/dashboard_screen.dart#L124) — 10 sensores |
| Botão do dashboard para os logs | [dashboard_screen.dart:113](lib/screens/dashboard_screen.dart#L113) e a ação da `AppBar` |
| `ListView.builder` com 50+ ocorrências | [logs_screen.dart](lib/screens/logs_screen.dart) — 60 registros |
| `ListTile` com leading/title/subtitle/trailing | [linha_ocorrencia.dart:37-81](lib/widgets/linha_ocorrencia.dart#L37-L81) |
| Botão "Filtrar por Gravidade" | [logs_screen.dart:208](lib/screens/logs_screen.dart#L208) |
| `Navigator.pop(context, filtro)` | [filtro_screen.dart:62](lib/screens/filtro_screen.dart#L62) |
| `await` do retorno + filtro + `SnackBar` | [logs_screen.dart:74-92](lib/screens/logs_screen.dart#L74-L92) |

### 3. Ciclo de vida e simulação de dados

| Requisito | Onde está |
| --- | --- |
| `CircularProgressIndicator` centralizado | [logs_screen.dart:164](lib/screens/logs_screen.dart#L164) |
| `initState()` + `Future.delayed` de 2 s | [logs_screen.dart:44-62](lib/screens/logs_screen.dart#L44-L62) |
| `dispose()` dos controladores de texto | [login_screen.dart:34-40](lib/screens/login_screen.dart#L34-L40) |
| `dispose()` de recurso aberto (`Timer`) | [dashboard_screen.dart:52-58](lib/screens/dashboard_screen.dart#L52-L58) |
| `setState()` no `trailing` de um item | [logs_screen.dart:111](lib/screens/logs_screen.dart#L111) |

## Estrutura do projeto

```
lib/
├── main.dart                       # raiz: instala o tema e abre o login
├── models/
│   ├── ocorrencia_model.dart       # OcorrenciaModel + enum Gravidade
│   └── sensor_model.dart           # SensorModel + enum TipoSensor
├── themes/
│   └── app_theme.dart              # ThemeData global, tokens e cores semânticas
├── widgets/
│   ├── botao_acao.dart             # botão de ação com callback
│   ├── cartao_indicador.dart       # card de indicador
│   ├── campo_formulario.dart       # campo de texto padronizado
│   └── linha_ocorrencia.dart       # ListTile do histórico
└── screens/
    ├── login_screen.dart           # tela 1
    ├── dashboard_screen.dart       # tela 2
    ├── logs_screen.dart            # tela 3
    └── filtro_screen.dart          # tela 4

test/
├── fluxo_navegacao_test.dart       # encadeamento das quatro telas
└── logs_ciclo_de_vida_test.dart    # carregamento, filtro e estado por item

tool/
└── servir.dart                     # servidor estático para abrir o build web
```

Decisões que valem registro:

- **Cor com significado é tema, não literal.** As três faixas de gravidade e o
  verde de "operando" vivem numa `ThemeExtension`, então acompanham a troca de
  claro/escuro e são interpoladas nas transições como qualquer cor nativa do
  `ThemeData`. Ícone de gravidade e de tipo de sensor também moram no tema, por
  serem decisão de apresentação — o modelo carrega apenas a categoria.
- **O estado mora na tela, não nos widgets de apresentação.** Os quatro widgets
  de `/widgets` são `StatelessWidget`: recebem o valor atual e devolvem a
  intenção por callback. Quem chama `setState()` é sempre a tela dona do estado.
- **A comunicação entre telas usa a própria pilha de navegação.** Em vez de um
  gerenciador de estado global, a tela de filtro devolve a gravidade no `pop` e
  a tela de logs aplica o resultado depois do `await`.
- **Modelos imutáveis.** Reconhecer um alarme não muta a ocorrência: gera uma
  nova instância com `copyWith` e substitui aquele índice da lista.
- **Sem dependências externas** além do Flutter.

## Como rodar

Requer Flutter 3.44 ou superior (feito no 3.44.9 / Dart 3.12.2).

```bash
flutter pub get
flutter run              # escolha o dispositivo (Android, iOS, Chrome)
flutter run -d chrome    # abre direto numa aba do navegador
```

### No navegador, a partir do build

```bash
flutter build web                  # gera build/web
dart run tool/servir.dart          # http://localhost:8080
```

Abrir o `index.html` com dois cliques não funciona: `web/index.html` é o
template do Flutter (tem o marcador `$FLUTTER_BASE_HREF`, substituído no build)
e o `build/web/index.html` é recusado pelo navegador em `file://`, que bloqueia
os módulos e o WebAssembly. Daí o [tool/servir.dart](tool/servir.dart), um
servidor estático escrito só com `dart:io`.

### Testes

```bash
flutter test
```

Nove casos, todos passando:

```
test/fluxo_navegacao_test.dart     # login → dashboard → logs → filtro e o pop
test/logs_ciclo_de_vida_test.dart  # 2 s de carregamento, filtro + SnackBar, trailing
```

## Histórico do repositório

Este repositório também guarda a entrega anterior da disciplina — o catálogo
digital **Suprindus** —, preservada na tag `entrega/catalogo-suprindus` e na
branch de mesmo nome:

```bash
git checkout entrega/catalogo-suprindus
```

---

Protótipo acadêmico — Desenvolvimento de Sistemas Móveis.
As marcas citadas nos sensores e nas ocorrências servem apenas para dar
realismo ao cenário industrial.
