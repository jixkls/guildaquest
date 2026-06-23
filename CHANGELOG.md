# Changelog — GuildaQuest

## 2026-06-21 — Tela da guilda com abas e atalhos em Bento

Reorganização da tela principal (`screens/home/home_screen.dart`):

- **Abas** (`TabBar`): **Painel** (os stat cards do dashboard) e **Atalhos**
  (as ações rápidas), separando visão geral de ações.
- **Atalhos em layout Bento** — grade assimétrica de tiles com cor de acento:
  tile-herói "Montar Expedição" (alto), "Novo Aventureiro" e "Nova Missão"
  empilhados ao lado, e "Bestiário" + "Taverna" largos embaixo. Cada tile é um
  `Material` + `InkWell` (`_BentoTile`) com ícone, rótulo e borda na cor de
  acento; o herói tem ícone grande + subtítulo.
- **Nota:** o dashboard agora usa um `GridView` rolável (lazy) dentro da aba; o
  teste de navegação passou a verificar um card visível ("Aventureiros") e a
  aba "Atalhos" em vez do antigo título "Painel da Guilda" (removido).

## 2026-06-21 — Ícones de monstro por dificuldade

Os monstros agora têm **ícone e cor conforme a faixa de perigo** (derivada do
Challenge Rating), em vez do mesmo `bug_report` genérico para todos.

- **Faixas** (`ExpeditionCalculator.monsterDifficultyTier`, lógica pura):
  `Desconhecido` (CR ≤ 0) · `Inofensivo` (< 1) · `Comum` (1–4) ·
  `Perigoso` (5–10) · `Mortal` (≥ 11).
- **Ícone + cor** centralizados em `AppTheme.monsterIcon(cr)` e
  `AppTheme.monsterDifficultyColor(cr)` (mesmo padrão de `classIcon` /
  `difficultyColor`): `?` cinza → 🐛 verde → 🐾 âmbar → 🔥 laranja → ⛔ vermelho.
- **Aplicado em:** bestiário (avatar da lista), detalhe do monstro (ícone Hero +
  selo de perigo), histórico de expedições e seletor de monstro do formulário.
- **Limitação documentada:** a listagem da API D&D 5e só devolve nome/índice
  (CR 0), então **online** a lista mostra `Desconhecido` até abrir o detalhe (que
  busca o CR real). **Offline** (fallback) e no detalhe os tiers reais aparecem.
- **Testes:** faixas de CR em `expedition_calculator_test.dart` e mapeamento
  ícone/cor em `monster_icon_test.dart`.

## 2026-06-21 — Perfil do aventureiro, acabamento e entrega

### Funcionalidades

- **Login e perfil de aventureiro** (`screens/adventurer_profile/`) — tela de
  acesso individual e perfil com barra de XP, atributos, ouro e missões
  concluídas.
- **Retrato do aventureiro** — escolha de foto da galeria via `image_picker`,
  persistida em `Adventurer.photoPath` (novo campo, com `copyWith` por sentinela
  para distinguir "não fornecido" de `null` explícito).
- **Aceitar / recusar expedições** pelo perfil — novo campo
  `Expedition.acceptedAdventurerIds`; recusar remove o aventureiro do grupo e
  dos aceites.

### Acabamento e entrega

- **Permissão de fotos no iOS** — `NSPhotoLibraryUsageDescription` adicionada ao
  `Info.plist` (o Android já declarava `READ_MEDIA_IMAGES`); sem ela o
  `image_picker` quebrava ao abrir a galeria no iOS.
- **README** reescrito com descrição do app, como executar, credenciais demo,
  funcionalidades e arquitetura (antes era o boilerplate do Flutter).
- **`description` do `pubspec.yaml`** atualizada.
- **Ícone do app** — `flutter_launcher_icons` configurado; basta colocar o PNG
  em `assets/icon/app_icon.png` e rodar `dart run flutter_launcher_icons`
  (instruções em `assets/icon/README.md`).
- **Testes das features novas** (`test/profile_feature_test.dart`) — retrato
  (round-trip e semântica do `copyWith`) e fluxo de aceitar/recusar expedição.

## 2026-06-12 — Revisão geral: correções, refatoração e suíte de testes

Revisão de todo o código com duas correções de lógica, extração de
duplicações e uma suíte de testes real (37 testes; antes havia só um
placeholder).

### Correções de lógica

