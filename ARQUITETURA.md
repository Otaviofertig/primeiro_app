# QueueHealth — Plano de Organização e Arquitetura

> Documento de referência para a refatoração do export monolítico
> `projeto/index.html` (código Dart/Flutter) em uma base de código MVC + SOLID.
>
> Status: **plano validado contra os protótipos do Figma**
> Última atualização: 29/07/2026

---

## 1. Diagnóstico do estado atual

| Item | Situação |
|---|---|
| Arquivo | `projeto/index.html` — extensão `.html`, conteúdo **Dart/Flutter** |
| Tamanho | 572 KB / **15.006 linhas** |
| Declarações de topo | 3: `main()`, `FigmaToCodeApp`, `Header` |
| Classe `Header` | Linhas 26–15.006 (**99,8% do arquivo em um único `build()`**) |
| Origem | Plugin Figma-to-Code (`figma.com/community/plugin/842128343887142055`) |
| Interatividade | **Zero** — nenhum `GestureDetector`, `TextField`, `onTap`, `setState`, `Navigator` |
| Layout | 100% `Stack` + `Positioned` com coordenadas absolutas, largura fixa `1440` |
| Imagens | 57 `NetworkImage("https://placehold.co/...")` — nenhum asset real |
| Fontes | `Lato`, `Montserrat`, `Noto Sans`, `IBM Plex Serif` — **não declaradas no `pubspec.yaml`** |
| `lib/` do projeto | Ainda o template do contador (`main.dart`) + `theme/app_colors.dart` (já extraído) |

### Problemas estruturais a resolver

1. **Um único widget para 10 telas.** Impossível navegar, testar ou reaproveitar.
2. **Duplicação massiva.** Header replicado 13×, footer 10× (com o mesmo parágrafo de
   copyright literal em 10 pontos), card de sintoma 12×, card de oferta 7×,
   card de histórico 3×, formulário de cadastro 2× (página + modal), login 2×.
3. **Nenhuma camada de dados.** Todo conteúdo é literal hard-coded ("43 Minutos",
   "QH-42736308", "Dr. Luiza Marques", "R. Roberto Ziemann, 1963") — não existe
   modelo nem fonte de dados.
4. **Nenhuma regra de negócio.** A classificação de risco (Manchester), o cálculo de
   tempo de espera, a elegibilidade à fila preferencial e a política de senha existem
   apenas como pixels e texto solto.
5. **Dados estruturados achatados em string.** O export produziu coisas como
   `'Especialidades:                         Pediatria\n     Doenças Venérias'`
   (linha 5.685) e os 4 passos do ticket como um único texto com `\n` (linha 4.777).
   Precisam voltar a ser `List<String>`.
6. **Não responsivo.** `width: 1440` fixo com posicionamento absoluto quebra em
   qualquer viewport diferente — e o projeto tem targets Android e iOS configurados.
7. **APIs depreciadas.** `Color.withOpacity()` deve virar `.withValues(alpha:)`.

**Estimativa:** após deduplicação e conversão para layout declarativo, as 15.006 linhas
devem convergir para **~3.500–4.000 linhas** distribuídas em ~110 arquivos — agora
incluindo a interatividade que o export não tem.

---

## 2. Mapa do arquivo original → protótipos

Cada bloco abaixo é um filho direto do `Column` dentro de `Header.build()`.
A coluna "Print" indica em qual protótipo do Figma o bloco foi confirmado.

