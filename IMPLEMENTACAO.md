# QueueHealth — Guia de Implementação

> Especificação executável da refatoração descrita em [ARQUITETURA.md](ARQUITETURA.md).
> Cada fase tem escopo fechado, arquivos nomeados, assinaturas concretas e critério
> de aceite verificável.
>
> Última atualização: 29/07/2026

---

## 0. Premissas assumidas

As decisões do §9 da arquitetura ainda não foram confirmadas. Para não bloquear o
trabalho, adoto os padrões recomendados abaixo. **Cada um é reversível com esforço
localizado** — a coluna "custo de mudar" indica onde.

| Decisão | Assumido | Custo de mudar depois |
|---|---|---|
| Gerência de estado | `provider` + `ChangeNotifier` | Baixo — controllers já são `ChangeNotifier`; muda só `app.dart` e o `watch/read` nas views |
| Plataforma | **Web/desktop fiel ao Figma (1440px)**, com `AppDimens.breakpoints` já definidos e `AppShell` preparado para colapsar | Médio — cada página precisa de um `LayoutBuilder`; a estrutura de widgets não muda |
| Navegação | Rotas nomeadas + `onGenerateRoute` | Baixo — trocar por `go_router` afeta só `app_router.dart` |
| Fontes | `google_fonts` (já é dependência) | Baixo — `app_typography.dart` isolado |
| Backend | Mock na v1, contratos prontos para HTTP | Zero — é o objetivo do desenho |
| Mapa do hospital | Imagem estática (como no protótipo) | Médio — `LocationCard` isola o widget |

Se qualquer uma dessas premissas estiver errada, avise **antes da Fase 1** — é onde
elas se materializam.

---

## 1. Tokens extraídos do export

Levantados diretamente do código, não estimados.

### 1.1 Escala tipográfica

523 declarações de `fontSize` colapsam em 8 níveis reais:

| Token | Tamanho | Ocorrências | Fonte / peso | Uso |
|---|---|---|---|---|
| `display` | 128 | 4 | IBM Plex Serif w700 | "Bem-Vindo" (login) |
| `h1` | 48 | 5 | Montserrat w700 | título de tela |
| `h2` | 36 | 16 | Montserrat w700 | "Descrição" (rodapé), "Configurações" |
| `h3` | 24 | **203** | Montserrat/Lato w700 | títulos de seção e de card |
| `body` | 18 | **152** | Lato w400/w700 | texto padrão, nav do header |
| `bodySm` | 14 | 59 | Lato w400 | rótulos de campo, chips |
| `caption` | 12 | 25 | Lato w400 | copyright, metadados |
| `micro` | 9 | 2 | Lato w400 | detalhe do rodapé |

Tamanhos órfãos a normalizar (13, 15, 16, 20, 32, 34, 40, 46 — 57 ocorrências
somadas) serão mapeados para o nível mais próximo.

### 1.2 Raios de borda

| Token | Valor | Ocorrências |
|---|---|---|
| `radiusSm` | 6 | 24 |
| `radiusMd` | 10 | **203** ← padrão do sistema |
| `radiusLg` | 20 | 7 |
| `radiusXl` | 25 | 3 |
| `radiusPill` | 100 | 14 |

`7` (2×) é ruído — vira `radiusSm`.

### 1.3 Sombra padrão

Uma única sombra em todo o design:
`BoxShadow(color: #3F000000, blurRadius: 4, offset: Offset(0, 4))`
O rodapé usa a mesma com `offset: Offset(0, -4)`.

### 1.4 Cores das faixas de risco

| Faixa | Legenda (Triagem) | Card de sintoma | Divergência |
|---|---|---|---|
| Azul | `#6EB6E8` | — | sem card azul |
| Verde | `#AADA76` | `#AADA77` | ⚠️ **1 dígito de diferença** |
| Amarelo | `#EAE677` | `#EAE677` | ok |
| Laranja | `#E8B965` | `#E8B965` | ok |
| Vermelho | `#EF4848` | `#EF4848` | ok |

→ Normalizar em `AppColors.riskGreen = #AADA77` (já é o valor em `app_colors.dart`).

