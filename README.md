# GuildaQuest

App Flutter de gestão de uma **guilda de aventureiros** medieval. Você administra
aventureiros, publica missões, consulta o bestiário (via API pública de D&D 5e),
monta expedições com cálculo automático de risco e recompensa, resolve a batalha
na rolagem do dado e acompanha tudo pelo histórico e pelas crônicas da guilda.

Trabalho académico — tema escuro medieval, arquitetura simples (repositórios
singleton + `setState`, sem gerenciadores de estado externos) e dados
persistidos localmente com `SharedPreferences`.

## Como executar

```bash
flutter pub get
flutter run
```

Roda em Android, iOS, web, Linux, macOS e Windows.

### Login de demonstração

| Usuário | Senha       |
|---------|-------------|
| `admin` | `guilda123` |

Há também um **login de aventureiro** (tela própria) para acessar o perfil
individual, definir o retrato e aceitar/recusar expedições.

## Funcionalidades

- **Aventureiros** — CRUD completo, atributos (vida/ataque/defesa), poder
  calculado, nível, XP, ouro e título honorário por nível (Novato → Lenda).
- **Perfil do aventureiro** — retrato escolhido da galeria (`image_picker`),
  barra de XP, atributos e lista de expedições pendentes para aceitar ou recusar.
- **Missões (Quests)** — CRUD com região, dificuldade, recompensa e filtro por
  dificuldade.
- **Bestiário** — monstros buscados na [API D&D 5e](https://www.dnd5eapi.co/)
  com *fallback* offline; favoritar monstros e detalhe com Hero animation.
- **Expedições** — montagem do grupo, cálculo de poder, chance de sucesso e
  nível de risco; batalha resolvida por rolagem de dado. Vitória premia o grupo
  (XP + ouro) e recolhe o dízimo da guilda; derrota mata a equipe, cobra ritos
  fúnebres e reabre a missão com recompensa aumentada.
- **Histórico de expedições** — concluídas, falhas e pendentes; reabrir grupo.
- **Ranking** — aventureiros ordenáveis por Poder, Nível ou Ouro.
- **Taverna** — recrutar aventureiros gerados aleatoriamente, pagando do cofre.
- **Cofre da Guilda** — economia central (dízimo, funerais, recrutamento).
- **Crônicas** — diário persistido dos eventos da guilda.

## Arquitetura

```
lib/
├── core/        tema medieval, validadores e regras de negócio (ExpeditionCalculator)
├── data/
│   ├── local/   repositórios singleton sobre SharedPreferences
│   └── remote/  monster_api_service (API D&D 5e + fallback)
├── models/      Adventurer, Quest, Monster, Expedition, ChronicleEntry (toJson/fromJson)
├── screens/     uma pasta por área (login, home, adventurers, quests, bestiary, ...)
├── widgets/     componentes compartilhados (StatCard, ColorBadge, FilterChipRow, ...)
└── main.dart    inicialização dos repositórios e rotas
```

## Testes

```bash
flutter test
```

Cobre a calculadora de expedições, o gerador de recrutas, a serialização dos
modelos, os repositórios, o fluxo de login e a lógica de perfil
(foto, aceitar/recusar expedição).

## Ícone do app

Coloque o PNG do ícone em `assets/icon/app_icon.png` e gere para todas as
plataformas com `dart run flutter_launcher_icons` (ver `assets/icon/README.md`).

## Dependências

`http`, `shared_preferences`, `uuid`, `image_picker`, `cupertino_icons` ·
dev: `flutter_lints`, `flutter_launcher_icons`.