| # | Linhas | Dimensões | Print | Conteúdo | Destino |
|---|---|---|---|---|---|
| 1 | 31–193 | 1440×72 | todos | Barra superior: logo, nav (Início, Hospitais, Farmacias, Triagem, Histórico), "Login" + ícone de perfil + engrenagem | `views/shared/layout/app_header.dart` |
| 2 | 194–265 | 1033×46 | Principal, Triagem, Escolha, Farmácias | Campo de busca + botão de lupa | `views/shared/inputs/search_field.dart` |
| 3 | 266–463 | 1440×394 | todos | Rodapé: "Descrição" + lorem, 2 colunas de links, arte decorativa, barra de copyright com Termos/Privacidade/Cookies | `views/shared/layout/app_footer.dart` |
| 4 | 464–543 | 875×212 | Triagem (*Triagem alerta*) | Toast "Triagem Concluída — recomendamos: Clínica Geral", dispensável (×) | `views/shared/feedback/triage_result_toast.dart` |
| 5 | 544–645 | 875×212 | Triagem (*Emergencia Alerta*) | Toast vermelho "Atenção! Procure um hospital com urgência!", dispensável (×) | `views/shared/feedback/emergency_alert_toast.dart` |
| 6 | 646–2562 | 1440×1346 | **Histórico** | Título + aba "Triagems", carrossel de 3 cards `QH-42736308` (data, médico, tempo, nº sintomas, risco, cidade/UF, descrição, 5 estrelas), setas + dots | `views/pages/history/` |
| 7 | 2563–2698 | 875×212 | Ticket (*Ratreio*) | Card "Sua Posição na Fila: 1" + "Status da Sua Consulta" com barra de progresso 80%, dispensável | `views/shared/cards/queue_status_card.dart` |
| 8 | 2699–2995 | 377×459 | **login** | Card de login sobre foto de fundo: logo, "Bem-Vindo", e-mail, senha, "Esqueceu sua senha?", Entrar, Cadastrar-se | `views/pages/login/` |
| 9 | 2996–3789 | 1440×1433 | **Configurações** | Avatar + "Adicione uma foto", campos de perfil, Visualização (Modo sol/lua, Tamanho da Fonte Aa×3, Acessibilidade ×2), toggle "Aplicação da Lei nº 14.626/2023" com texto explicativo | `views/pages/settings/` |
| 10 | 3790–4252 | 1440×741 | **Cadastro** | Ilustração + form: Nome, Email, toggle "Você utiliza fila preferencial?", CPF \| plano (2 col.), Senha + regra de senha, Repita a senha, Cadastrar | `views/pages/register/` |
| 11 | 4253–5109 | 1440×1580 | **Confirmação de fila** | Banner "Ticket Gerado" + QR + código + download; card do hospital com mapa e endereço; chips Tempo de Espera \| Posição; card "O que fazer agora" (4 passos); Rastrear Minha Fila \| Compartilhar | `views/pages/ticket/` |
| 12 | 5110–6177 | 1440×1889 | **Hospital X** | Voltar + título; foto; ações (favoritar/compartilhar/link); "Localização do Hospital" + mapa + endereço; "Planos que aceitamos" (4 logos); "Unidade: Vila de Hospitais Serena" + espera + ETA; "Sobre o Hospital"; "Médico(s) em Plantão" (2 tiles); Selecionar \| Cancelar | `views/pages/hospitals/hospital_detail_page.dart` |
| 13 | 6178–7641 | 1440×1116 | **Tela Principal** | ⚠️ **É a tela Início.** Busca + "Hospitais Próximos" + 3 cards (nome, distância, espera, planos \| especialidades em 2 colunas + seta →) | `views/pages/home/` |
| 14 | 7642–9472 | 1440×1427 | **Triagem** | Grade de 12 cards de sintoma coloridos por risco + card PRIORITARIO (cadeira de rodas); ⚠️ **legenda de risco (5 faixas + "Tempo 0 mim")**; alerta rosa "Sintomas graves?"; Próximo \| Cancelar | `views/pages/triage/` |
| 15 | 9473–10975 | 1440×1116 | **Escolha Hospitalar** | ⚠️ **Não é o Início.** 3 colunas paralelas — Hospitais \| Clínicas Especializadas \| Postos de Saúdes — 4 tiles cada (nome + espera) | `views/pages/facilities/` |
| 16 | 10976–11121 | 1440×72 | — | Variante do header | consolidar no #1 |
| 17 | 11122–11326 | 1440×72 | — | Variante do header | consolidar no #1 |
| 18 | 11327–11339 | 34×34 | todos | Avatar circular | `views/shared/layout/user_avatar.dart` |
| 19 | 11340–11437 | 326×976 | *nenhum* | Menu lateral (Perfil/Conta, Idioma e Região, Notificações, Temas, Acessibilidade) — **não aparece em nenhum print** | fora da v1 — ver §9 |
| 20 | 11438–11447 | 381×409 | *nenhum* | Placeholder de imagem solto | descartar (resíduo do Figma) |
| 21 | 11448–12339 | 1440×1580 | **Ticket Preferencial** | Idêntico a #11 com "Ticket Preferencial Gerado" e 3 Minutos de espera | mesma view de #11 com `isPriority` |
| 22 | 12340–12661 | 1440×741 | **login** | Versão página do #8 | consolidar em `views/pages/login/` |
| 23 | 12662–12670 | — | — | Nota de design: "cadastrar pelo plano ou gov" | descartar (registrar em §9) |
| 24 | 12671–13108 | 922×491 | — | Modal "Aplicação da fila prefencial" — mesmo form do #10 | `views/shared/feedback/priority_queue_form_dialog.dart` |
| 25 | 13109–14827 | 1440×1635 | **Farmacias** | Busca; chips de filtro removíveis (Bulas de A-Z, Super Ofertas, Renite, Ofertas); carrossel "Xaropes para Gripe" (4 cards); carrossel "Ofertas Imperdíveis" (3 cards com badge −10% e "Gerar código de desconto"); setas + dots | `views/pages/pharmacy/` |
| 26 | 14828–15006 | 456×681 | — | Modal jurídico Lei 10.048/2000 + 14.626/2023, "Quem tem direito?", Aceitar | `views/shared/feedback/priority_law_dialog.dart` |