Extras: alerta da triagem usa fundo `#F5C3C3` com acento `#FF5858`;
card de sintoma tem fundo `#E2EAEB` e **estado selecionado** com borda `#1C343F`
(descoberta: as linhas 8.219/8.655 revelam seleção que os prints confirmam).
Ícone do card PRIORITARIO: `#4AB3FF` sobre `#1C343F`.

### 1.5 Mapeamento tempo de espera → cor do chip

Regra deduzida dos três valores presentes no design:

| Espera | Cor no design | Linhas |
|---|---|---|
| 43 minutos | verde `#AADA77` | 7.279, 4.679 |
| 2 horas | amarelo `#EAE677` | 6.561 |
| 5 horas | vermelho `#EF4848` | 6.874 |

⚠️ **Atenção conceitual:** isto é *congestionamento da unidade*, não *classificação de
risco do paciente* — os dois compartilham a paleta por coincidência visual. Serão
modelados separados (`RiskLevel` vs. `WaitTimeService.congestionColor`). Os limites
propostos abaixo **precisam de confirmação clínica**, pois o design só fornece 3 pontos:

```
< 60 min          → verde
60 min – 3 h      → amarelo
3 h – 5 h         → laranja
≥ 5 h             → vermelho
```

---

## Fase 0 — Saneamento

**Objetivo:** projeto compilando, sem o template do contador, com fontes e assets
declarados.

### Ações

1. Mover o export para referência (não deletar):
   `projeto/index.html` → `docs/figma_export_original.dart`
2. Criar `docs/prototipos/` e salvar os 10 prints do Figma.
3. Substituir `lib/main.dart` por bootstrap puro:

```dart
import 'package:flutter/material.dart';
import 'app.dart';

void main() => runApp(const QueueHealthApp());
```

4. Criar `lib/app.dart` com `MaterialApp` + `MultiProvider` + `onGenerateRoute`
   (rotas ainda apontando para um placeholder).
5. Criar as pastas de `assets/` (`images/`, `logos/`, `icons/`).

### `pubspec.yaml`

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  google_fonts: ^6.2.1
  provider: ^6.1.2          # novo

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/logos/
    - assets/icons/
```

Fontes vêm do `google_fonts` — nenhum `.ttf` no repositório.

### Aceite

- `flutter analyze` sem erros
- `flutter run -d chrome` abre tela vazia com o tema aplicado
- `grep -r "MyHomePage" lib/` não retorna nada

---

## Fase 1 — `core/`

**Objetivo:** design system utilizável, sem nenhuma tela.

### Arquivos

| Arquivo | Conteúdo |
|---|---|
| `core/theme/app_colors.dart` | **já existe** — adicionar `symptomCardBg #E2EAEB`, `alertBg #F5C3C3`, `alertAccent #FF5858`, `priorityIcon #4AB3FF` |
| `core/theme/app_typography.dart` | 8 níveis do §1.1 via `GoogleFonts` |
| `core/theme/app_dimens.dart` | espaçamentos, raios (§1.2), sombra (§1.3), breakpoints |
| `core/theme/app_theme.dart` | `ThemeData` claro e escuro |
| `core/routes/app_routes.dart` | 10 constantes de rota |
| `core/routes/app_router.dart` | `onGenerateRoute` |
| `core/constants/app_strings.dart` | todos os textos PT-BR |
| `core/constants/app_assets.dart` | caminhos do inventário (§6 da arquitetura) |
| `core/utils/formatters.dart` | duração, BRL, data, CPF |
| `core/utils/validators.dart` | e-mail, CPF, senha |
| `core/extensions/context_extensions.dart` | `context.colors`, `context.texts`, `context.isMobile` |
| `core/errors/failures.dart` | `Failure` + subtipos |

### Assinaturas-chave