1. **Recompensa aplicada sobre dados desatualizados** — na vitória, o prêmio
   era aplicado sobre a cópia do aventureiro congelada dentro da expedição;
   se ele tivesse evoluído em outra expedição nesse meio-tempo, o progresso
   era sobrescrito. Agora o histórico busca o estado **atual** no repositório
   (`AdventurerRepository.getById`, novo) e premia esse.
2. **Expedição reaberta era um beco sem saída** — ela nascia sem grupo e não
   havia como adicionar aventureiros, só "iniciar" vazia e batalhar com 5% de
   chance. Agora o card de expedição pendente sem grupo mostra **"Montar
   grupo"**, que abre o formulário de expedição em modo reaberta: missão,
   monstro e recompensa (já aumentada em 1.5×) ficam fixos, o usuário escolhe
   o novo grupo e a mesma expedição é atualizada com os cálculos refeitos.
   O botão "Iniciar expedição" só aparece quando há grupo.

### Manutenibilidade

- **Constantes de status** — novo `ExpeditionStatus` em
  `lib/models/expedition.dart` (`pending`/`inProgress`/`concluded`/`failed`
  com os mesmos valores persistidos); substitui as strings soltas em
  histórico, home, perfil, repositório e filtros.
- **Regras da guilda centralizadas** — `ExpeditionCalculator` agora declara
  `maxPartySize` (4), `reopenRewardMultiplier` (1.5), `titheRate` (10%) e
  `funeralCostPerMember` (25), com os helpers `tithe()`, `funeralCost()` e
  `reopenedReward()`. Os números mágicos espalhados nas telas e no
  repositório de expedições foram trocados por essas referências.
- **Duplicações extraídas:**
  - `AppTheme.classIcon()` — o switch de ícone por classe existia em 3 telas.
  - `lib/widgets/color_badge.dart` — o selo colorido (status/risco/
    dificuldade) estava implementado 3 vezes.
  - `lib/widgets/filter_chip_row.dart` — a linha de ChoiceChips de filtro
    estava implementada 3 vezes (histórico, missões, ranking).
- **Histórico reorganizado** — `_battle` foi dividido em `_applyVictory` e
  `_applyDefeat`, mais curtos e testáveis de ler.
- **Padronização pt-BR** — textos em pt-PT no perfil e na escolha de
  personagem ("equipa", "Escolhe o teu", "Aceite") foram uniformizados.

### Testes (novos)

- `test/expedition_calculator_test.dart` — todas as fórmulas da proposta
  (poder, peso, desafio, chance com limites 5–95%, risco, divisão de
  recompensa), regras da guilda e progressão com level-up em cascata.
  Os exemplos numéricos das seções 6.1 e 6.5 da proposta viraram casos de
  teste literais.
- `test/recruit_generator_test.dart` — 200 candidatos gerados são sempre
  válidos (classe, nível 1–6, stats positivos), ids únicos e custo = poder×2.
- `test/models_test.dart` — faixas dos títulos honorários e ida-e-volta de
  JSON de todos os modelos (Adventurer, Quest, Monster, Expedition,
  ChronicleEntry).
- `test/repositories_test.dart` — cofre (saldo inicial, ganhar/gastar,
  recusa por saldo, `spendUpTo` sem negativo, persistência), crônicas
  (ordem, limite de 100) e favoritos (toggle + persistência), usando
  SharedPreferences mockado.
- `test/widget_test.dart` — substituiu o placeholder por 4 testes do fluxo
  de login: campos vazios, senha curta, credenciais erradas (erro sem
  navegar) e login correto chegando ao painel.

### Verificação

- `flutter analyze`: sem issues.
- `flutter test`: 37 testes, todos passando.

## 2026-06-12 — Taverna, Cofre da Guilda e Crônicas

Três sistemas novos inventados em cima do tema medieval da proposta, fechando
um ciclo de economia: as expedições alimentam o cofre da guilda, o cofre
financia novas contratações na taverna, e tudo vira história nas crônicas.

### 🍺 Taverna do Javali Dourado (recrutamento)