### ⚠️ Correções que os prints trouxeram

1. **Bloco #13 é a tela Início ("Tela Principal")**, não uma listagem secundária.
   Rota `/` = Hospitais Próximos.
2. **Bloco #15 é a "Escolha Hospitalar"** (rota `/hospitais`), com **três colunas
   paralelas** — não abas, como eu havia suposto.
3. **A legenda de risco pertence à Triagem** (bloco #14), não ao Início.
4. **Login e Cadastro têm foto de fundo full-bleed**; os blocos #8/#22 são o cartão
   sobreposto. Cadastro tem ilustração lateral.
5. **Os blocos #19, #20 e #23 não têm correspondência em nenhum print** — são resíduos.

### Telas finais (10 rotas)

| Rota | Tela | Bloco |
|---|---|---|
| `/login` | Login | #8 + #22 |
| `/cadastro` | Cadastro | #10 |
| `/` | Início — Hospitais Próximos | #13 |
| `/hospitais` | Escolha Hospitalar | #15 |
| `/hospitais/:id` | Detalhe do Hospital | #12 |
| `/triagem` | Triagem | #14 |
| `/ticket` | Ticket (normal \| preferencial) | #11 + #21 |
| `/historico` | Histórico | #6 |
| `/farmacias` | Farmácias | #25 |
| `/configuracoes` | Configurações | #9 |

Overlays (não são rotas): `triage_result_toast`, `emergency_alert_toast`,
`queue_status_card` (Rastreio), `priority_law_dialog`, `priority_queue_form_dialog`.

---

## 3. Arquitetura escolhida

### 3.1 MVC adaptado ao Flutter

Flutter não tem MVC nativo; a adaptação padrão e a que será usada aqui é:

| Camada MVC | No Flutter | Responsabilidade | Pode depender de |
|---|---|---|---|
| **Model** | classes Dart imutáveis + `enum` | dados e invariantes de domínio | nada (Dart puro) |
| **View** | `StatelessWidget` / `StatefulWidget` | renderizar estado e emitir intenções do usuário | Model, Controller |
| **Controller** | `ChangeNotifier` | estado da tela, orquestração, tratamento de erro | Model, Service, Repository |

Duas camadas de apoio completam o desenho e são o que efetivamente viabiliza os
princípios SOLID:

| Camada | Responsabilidade |
|---|---|
| **Service** | regra de negócio pura e reutilizável (triagem, fila preferencial, tempo de espera, cupom) |
| **Repository** | acesso a dados atrás de uma abstração (mock hoje, HTTP depois) |

### 3.2 Regra de dependência

```
View  ──▶  Controller  ──▶  Service  ──▶  Repository (contrato)
  │            │                              ▲
  └────────────┴──────▶  Model  ◀─────────────┘
                                          Repository (mock | remote)
```

Regras invioláveis:

- **View nunca** importa `repositories/` ou `services/`.
- **Model nunca** importa `package:flutter/material.dart` — exceto `RiskLevel`, que
  carrega a cor da faixa (decisão consciente: a cor *é* parte do protocolo).
- **Controller nunca** importa widgets nem usa `BuildContext` para lógica.
- **Repository nunca** conhece Controller ou View.

### 3.3 Aplicação dos princípios SOLID

| Princípio | Aplicação concreta neste projeto |
|---|---|
| **S** — Single Responsibility | A classe `Header` de 15k linhas é quebrada por eixo de mudança: `AppHeader` só desenha a barra; `TriageService` só classifica risco; `TriageController` só coordena a tela; `HospitalRepository` só busca unidades. Um arquivo, um motivo para mudar. |
| **O** — Open/Closed | `RiskLevel` é um `enum` com rótulo, minutos e cor: adicionar uma faixa não altera nenhuma view. `HorizontalCarousel<T>` serve Farmácias e Histórico sem edição. `FacilityType` estende a Escolha Hospitalar de 3 para N colunas sem tocar na tela. |
| **L** — Liskov Substitution | `MockHospitalRepository` e `RemoteHospitalRepository` implementam `HospitalRepository` com o mesmo contrato de erros (`Failure`) e de nulidade. Trocar um pelo outro não quebra o controller — é o que permite rodar a UI hoje sem backend. |
| **I** — Interface Segregation | Sete contratos pequenos e focados (`AuthRepository`, `HospitalRepository`, `QueueRepository`, `TriageRepository`, `HistoryRepository`, `PharmacyRepository`, `SettingsRepository`) em vez de um `ApiRepository` monolítico. `PharmacyController` não é forçado a conhecer métodos de triagem. |
| **D** — Dependency Inversion | Controllers recebem **abstrações** por construtor, nunca instanciam implementações. Isso torna cada controller testável com um fake, sem rede e sem widget. |

---

## 4. Estrutura de diretórios

```
primeiro_app/
├── ARQUITETURA.md                  ← este documento
├── docs/
│   ├── figma_export_original.dart  ← projeto/index.html preservado como referência
│   └── prototipos/                 ← prints do Figma
├── assets/
│   ├── images/                     ← ver inventário no §6
│   ├── logos/                      ← SUS, Clinipam, Unimed, Lev Med, QueueHealth
│   └── icons/
└── lib/
    ├── main.dart                   ← só bootstrap: runApp(QueueHealthApp())
    ├── app.dart                    ← MaterialApp, tema, rotas, injeção de dependências
    │
    ├── core/                       ← transversal, sem dependência de feature
    │   ├── theme/
    │   │   ├── app_colors.dart         (já existe)
    │   │   ├── app_typography.dart     Lato · Montserrat · Noto Sans · IBM Plex Serif
    │   │   ├── app_dimens.dart         espaçamentos, raios, sombras, breakpoints
    │   │   └── app_theme.dart          ThemeData claro/escuro
    │   ├── routes/
    │   │   ├── app_routes.dart         constantes das 10 rotas
    │   │   └── app_router.dart         onGenerateRoute
    │   ├── constants/
    │   │   ├── app_strings.dart        textos PT-BR centralizados (base p/ i18n)
    │   │   └── app_assets.dart         caminhos de assets
    │   ├── utils/
    │   │   ├── formatters.dart         duração, moeda BRL, data, CPF
    │   │   └── validators.dart         e-mail, CPF, senha (regra do §5.4)
    │   ├── extensions/
    │   │   └── context_extensions.dart atalhos de tema e breakpoint
    │   └── errors/
    │       └── failures.dart           Failure e subtipos
    │
    ├── models/                     ← M
    │   ├── user.dart
    │   ├── health_plan.dart            nome + logo
    │   ├── specialty.dart
    │   ├── facility_type.dart          enum: hospital · clínica especializada · posto
    │   ├── hospital.dart               nome, unidade, cidade/UF, endereço, distância,
    │   │                               espera, ETA, planos, especialidades, médicos,
    │   │                               fotos, sobre, tipo
    │   ├── doctor.dart                 nome, foto, List<Specialty>
    │   ├── symptom.dart                nome, especialidade sugerida, RiskLevel
    │   ├── risk_level.dart             enum Manchester: azul/verde/amarelo/laranja/vermelho
    │   ├── triage_result.dart          sintomas, risco final, especialidade, isEmergency
    │   ├── queue_ticket.dart           código, posição, espera, isPriority, QR, passos
    │   ├── history_entry.dart          código, data, médico, espera, nº sintomas,
    │   │                               risco, cidade/UF, descrição, avaliação
    │   ├── pharmacy_offer.dart         produto, preço, desconto, farmácia, imagem, cupom
    │   ├── priority_eligibility.dart   categorias da Lei 10.048/2000
    │   └── accessibility_settings.dart tema, escala de fonte (3), Libras, Lei 14.626
    │
    ├── repositories/
    │   ├── contracts/
    │   │   ├── auth_repository.dart
    │   │   ├── hospital_repository.dart
    │   │   ├── queue_repository.dart
    │   │   ├── triage_repository.dart
    │   │   ├── history_repository.dart
    │   │   ├── pharmacy_repository.dart
    │   │   └── settings_repository.dart
    │   ├── mock/                       ← fase 1: dados extraídos do Figma
    │   │   └── (uma implementação por contrato)
    │   └── remote/                     ← fase 2: HTTP (mesmos contratos)
    │
    ├── services/
    │   ├── triage_service.dart         sintomas → RiskLevel + especialidade
    │   ├── priority_queue_service.dart elegibilidade legal → prioridade
    │   ├── wait_time_service.dart      posição + risco → espera e ETA ("chegará 12:47")
    │   ├── ticket_code_service.dart    geração de código QH-XXXXXXXX
    │   └── coupon_service.dart         "Gerar código de desconto"
    │
    ├── controllers/                ← C
    │   ├── session_controller.dart     usuário logado (global)
    │   ├── settings_controller.dart    tema, fonte, acessibilidade, Lei (global)
    │   ├── auth_controller.dart        login + cadastro
    │   ├── home_controller.dart
    │   ├── facilities_controller.dart
    │   ├── hospital_detail_controller.dart
    │   ├── triage_controller.dart
    │   ├── ticket_controller.dart
    │   ├── history_controller.dart
    │   └── pharmacy_controller.dart
    │
    └── views/                      ← V
        ├── shared/
        │   ├── layout/
        │   │   ├── app_shell.dart          header + conteúdo + footer
        │   │   ├── app_header.dart
        │   │   ├── app_footer.dart
        │   │   ├── footer_link_columns.dart
        │   │   ├── copyright_bar.dart
        │   │   ├── user_avatar.dart
        │   │   ├── auth_background.dart    foto full-bleed do login/cadastro
        │   │   └── page_title_bar.dart     voltar (←) + título
        │   ├── inputs/
        │   │   ├── search_field.dart       campo + botão de lupa
        │   │   ├── labeled_text_field.dart
        │   │   ├── primary_button.dart
        │   │   ├── outline_button.dart
        │   │   ├── app_switch.dart
        │   │   ├── icon_action_button.dart favoritar/compartilhar/link/download/seta
        │   │   ├── removable_filter_chip.dart
        │   │   ├── star_rating.dart
        │   │   └── icon_option_group.dart  modo, tamanho de fonte, acessibilidade
        │   ├── cards/
        │   │   ├── hospital_card.dart       Início (com painel de especialidades)
        │   │   ├── facility_wait_tile.dart  Escolha Hospitalar
        │   │   ├── risk_level_chip.dart
        │   │   ├── risk_legend.dart         5 faixas + "Tempo 0 mim"
        │   │   ├── symptom_card.dart        borda colorida por risco
        │   │   ├── priority_card.dart       PRIORITARIO + cadeira de rodas
        │   │   ├── history_card.dart
        │   │   ├── product_card.dart        carrossel Xaropes
        │   │   ├── offer_card.dart          badge −10% + botão de cupom
        │   │   ├── doctor_tile.dart
        │   │   ├── plan_logo_strip.dart
        │   │   ├── location_card.dart       mapa + endereço
        │   │   ├── ticket_banner.dart       QR + código + download
        │   │   ├── next_steps_card.dart     "O que fazer agora" (4 passos)
        │   │   ├── wait_position_chips.dart espera + posição
        │   │   └── queue_status_card.dart   progresso 80%
        │   ├── common/
        │   │   └── horizontal_carousel.dart seta (›) + paginação por dots
        │   └── feedback/
        │       ├── triage_result_toast.dart
        │       ├── emergency_alert_toast.dart
        │       ├── priority_law_dialog.dart
        │       ├── priority_queue_form_dialog.dart
        │       ├── loading_view.dart
        │       └── error_view.dart
        └── pages/
            ├── login/login_page.dart
            ├── register/register_page.dart
            ├── home/home_page.dart
            ├── facilities/facilities_page.dart
            ├── hospitals/hospital_detail_page.dart
            ├── triage/triage_page.dart
            ├── ticket/ticket_page.dart
            ├── history/history_page.dart
            ├── pharmacy/
            │   ├── pharmacy_page.dart
            │   └── widgets/offer_section.dart
            └── settings/
                ├── settings_page.dart
                └── widgets/visualization_section.dart
```

---

## 5. Regras de negócio a extrair do design

O export contém regras implícitas nos pixels. Elas passam a viver em `services/`.

### 5.1 Classificação de risco (Protocolo de Manchester)

Da legenda na tela **Triagem** (linhas 9.175–9.464):

| Faixa | Rótulo no design | Tempo-alvo | Cor |
|---|---|---|---|
| Azul | NÃO URGENTE | 240 min | `#6EB6E8` |
| Verde | POUCO URGENTE | 120 min | `#AADA77` |
| Amarelo | URGENTE | 60 min | `#EAE677` |
| Laranja | MUITO URGENTE | 30 min | `#E8B965` |
| Vermelho | EMERGÊNCIA | 0 min | `#EF4848` |

Cada card de sintoma carrega a cor da sua faixa. A triagem agrega os sintomas
selecionados e o risco resultante decide entre `triage_result_toast` (Clínica Geral)
e `emergency_alert_toast` ("Procure um hospital com urgência!").

→ `models/risk_level.dart` + `services/triage_service.dart`.

### 5.2 Fila preferencial (Lei nº 10.048/2000, alterada pela Lei nº 14.626/2023)

Categorias do modal (linhas 14.828–15.006):

- Pessoas com deficiência e Transtorno do Espectro Autista (TEA)
- Idosos (≥ 60 anos)
- Pessoas com mobilidade reduzida, obesos e gestantes
- Lactantes e pessoas acompanhadas por crianças de colo
- Doadores de sangue (comprovante válido por 120 dias)

Essa regra decide o card PRIORITARIO na Triagem e a variante do ticket
("Ticket Preferencial Gerado", 3 min em vez de 43 min).

→ `models/priority_eligibility.dart` + `services/priority_queue_service.dart`.

### 5.3 Tempo de espera e ETA

Design mostra "43 Minutos", "2 Horas", "5 Horas", "3 Minutos" e
"Baseado em medidas reais você chegará 12:47".
→ `services/wait_time_service.dart` + `core/utils/formatters.dart`.

### 5.4 Política de senha

Texto literal na linha 4.172: *"A senha precisa de uma letra maiuscula, caractere
especial e numeros"* → `core/utils/validators.dart` (com a grafia corrigida em
`AppStrings`).