```dart
// app_dimens.dart
abstract final class AppDimens {
  static const double gutter = 24;
  static const radiusSm = 6.0, radiusMd = 10.0, radiusLg = 20.0;
  static const radiusXl = 25.0, radiusPill = 100.0;

  static const shadow = BoxShadow(
    color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 4),
  );
  static const shadowUp = BoxShadow(
    color: AppColors.shadow, blurRadius: 4, offset: Offset(0, -4),
  );

  static const designWidth = 1440.0;
  static const mobileMax = 600.0, tabletMax = 1024.0;
}

// formatters.dart
String formatWait(Duration d);          // 43min → "43 Minutos"; 2h → "2 Horas"
String formatBrl(double v);             // 39.99 → "R$ 39,99"
String formatDateTime(DateTime d);      // → "18/06/2026 - 14:35"
String formatCpf(String raw);
String formatEta(DateTime arrival);     // → "12:47"

// validators.dart — regra do §5.4 da arquitetura
String? validatePassword(String? v);    // maiúscula + especial + número
String? validateEmail(String? v);
String? validateCpf(String? v);         // com dígito verificador
```

### Aceite

- `flutter analyze` limpo
- Nenhum `Color(0x...)` fora de `app_colors.dart`
- Teste de widget renderizando um `Text` com cada nível tipográfico

---

## Fase 2 — `models/` + `services/`

**Objetivo:** domínio completo e testável, zero dependência de UI.

### Models

Todos imutáveis: campos `final`, construtor `const`, `copyWith`, `fromJson`/`toJson`,
`==`/`hashCode`.

```dart
// risk_level.dart — protocolo de Manchester (§5.1 da arquitetura)
enum RiskLevel {
  blue  ('AZUL NÃO URGENTE',      240, AppColors.riskBlue),
  green ('VERDE POUCO URGENTE',   120, AppColors.riskGreen),
  yellow('AMARELO URGENTE',        60, AppColors.riskYellow),
  orange('LARANJA MUITO URGENTE',  30, AppColors.riskOrange),
  red   ('VERMELHO EMERGÊNCIA',     0, AppColors.riskRed);

  const RiskLevel(this.label, this.targetMinutes, this.color);
  final String label;
  final int targetMinutes;
  final Color color;

  bool get isEmergency => this == RiskLevel.red;
  /// Mais grave entre dois níveis.
  RiskLevel max(RiskLevel other) => index > other.index ? this : other;
}

// facility_type.dart — as 3 colunas da Escolha Hospitalar
enum FacilityType { hospital, specializedClinic, healthPost }

// hospital.dart
class Hospital {
  final String id, name, unitName, city, state, address, about;
  final double distanceKm;
  final Duration waitTime;
  final DateTime? estimatedArrival;      // "você chegará 12:47"
  final FacilityType type;
  final List<HealthPlan> plans;
  final List<Specialty> specialties;
  final List<Doctor> doctors;
  final String photoAsset, mapAsset;
  // ...
}

// symptom.dart
class Symptom {
  final String id, name;
  final Specialty suggestedSpecialty;
  final RiskLevel riskLevel;
}

// triage_result.dart
class TriageResult {
  final List<Symptom> symptoms;
  final RiskLevel riskLevel;            // agregado
  final Specialty recommendedSpecialty;
  final bool isPriority;
  bool get isEmergency => riskLevel.isEmergency;
}

// queue_ticket.dart
class QueueTicket {
  final String code;                    // QH-42736308
  final int position;
  final Duration waitTime;
  final bool isPriority;
  final String qrAsset;
  final Hospital hospital;
  final List<String> nextSteps;         // 4 passos (hoje uma string com \n)
  final double progress;                // 0.80 no card de rastreio
}

// history_entry.dart
class HistoryEntry {
  final String code, doctorName, city, state, description, facilityName;
  final DateTime date;
  final Duration waitTime;
  final int symptomCount;
  final RiskLevel riskLevel;
  final int? rating;                    // 1..5 estrelas
}

// pharmacy_offer.dart
class PharmacyOffer {
  final String id, productName, pharmacyName, imageAsset;
  final double price;
  final int? discountPercent;           // 10 → badge "-10%"
  final String? couponCode;             // preenchido pelo CouponService
}

// accessibility_settings.dart
class AccessibilitySettings {
  final ThemeMode themeMode;            // sol / lua
  final FontScale fontScale;            // small | medium | large (Aa Aa Aa)
  final bool librasEnabled;
  final bool applyLaw14626;             // toggle das Configurações (§5.5)
}

// priority_eligibility.dart — categorias da Lei 10.048/2000
enum PriorityCategory {
  disabilityOrAutism, elderly, reducedMobility, obesity, pregnancy,
  breastfeeding, accompaniedByInfant, bloodDonor,
}
```