- **Novo arquivo:** `lib/core/utils/recruit_generator.dart` — gerador de
  candidatos aleatórios: 24 nomes + 16 epítetos medievais ("Borin,
  Quebra-Escudos"), classe sorteada com stats base por classe, nível 1–6 com
  crescimento igual ao do level-up e variação aleatória. Custo de
  contratação = poder × 2.
- **Novo arquivo:** `lib/screens/tavern/tavern_screen.dart` — rota
  `/tavern`. Mostra 3 candidatos com nome, título, classe, stats e custo.
  **Recrutar** debita o cofre da guilda e salva o aventureiro no repositório
  normal (aparece nas listas, expedições e ranking). **"Rodada (10 ouro)"**
  renova os candidatos. Botões desabilitam sem saldo.

### 💰 Cofre da Guilda (economia)

- **Novo arquivo:** `lib/data/local/guild_treasury_repository.dart` —
  singleton persistido em SharedPreferences (chave `guild_treasury`),
  saldo inicial de 300 de ouro. Métodos `earn`, `spend` (falha se
  insuficiente) e `spendUpTo` (não deixa o cofre negativo).
- **Integração com batalhas**
  (`lib/screens/expeditions/expedition_history_screen.dart`):
  - Vitória: a guilda recebe **dízimo de 10%** da recompensa total.
  - Derrota: a guilda paga **ritos fúnebres** de 25 de ouro por aventureiro
    caído (limitado ao saldo).
- **Dashboard** (`lib/screens/home/home_screen.dart`): novo card "Cofre da
  guilda" (com count-up) e atalho rápido para a Taverna.

### 📜 Crônicas da Guilda (diário de eventos)

- **Novos arquivos:** `lib/models/chronicle_entry.dart` e
  `lib/data/local/chronicle_repository.dart` — eventos com tipo, texto e
  data, persistidos em SharedPreferences (chave `chronicles`, máximo de 100
  entradas, mais recentes primeiro).
- **Novo arquivo:** `lib/screens/chronicles/chronicle_screen.dart` — rota
  `/chronicles`, linha do tempo com ícone/cor por tipo de evento e
  data formatada.
- **Eventos registrados automaticamente:**
  - Expedição lançada (`expedition_form_screen.dart`) — quem partiu, para
    qual missão, contra qual monstro e com qual chance.
  - Vitória — grupo, monstro, missão e dízimo recebido.
  - Derrota — caídos, ritos fúnebres pagos e contrato reaberto.
  - Level-up — aventureiro e novo nível após a vitória.
  - Contratação na taverna (`tavern_screen.dart`) — nome, classe e custo.

### 🎖 Títulos honorários

- **Alterado:** `lib/models/adventurer.dart` — novo getter `title`: Novato
  (nível 1–2), Aventureiro (3–5), Veterano (6–9), Herói (10–14), Lenda (15+).
  Exibido no ranking e nos cards da taverna.

### Ajustes

- **Alterado:** `lib/widgets/app_drawer.dart` — itens "Taverna" e
  "Crônicas"; o menu virou `ListView` para rolar em telas pequenas.
- **Alterado:** `lib/main.dart` — rotas `/tavern` e `/chronicles`, init dos
  novos repositórios.

### Verificação

- `flutter analyze`: sem issues.
- `flutter test`: todos os testes passam.

## 2026-06-12 — Animações (Prioridade 3 do backlog da proposta)

Animações simples usando apenas widgets nativos do Flutter (implícitas,
`TweenAnimationBuilder` e `Hero`) — sem pacotes novos e sem
`AnimationController` manual, para manter o código explicável.

### 🎲 Dado da batalha girando

- **Alterado:** `lib/widgets/battle_dialog.dart` — o círculo do dado gira
  (`AnimatedRotation`, um quarto de volta por tick) enquanto os números
  sorteiam, termina o giro "em pé", e o resultado final dá um "pop" elástico
  (`AnimatedScale` com `Curves.elasticOut`).

### 🔢 Contadores animados no dashboard

- **Alterado:** `lib/widgets/stat_card.dart` — quando o valor é numérico, o
  card conta de 0 até o total em ~0,7s (`TweenAnimationBuilder<int>`). A API
  do widget não mudou; valores não numéricos continuam estáticos.

### 📜 Entrada escalonada nas listas

- **Novo arquivo:** `lib/widgets/fade_slide_in.dart` — widget reutilizável:
  o item surge com fade enquanto desliza de baixo para cima, com atraso de
  50ms × índice (limitado aos 10 primeiros itens).
- **Alterado:** listas de aventureiros, missões, histórico de expedições e
  ranking agora envolvem cada card com `FadeSlideIn`. Nas telas com filtro,
  a `key` inclui o filtro ativo para a animação reiniciar ao trocar de chip.

### 📊 Análise da expedição animada

- **Alterado:** `lib/screens/expeditions/expedition_form_screen.dart` —
  - A seção "Análise da Expedição" entra/sai com fade e ajuste suave de
    altura (`AnimatedSize` + `AnimatedSwitcher`) em vez de aparecer de golpe.
  - Nova barra de progresso da chance de sucesso que desliza até o valor
    atual e usa a cor do nível de risco (`TweenAnimationBuilder` +
    `LinearProgressIndicator`).
  - O chip de risco muda de cor com transição (`AnimatedContainer`).

### 🐉 Hero do monstro e transição de telas

- **Alterado:** `lib/screens/bestiary/bestiary_screen.dart` e
  `monster_detail_screen.dart` — o ícone do monstro voa da lista para a tela
  de detalhes (`Hero` com tag `monster-<index>`).
- **Alterado:** `lib/core/theme/app_theme.dart` — `pageTransitionsTheme` com
  `FadeUpwardsPageTransitionsBuilder` para navegação suave entre telas
  (Cupertino no iOS).

### Verificação

- `flutter analyze`: sem issues.
- `flutter test`: todos os testes passam.

## 2026-06-12 — Extras da proposta: batalha, ranking, favoritos e filtros

Quatro funcionalidades novas, todas tiradas das listas de "extras recomendados"
e "diferenciais" da proposta inicial (`guildaquest_projeto_flutter.md`).
A arquitetura existente foi mantida: repositórios singleton com
SharedPreferences + `setState` simples, sem gerenciador de estado externo.

### ⚔ Resolução de batalha por rolagem de dado

Antes, o desfecho de uma expedição "Em andamento" era escolhido manualmente
pelos botões "→ Concluída" e "Falhou ☠" — a chance de sucesso calculada era
apenas informativa. Agora a fórmula decide o resultado de verdade:

- **Novo arquivo:** `lib/widgets/battle_dialog.dart` — diálogo que rola um
  dado de 1 a 100 com animação (~1,5s de suspense) contra a chance de sucesso
  da expedição. Rolagem ≤ chance = vitória. Após rolar, não dá para fechar o
  diálogo sem aplicar o resultado (sem "roubar" a rolagem).
- **Alterado:** `lib/screens/expeditions/expedition_history_screen.dart` —
  - Expedição "Pendente" tem o botão **Iniciar expedição**.
  - Expedição "Em andamento" tem o botão **Resolver batalha**, que abre o
    diálogo de rolagem.
  - Vitória: aplica XP/ouro/level-up a cada aventureiro (lógica já existente
    em `ExpeditionCalculator.applyExpeditionReward`) e marca "Concluída".
  - Derrota: chama o fluxo já existente `ExpeditionRepository.handleFailure`
    (aventureiros morrem, missão reabre com +50% de recompensa).
  - Um `SnackBar` resume o desfecho.
  - Os botões manuais de concluir/falhar foram removidos (substituídos pela
    batalha).

### 🏆 Ranking de aventureiros (extra nº 2 da proposta)

- **Novo arquivo:** `lib/screens/ranking/ranking_screen.dart` — lista os
  aventureiros ordenados por critério selecionável em chips: **Poder**
  (padrão), **Nível** ou **Ouro**. Os três primeiros recebem troféu de ouro,
  prata e bronze; os demais mostram a posição numérica.
- **Alterado:** `lib/main.dart` — rota `/ranking` registrada.
- **Alterado:** `lib/widgets/app_drawer.dart` — item "Ranking" no menu
  lateral, entre Missões e Bestiário.

### ⭐ Favoritar monstros (extra nº 4 da proposta)

- **Novo arquivo:** `lib/data/local/favorite_monster_repository.dart` —
  singleton que persiste os índices dos monstros favoritados em
  SharedPreferences (chave `favorite_monsters`), seguindo o padrão dos demais
  repositórios. Inicializado no `main()`.
- **Alterado:** `lib/screens/bestiary/bestiary_screen.dart` — botão de
  estrela em cada item da lista para favoritar/desfavoritar, e ação na AppBar
  que alterna entre "todos" e "apenas favoritos" (com estado vazio próprio
  quando não há favoritos).
- **Alterado:** `lib/screens/bestiary/monster_detail_screen.dart` — estrela
  de favoritar na AppBar da tela de detalhes.

### 🗡 Filtro por dificuldade nas missões (extra nº 3 da proposta)

- **Alterado:** `lib/screens/quests/quest_list_screen.dart` — linha de
  `ChoiceChip`s (Todas, Fácil, Média, Difícil, Lendária) acima da lista,
  usando as cores de dificuldade já definidas em `AppTheme.difficultyColor`.
  Estado vazio específico quando o filtro não encontra missões.

### Verificação

- `flutter analyze`: sem issues.
- `flutter test`: todos os testes passam.