### 5.5 Toggle da Lei nº 14.626/2023 (Configurações)

Da linha 3.777: ativar/desativar faz o sistema aplicar (ou não) as regras e validações
da lei nos processamentos. → flag em `accessibility_settings.dart`, consumida por
`priority_queue_service.dart`.

---

## 6. Inventário de assets

Os 57 `placehold.co` do export mapeiam para estes assets reais:

| Placeholder | Qtd | Asset |
|---|---|---|
| `238x78` | 2 | logo QueueHealth (login/cadastro) |
| `34x34` | 2 | avatar do usuário no header |
| `24x29` | 13 | ícone decorativo do header |
| `403x330` | 10 | arte de linha do rodapé |
| `535x231`, `535x243` | 3 | mapa do hospital |
| `545x338` | 1 | foto do hospital |
| `190x190` | 2 | fotos dos médicos |
| `188x188` | 2 | QR Code do ticket |
| `138x40`, `114x40`, `61x40` | 4 | logos dos planos (SUS, Clinipam, Unimed, Lev Med) |
| `296x161` | 4 | imagens dos produtos (carrossel) |
| `391x213` | 3 | imagens das ofertas |
| `38x38` | 3 | ícone da farmácia |
| `92x86` | 1 | placeholder do avatar em Configurações |
| `404x331`, `381x409` | 2 | resíduos sem uso confirmado |