### Services

```dart
// triage_service.dart
class TriageService {
  /// Agrega os sintomas: o risco final é o mais grave selecionado.
  TriageResult evaluate(List<Symptom> selected, {required bool isPriority});
}

// priority_queue_service.dart
class PriorityQueueService {
  const PriorityQueueService({required this.applyLaw14626});
  final bool applyLaw14626;   // vem de AccessibilitySettings (§5.5)

  bool isEligible(Set<PriorityCategory> categories);
  Duration adjustWait(Duration base, {required bool isPriority});
  // 43 min → 3 min no ticket preferencial
}

// wait_time_service.dart
class WaitTimeService {
  Color congestionColor(Duration wait);     // regra do §1.5
  DateTime estimatedArrival(Duration wait, {required DateTime now});
  bool exceedsTarget(Duration wait, RiskLevel level);
}

// ticket_code_service.dart
class TicketCodeService {
  String generate();          // "QH-" + 8 dígitos
}

// coupon_service.dart
class CouponService {
  String generateFor(PharmacyOffer offer);
}
```

### Aceite

- Nenhum `import 'package:flutter/material.dart'` em `models/` ou `services/`,
  **exceto** `risk_level.dart` e `wait_time_service.dart` (que retornam `Color`)
- Testes unitários cobrindo: agregação de risco, elegibilidade legal, buckets de
  congestionamento, formato do código de ticket

---

## Fase 3 — `repositories/`

**Objetivo:** app alimentado por dados de mock idênticos ao protótipo.

### Contratos

```dart
abstract interface class HospitalRepository {
  Future<List<Hospital>> nearby({int limit = 3});
  Future<List<Hospital>> byType(FacilityType type);
  Future<Hospital> byId(String id);
}

abstract interface class TriageRepository {
  Future<List<Symptom>> availableSymptoms();
}

abstract interface class QueueRepository {
  Future<QueueTicket> createTicket(Hospital h, TriageResult r);
  Future<QueueTicket> track(String code);
}

abstract interface class HistoryRepository {
  Future<List<HistoryEntry>> entries();
  Future<void> rate(String code, int stars);
}

abstract interface class PharmacyRepository {
  Future<List<PharmacyOffer>> section(String title);
  Future<List<String>> activeFilters();
}

abstract interface class AuthRepository {
  Future<User> signIn(String email, String password);
  Future<User> signUp(SignUpData data);
  Future<void> requestPasswordReset(String email);
}

abstract interface class SettingsRepository {
  Future<AccessibilitySettings> load();
  Future<void> save(AccessibilitySettings s);
}
```

### Dataset de mock — extraído do export