Faltam nos prints, mas são necessários: **foto de fundo** do login/cadastro e a
**ilustração** do cadastro/banner do ticket (seta verde + relógio com check).

---

## 7. Convenções de código

1. **Nomes de arquivo** em `snake_case`; um tipo público por arquivo.
2. **Widgets** com construtor `const` sempre que possível e `super.key`.
3. **Models** imutáveis: campos `final`, construtor `const`, `copyWith`,
   `fromJson`/`toJson`, `==`/`hashCode`.
4. **Sem strings literais na View** — tudo via `AppStrings`.
5. **Sem cores literais na View** — tudo via `AppColors` / `Theme.of(context)`.
6. **Sem números mágicos de layout** — usar `AppDimens`.
7. Substituir `withOpacity()` por `withValues(alpha:)`.
8. **Layout declarativo:** `Column`/`Row`/`Wrap`/`Flex` no lugar de `Stack`+`Positioned`.
   `Positioned` só onde há sobreposição real (badge −10%, avatar sobre foto, toasts).
9. **Listas repetidas** viram `ListView.builder` / `GridView.builder` sobre dados
   do repositório — nunca 12 cards copiados.
10. **Carrosséis** usam um único `HorizontalCarousel<T>` genérico.
11. **Responsividade:** breakpoints em `AppDimens`; o design de 1440px é o layout
    *desktop/web*, com adaptação para tablet e mobile.