**Início (bloco #13, 3 cards).** Todos com distância `2,4 KM`, planos
`SUS · Clinipam · Unimed`, especialidades `Oftalmologia · Pediatria · Ginecologia ·
Obstetrícia · Cardiologia` + "Mais... 5".

| Nome | Espera | Cor |
|---|---|---|
| Hospitais Central | 43 min | verde |
| Clinipam | 2 h | amarelo |
| Hospitais Central | 5 h | vermelho |

**Escolha Hospitalar (bloco #15, 12 unidades).** Linhas 9.705–10.634.

| Coluna | Unidades (espera) |
|---|---|
| Hospitais | Hospitais Central (43 min) · Hospital Oeste (2 h) · Hospital Oeste (2 h) · Hospitais Leste (5 h) |
| Clínicas Especializadas | Unimed (43 min) · Clinipam (2 h) · Lev Med (5 h) · Lev Med (5 h) |
| Postos de Saúdes | Posto de Saúde Norte (43 min) · Posto de Saúde Norte (43 min) · Posto de Súde Sul (2 h) · Posto de Saúde Central (5 h) |

⚠️ O design repete nomes (Hospital Oeste 2×, Lev Med 2×, Posto de Saúde Norte 2×) e
tem erros de digitação ("Posto de **Súde** Sul"). No mock serão nomes distintos e
grafia corrigida — o protótipo usava duplicatas só para preencher a grade.

**Detalhe do Hospital (bloco #12).**

| Campo | Valor |
|---|---|
| Nome | Clinica Geral - Jaraguá do Sul/SC |
| Unidade | Vila de Hospitais Serena |
| Espera / ETA | 43 Minutos / chega 12:47 |
| Endereço | R. Roberto Ziemann, 1963 - Amizade, Jaraguá do Sul - SC, 89255-415 |
| Planos | SUS · Clinipam · Unimed · Lev Med |
| Médicos | Dr. Daniel Lemos e Dr. Luiza Marques — Pediatria, Doenças Venéreas |

**Triagem (bloco #14, 12 sintomas).** Todos rotulados "Dor de cabeça /
Especialidade: Clinica Geral" no protótipo. As cores reais formam o padrão
**verde → amarelo → laranja → vermelho, repetido 3×** (linhas 7.979–8.793).
No mock: 12 sintomas distintos e plausíveis, mantendo essa distribuição de risco.

**Ticket (blocos #11 e #21).**

| Campo | Normal | Preferencial |
|---|---|---|
| Título | Ticket Gerado | Ticket Preferencial Gerado |
| Código | QH-42736308 | QH-42736308 |
| Espera | 43 Minutos | 3 Minutos |
| Posição | 5 | 5 |
| Especialidades | Pediatria · Cardiologista · Clinico Geral | idem |
| Progresso (rastreio) | 80%, posição 1 | idem |

**Histórico (bloco #6, 3 cards idênticos).** `QH-42736308` ·
`18/06/2026 - 14:35` · 2 Horas · Dra Marilha · 3 sintomas · risco **Grave** ·
Jaraguá do Sul - SC · Clinica Geral - Jaraguá do Sul/SC · avaliação vazia (0/5).
No mock: 3 entradas variadas.

**Farmácias (bloco #25).** Filtros ativos: `Bulas de A - Z` · `Super Ofertas` ·
`Renite` · `Ofertas`. Seções: "Xaropes para Gripe" (4 itens) e "Ofertas Imperdíveis"
(3 itens, badge −10%). Todos: Xarope 400ml · R$ 39,99 · Farmácias São João.

### Aceite

- Uma implementação mock por contrato, com `Future.delayed(300ms)` simulando rede
- Todo texto do protótipo reproduzível a partir dos mocks
- Nenhum widget importa `repositories/`

---

## Fase 4 — `views/shared/`

**Objetivo:** biblioteca de componentes fechada, antes de qualquer tela.

Ordem de construção (dependências primeiro):

### 4.1 Layout

| Widget | API |
|---|---|
| `AppHeader` | `({required AppRoute active, VoidCallback? onLogin, onProfile, onSettings})` |
| `AppFooter` | `const AppFooter()` — inclui `FooterLinkColumns` + `CopyrightBar` |
| `AppShell` | `({required Widget child, required AppRoute active, bool showSearch = false})` — header + conteúdo + footer, resolve os 10× de duplicação |
| `UserAvatar` | `({String? imageUrl, double size = 34})` |
| `AuthBackground` | `({required Widget child})` — foto full-bleed + card centralizado |
| `PageTitleBar` | `({required String title, VoidCallback? onBack})` |

### 4.2 Inputs

`SearchField` · `LabeledTextField` · `PrimaryButton` · `OutlineButton` ·
`AppSwitch` · `IconActionButton` · `RemovableFilterChip` · `StarRating` ·
`IconOptionGroup<T>`

```dart
// StarRating — leitura e escrita (Histórico)
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.value, this.onChanged, this.max = 5});
  final int value;
  final ValueChanged<int>? onChanged;   // null = somente leitura
  final int max;
}

// IconOptionGroup — serve Modo, Tamanho da Fonte e Acessibilidade
class IconOptionGroup<T> extends StatelessWidget {
  const IconOptionGroup({
    super.key, required this.options, required this.selected, required this.onSelect,
  });
  final List<IconOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelect;
}
```

### 4.3 Cards (16)

`HospitalCard` · `FacilityWaitTile` · `RiskLevelChip` · `RiskLegend` ·
`SymptomCard` · `PriorityCard` · `HistoryCard` · `ProductCard` · `OfferCard` ·
`DoctorTile` · `PlanLogoStrip` · `LocationCard` · `TicketBanner` ·
`NextStepsCard` · `WaitPositionChips` · `QueueStatusCard`

```dart
// SymptomCard — inclui o estado selecionado descoberto nas linhas 8.219/8.655
class SymptomCard extends StatelessWidget {
  const SymptomCard({
    super.key, required this.symptom, required this.selected, required this.onTap,
  });
  final Symptom symptom;      // a cor vem de symptom.riskLevel.color
  final bool selected;        // borda #1C343F quando true
  final VoidCallback onTap;
}
```

### 4.4 Comum

```dart
// Um único carrossel serve Farmácias (2×) e Histórico (1×)
class HorizontalCarousel<T> extends StatefulWidget {
  const HorizontalCarousel({
    super.key, required this.items, required this.itemBuilder,
    required this.itemWidth, this.visibleCount = 3,
  });
  final List<T> items;
  final Widget Function(BuildContext, T) itemBuilder;
  final double itemWidth;
  final int visibleCount;     // setas + dots derivam disto
}
```

### 4.5 Overlays

`TriageResultToast` · `EmergencyAlertToast` · `PriorityLawDialog` ·
`PriorityQueueFormDialog` · `LoadingView` · `ErrorView`

### Aceite

- Todo widget compartilhado renderiza isolado com dados fixos
- Nenhum widget de `shared/` importa `controllers/`, `services/` ou `repositories/`
- Nenhuma string literal e nenhuma cor literal fora dos tokens

---

## Fase 5 — Telas + controllers

Uma tela por vez, na ordem abaixo. Cada uma segue o mesmo ciclo:
**controller → view → ligar no router → validar contra o print**.

| Ordem | Tela | Controller | Estado do controller |
|---|---|---|---|
| 1 | Login | `AuthController` | `email`, `password`, `isLoading`, `failure` |
| 2 | Cadastro | `AuthController` | + `usesPriorityQueue`, validação de senha/CPF |
| 3 | Início | `HomeController` | `nearby`, `query`, `isLoading` |
| 4 | Escolha Hospitalar | `FacilitiesController` | `Map<FacilityType, List<Hospital>>` |
| 5 | Detalhe do Hospital | `HospitalDetailController` | `hospital`, `isFavorite` |
| 6 | Triagem | `TriageController` | `symptoms`, `selected`, `isPriority`, `result` |
| 7 | Ticket | `TicketController` | `ticket`, `isTracking`, `progress` |
| 8 | Histórico | `HistoryController` | `entries`, `pageIndex` |
| 9 | Farmácias | `PharmacyController` | `sections`, `filters` |
| 10 | Configurações | `SettingsController` | `AccessibilitySettings`, perfil |

### Padrão de controller

```dart
class TriageController extends ChangeNotifier {
  TriageController({
    required TriageRepository repository,
    required TriageService triageService,
    required PriorityQueueService priorityService,
  }) : _repository = repository, _triage = triageService, _priority = priorityService;

  // dependências são abstrações — DIP (§3.3)
  final TriageRepository _repository;
  final TriageService _triage;
  final PriorityQueueService _priority;

  List<Symptom> _symptoms = const [];
  final Set<String> _selectedIds = {};
  bool _isPriority = false;
  TriageResult? _result;
  Failure? _failure;
  bool _isLoading = false;

  // getters imutáveis para a View
  List<Symptom> get symptoms => List.unmodifiable(_symptoms);
  bool isSelected(String id) => _selectedIds.contains(id);
  TriageResult? get result => _result;
  bool get isLoading => _isLoading;
  Failure? get failure => _failure;

  Future<void> load() { /* ... */ }
  void toggle(String symptomId) { /* ... notifyListeners() */ }
  void setPriority(bool value) { /* ... */ }

  /// Decide entre TriageResultToast e EmergencyAlertToast.
  void submit() {
    final selected = _symptoms.where((s) => _selectedIds.contains(s.id)).toList();
    _result = _triage.evaluate(selected, isPriority: _isPriority);
    notifyListeners();
  }
}
```

### Regras da View

- A view lê o controller por `context.watch<T>()` e dispara ações por `context.read<T>()`.
- Estados de carregamento e erro usam `LoadingView` / `ErrorView` — nunca
  `CircularProgressIndicator` solto.
- A view **não** decide regra de negócio: quem escolhe entre o toast de conclusão e o
  alerta de emergência é `TriageResult.isEmergency`.

### Aceite por tela

- Comparação lado a lado com o print correspondente
- Nenhum dado hard-coded na view
- Navegação de entrada e saída funcionando

---

## Fase 6 — Integração

1. `SessionController` e `SettingsController` no topo da árvore (`app.dart`).
2. `SettingsController` propaga tema, escala de fonte e Libras para o `MaterialApp`
   (`ThemeMode` + `MediaQuery.textScaler`).
3. O toggle da Lei 14.626 injeta `applyLaw14626` em `PriorityQueueService` —
   desligá-lo deve remover o card PRIORITARIO da Triagem e a variante preferencial
   do ticket.
4. `PriorityLawDialog` exibido antes do primeiro uso da fila preferencial.
5. Fluxo ponta a ponta validado: **Login → Início → Detalhe → Triagem → Ticket →
   Rastreio → Histórico**.

### Aceite

- Percurso completo sem tela morta
- Trocar de tema claro/escuro e de tamanho de fonte reflete em todas as telas
- Desligar a Lei 14.626 altera o comportamento da fila de fato

---

## Fase 7 — Qualidade

| Alvo | Cobertura mínima |
|---|---|
| `services/` | 100% dos ramos — é onde vive a regra de negócio |
| `controllers/` | Caminho felizes + falha de repositório, com fakes |
| `core/utils/` | Validators e formatters, incluindo CPF inválido |
| Widgets | Um smoke test por tela |

Fechamento: `flutter analyze` sem *warnings*, `flutter test` verde, e remoção do
`docs/figma_export_original.dart` do escopo de análise via `analysis_options.yaml`.

---

## Cronograma de commits sugerido

| Commit | Conteúdo |
|---|---|
| 1 | `chore: sanea projeto e move export do Figma para docs` |
| 2 | `feat(core): design system, rotas, utils` |
| 3 | `feat(models): domínio QueueHealth` |
| 4 | `feat(services): triagem, fila preferencial, tempo de espera` |
| 5 | `feat(repositories): contratos e mocks do protótipo` |
| 6 | `feat(ui): biblioteca de componentes compartilhados` |
| 7–16 | um commit por tela (`feat(login): ...`, `feat(triagem): ...`, …) |
| 17 | `feat: integração, tema global e fluxo ponta a ponta` |
| 18 | `test: cobertura de services, controllers e utils` |

---

## Pendências que bloqueiam fases específicas

| Pendência | Bloqueia | Contorno adotado |
|---|---|---|
| Assets reais (foto de fundo, ilustrações, logos dos planos, QR, mapas) | Fase 4 | `Container` com cor sólida + `Icon`, trocável por asset sem mudar layout |
| Limites de congestionamento (§1.5) | Fase 2 | Buckets propostos, isolados em um único método |
| Menu lateral de Configurações (bloco #19) | Fase 5 (tela 10) | Fora da v1 — não aparece em nenhum print |
| Login gov.br / plano (bloco #23) | Fase 5 (tela 1) | Fora da v1 |
| Abas do Histórico além de "Triagems" | Fase 5 (tela 8) | Uma aba, estrutura pronta para N |
| Mapa real vs. imagem | Fase 5 (tela 5) | Imagem, isolada em `LocationCard` |