---

## 8. Plano de execução

| Fase | Escopo | Entregável |
|---|---|---|
| **0** | Saneamento: mover `projeto/index.html` → `docs/figma_export_original.dart`; limpar `main.dart`; declarar fontes e assets no `pubspec.yaml`; criar `app.dart` | projeto compila com tela em branco |
| **1** | `core/` completo: tipografia, dimensões, tema claro/escuro, rotas, strings, formatters, validators | design system utilizável |
| **2** | `models/` + `services/` | domínio testável, sem UI |
| **3** | `repositories/contracts/` + `repositories/mock/` com todos os dados do Figma | app alimentado por dados de mock |
| **4** | `views/shared/` — layout, 9 inputs, 16 cards, carrossel, 4 overlays | biblioteca de componentes |
| **5** | Telas + controllers, na ordem: Login → Cadastro → Início → Escolha Hospitalar → Detalhe → Triagem → Ticket → Histórico → Farmácias → Configurações | app navegável |
| **6** | Modais, navegação completa, `SessionController` e `SettingsController` globais (tema, fonte, acessibilidade, Lei 14.626) | fluxo ponta a ponta |
| **7** | Testes unitários de services e controllers; `flutter analyze` limpo | base estável |

Cada fase termina com `flutter analyze` sem erros e o app rodando.

---

## 9. Decisões pendentes

| # | Decisão | Recomendação |
|---|---|---|
| 1 | Gerência de estado | `provider` + `ChangeNotifier` — mapeia 1:1 no "Controller" do MVC e tem baixa curva de aprendizado |
| 2 | Plataforma-alvo primária | Design é 1440px (web/desktop). Definir se mobile é obrigatório na v1 ou entra depois |
| 3 | Navegação | Rotas nomeadas com `onGenerateRoute` (suficiente, sem dependência extra) |
| 4 | Fontes | `google_fonts` (já é dependência) em vez de baixar os `.ttf` |
| 5 | Backend | Mock na v1; contratos já preparados para HTTP na v2 |
| 6 | Bloco #19 (menu lateral de Configurações) | Não aparece em nenhum print. Descartar da v1 ou é uma tela ainda não prototipada? |
| 7 | Nota "cadastrar pelo plano ou gov" (bloco #23) | Login social/gov.br é escopo da v1? |
| 8 | Aba "Triagems" no Histórico | Haverá outras abas (ex: Consultas, Tickets)? |
| 9 | Mapa do hospital | Imagem estática (como no print) ou mapa real (`google_maps_flutter`)? |

---

## 10. Checklist de migração por tela

- [ ] Login (blocos #8, #22)
- [ ] Cadastro (blocos #10, #24)
- [ ] Início — Hospitais Próximos (bloco #13)
- [ ] Escolha Hospitalar (bloco #15)
- [ ] Detalhe do Hospital (bloco #12)
- [ ] Triagem + legenda de risco (bloco #14, toasts #4 e #5)
- [ ] Ticket / Ticket Preferencial (blocos #11, #21, rastreio #7)
- [ ] Histórico (bloco #6)
- [ ] Farmácias (bloco #25)
- [ ] Configurações (bloco #9)
- [ ] Modal Lei da fila preferencial (bloco #26)
