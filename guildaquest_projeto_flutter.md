# GuildaQuest — Sistema de Guilda de Aventureiros

## 1. Visão geral do projeto

O **GuildaQuest** é um aplicativo mobile desenvolvido em **Flutter** para simular a gestão de uma guilda medieval de aventureiros. A proposta é fugir dos temas tradicionais de cadastro simples e criar um app com identidade visual própria, regras de negócio interessantes e uma apresentação mais marcante.

A ideia central é permitir que o usuário cadastre aventureiros, cadastre missões, consulte monstros em uma API pública e monte expedições para cumprir contratos da guilda. O app calcula o risco da missão, o poder total do grupo, a chance de sucesso e registra o histórico das expedições.

Apesar da temática lúdica, a estrutura é equivalente a um sistema real: existem entidades, relacionamento entre dados, fluxo de autenticação, navegação, persistência local, consumo de API, tela de movimento e consultas.

---

## 2. Objetivo acadêmico

Este projeto atende aos principais requisitos da avaliação prática em Flutter:

- Desenvolvimento em Flutter/Dart.
- Tela de login com validação.
- Menu principal com AppBar e Drawer.
- Navegação entre telas usando Navigator.
- Pelo menos 2 telas de cadastro local.
- Pelo menos 1 tela de movimento/consulta.
- Consumo de API pública com busca/filtro.
- Tratamento de loading e erro na API.
- App funcional e explicável na apresentação.

---

## 3. Conceito do app

### Nome do app

**GuildaQuest**

### Slogan

**Monte sua equipe. Enfrente monstros. Complete missões.**

### Contexto

Em um mundo de fantasia, a Guilda dos Aventureiros recebe contratos de vilarejos, castelos e regiões perigosas. Cada contrato envolve uma missão: escoltar mercadores, derrotar monstros, recuperar artefatos ou explorar ruínas.

O administrador da guilda precisa:

- Cadastrar aventureiros disponíveis.
- Cadastrar missões abertas.
- Consultar monstros em um bestiário.
- Montar equipes para cada missão.
- Calcular o risco da expedição.
- Registrar o resultado das missões.
- Acompanhar o desempenho geral da guilda.

---

## 4. Escopo do MVP

O MVP é a versão mínima completa para a apresentação.

### Funcionalidades obrigatórias do MVP

1. Login com usuário e senha.
2. Home com AppBar e Drawer.
3. Cadastro de aventureiros.
4. Cadastro de missões.
5. Consulta de monstros via API pública.
6. Montagem de expedição.
7. Histórico/listagem de expedições.
8. Logout.

### Funcionalidades extras recomendadas

1. Dashboard da guilda.
2. Ranking de aventureiros.
3. Filtro por dificuldade da missão.
4. Favoritar monstros encontrados na API.
5. Modo escuro com tema medieval.
6. Indicadores visuais de risco.
7. Persistência usando SharedPreferences.

---

## 5. Estrutura de telas

## 5.1. Tela de Login

### Objetivo

Permitir que apenas um usuário válido acesse o sistema.

### Campos

- Usuário
- Senha

### Validações

- Usuário não pode estar vazio.
- Senha não pode estar vazia.
- Senha deve ter pelo menos 6 caracteres.
- Login inválido deve exibir mensagem clara.

### Usuário de demonstração

```txt
Usuário: admin
Senha: guilda123
```

### Comportamento esperado

- Se os dados estiverem corretos, navegar para a Home.
- Se os dados estiverem incorretos, exibir erro.
- Se algum campo estiver vazio, bloquear o envio.

---

## 5.2. Home / Dashboard da Guilda

### Objetivo

Servir como tela principal após o login.

### Elementos

- AppBar com o título `GuildaQuest`.
- Drawer com todas as opções de navegação.
- Cards com indicadores da guilda.
- Botões de atalho para as principais telas.

### Indicadores sugeridos

- Total de aventureiros.
- Total de missões.
- Expedições realizadas.
- Ouro total obtido.
- Missões concluídas.
- Missões com falha.

### Exemplo visual dos cards

```txt
+---------------------------+
| Aventureiros cadastrados  |
| 8                         |
+---------------------------+

+---------------------------+
| Missões abertas           |
| 4                         |
+---------------------------+

+---------------------------+
| Ouro conquistado          |
| 1250                      |
+---------------------------+
```

---

## 5.3. Drawer / Menu lateral

### Opções obrigatórias

- Home
- Aventureiros
- Missões
- Bestiário
- Montar Expedição
- Histórico de Expedições
- Sair

### Comportamento do botão Sair

Ao clicar em **Sair**, o usuário deve retornar para a tela de login.

---

## 5.4. Cadastro de Aventureiros

### Objetivo

Cadastrar os membros disponíveis da guilda.

### Campos

- Nome
- Classe
- Nível
- Vida
- Ataque
- Defesa

### Classes disponíveis

- Guerreiro
- Mago
- Arqueiro
- Curandeiro
- Ladino
- Paladino

### Regras de validação

- Nome obrigatório.
- Classe obrigatória.
- Nível deve ser maior que zero.
- Vida deve ser maior que zero.
- Ataque e defesa não podem ser negativos.

### Dados exibidos na listagem

Cada aventureiro pode aparecer em um card:

```txt
Kael, o Bravo
Classe: Guerreiro
Nível: 8
Vida: 120
Ataque: 32
Defesa: 18
Poder: 58
```

### Fórmula de poder individual

```txt
poder = (nível * 2) + ataque + defesa + (vida / 10)
```

### Ações

- Inserir aventureiro.
- Listar aventureiros.
- Editar aventureiro.
- Excluir aventureiro.

Editar e excluir não precisam ser extremamente avançados, mas contam pontos de qualidade.

---

## 5.5. Cadastro de Missões

### Objetivo

Cadastrar contratos disponíveis para a guilda.

### Campos

- Título
- Região
- Dificuldade
- Recompensa em ouro
- Descrição
- Monstro-alvo

### Dificuldades

- Fácil
- Média
- Difícil
- Lendária

### Regras de validação

- Título obrigatório.
- Região obrigatória.
- Dificuldade obrigatória.
- Recompensa deve ser maior que zero.

### Exemplo de missão

```txt
Título: Eliminar Troll da Ponte Antiga
Região: Vale Sombrio
Dificuldade: Difícil
Recompensa: 450 ouro
Monstro-alvo: Troll
Descrição: Moradores relatam ataques próximos à ponte.
```

### Ações

- Inserir missão.
- Listar missões.
- Editar missão.
- Excluir missão.

---

## 5.6. Bestiário via API pública

### Objetivo

Consumir uma API pública para buscar monstros e usar os dados no contexto do app.

### API recomendada

A API recomendada é a **D&D 5e API**.

Documentação:

```txt
https://www.dnd5eapi.co/
```

Endpoint de listagem de monstros:

```txt
GET https://www.dnd5eapi.co/api/2014/monsters
```

Endpoint de detalhe de monstro:

```txt
GET https://www.dnd5eapi.co/api/2014/monsters/{index}
```

### Alternativa

Também pode ser usada a **Open5e API**.

Documentação:

```txt
https://open5e.com/api-docs
```

### Busca/filtro exigido

A tela deve permitir que o usuário pesquise um monstro por nome.

Exemplo:

```txt
Campo de busca: dragon
Resultado: Adult Black Dragon, Ancient Red Dragon, Dragon Turtle...
```

### Dados interessantes para exibir

- Nome
- Tipo
- Tamanho
- Pontos de vida
- Classe de armadura
- Nível de desafio
- Imagem, caso disponível
- Atributos principais, caso disponíveis

### Estados obrigatórios da tela

A tela da API deve tratar:

#### Loading

Enquanto a requisição está em andamento:

```txt
Carregando monstros...
```

#### Erro

Se a API falhar:

```txt
Não foi possível buscar os monstros. Verifique sua conexão.
```

#### Lista vazia

Se nenhum resultado for encontrado:

```txt
Nenhum monstro encontrado.
```

#### Sucesso

Exibir a lista de monstros encontrados.

---

## 5.7. Montagem de Expedição

### Objetivo

Essa é a tela de movimento principal do app.

Ela cruza os dados cadastrados localmente com os dados buscados na API. O usuário seleciona uma missão, escolhe aventureiros e define o monstro da expedição.

### Campos

- Missão
- Monstro
- Lista de aventureiros selecionados
- Status da expedição

### Status possíveis

- Pendente
- Em andamento
- Concluída
- Falhou

### Regras de negócio

- Uma expedição deve ter uma missão.
- Uma expedição deve ter pelo menos 1 aventureiro.
- Uma expedição pode ter até 4 aventureiros.
- O app deve calcular o poder total do grupo.
- O app deve calcular o risco da missão.
- O app deve calcular a chance de sucesso.
- O app deve dividir a recompensa entre os aventureiros.

---

## 6. Fórmulas e lógica de negócio

## 6.1. Poder do aventureiro

```txt
poderAventureiro = (nivel * 2) + ataque + defesa + (vida / 10)
```

Exemplo:

```txt
Nível: 5
Ataque: 20
Defesa: 10
Vida: 80

poder = (5 * 2) + 20 + 10 + (80 / 10)
poder = 10 + 20 + 10 + 8
poder = 48
```

---

## 6.2. Poder total do grupo

```txt
poderGrupo = soma do poder de todos os aventureiros selecionados
```

Exemplo:

```txt
Kael: 48
Mira: 35
Thorin: 42

poderGrupo = 48 + 35 + 42
poderGrupo = 125
```

---

## 6.3. Peso da dificuldade da missão

```txt
Fácil = 20
Média = 40
Difícil = 70
Lendária = 100
```

---

## 6.4. Desafio do monstro

Caso a API retorne `challenge_rating`, usar esse valor.

```txt
desafioMonstro = challenge_rating * 15
```

Exemplo:

```txt
challenge_rating = 5
desafioMonstro = 5 * 15
desafioMonstro = 75
```

Se a API não retornar o desafio, usar um valor padrão:

```txt
desafioMonstro = 30
```

---

## 6.5. Chance de sucesso

```txt
chance = poderGrupo - dificuldadeMissao - desafioMonstro + 50
```

Depois, limitar o resultado entre 5% e 95%.

```txt
Se chance < 5, chance = 5
Se chance > 95, chance = 95
```

Exemplo:

```txt
poderGrupo = 125
dificuldadeMissao = 70
desafioMonstro = 45

chance = 125 - 70 - 45 + 50
chance = 60%

Resultado: chance de sucesso de 60%
```

---

## 6.6. Nível de risco

```txt
chance >= 75% => Baixo risco
chance >= 50% => Médio risco
chance >= 30% => Alto risco
chance < 30%  => Risco extremo
```

### Exemplo de exibição

```txt
Chance de sucesso: 60%
Risco: Médio
```

---

## 6.7. Recompensa por aventureiro

```txt
recompensaPorMembro = recompensaTotal / quantidadeDeAventureiros
```

Exemplo:

```txt
Recompensa total: 450 ouro
Aventureiros: 3

recompensaPorMembro = 450 / 3
recompensaPorMembro = 150 ouro
```

---

## 7. Histórico de Expedições

### Objetivo

Listar as expedições criadas e permitir consultar seus resultados.

### Dados exibidos

- Nome da missão.
- Monstro enfrentado.
- Aventureiros envolvidos.
- Poder do grupo.
- Chance de sucesso.
- Risco.
- Status.
- Recompensa total.
- Recompensa por membro.

### Filtros desejáveis

- Todas.
- Pendentes.
- Em andamento.
- Concluídas.
- Falharam.

### Exemplo de card

```txt
Missão: Eliminar Troll da Ponte Antiga
Monstro: Troll
Grupo: Kael, Mira, Thorin
Chance: 62%
Risco: Médio
Status: Concluída
Recompensa: 450 ouro
```

---

## 8. Modelagem de dados

## 8.1. Adventurer

```dart
class Adventurer {
  final String id;
  final String name;
  final String adventurerClass;
  final int level;
  final int health;
  final int attack;
  final int defense;

  Adventurer({
    required this.id,
    required this.name,
    required this.adventurerClass,
    required this.level,
    required this.health,
    required this.attack,
    required this.defense,
  });

  double get power {
    return (level * 2) + attack + defense + (health / 10);
  }
}
```

---

## 8.2. Quest

```dart
class Quest {
  final String id;
  final String title;
  final String region;
  final String difficulty;
  final int reward;
  final String description;
  final String targetMonster;

  Quest({
    required this.id,
    required this.title,
    required this.region,
    required this.difficulty,
    required this.reward,
    required this.description,
    required this.targetMonster,
  });
}
```

---

## 8.3. Monster

```dart
class Monster {
  final String index;
  final String name;
  final String type;
  final int hitPoints;
  final int armorClass;
  final double challengeRating;

  Monster({
    required this.index,
    required this.name,
    required this.type,
    required this.hitPoints,
    required this.armorClass,
    required this.challengeRating,
  });
}
```

---

## 8.4. Expedition

```dart
class Expedition {
  final String id;
  final Quest quest;
  final Monster monster;
  final List<Adventurer> adventurers;
  final double groupPower;
  final double successChance;
  final String riskLevel;
  final String status;
  final int totalReward;
  final double rewardPerMember;

  Expedition({
    required this.id,
    required this.quest,
    required this.monster,
    required this.adventurers,
    required this.groupPower,
    required this.successChance,
    required this.riskLevel,
    required this.status,
    required this.totalReward,
    required this.rewardPerMember,
  });
}
```

---

## 9. Organização sugerida de pastas

Uma estrutura simples, compreensível e adequada para apresentação:

```txt
lib/
  main.dart

  core/
    theme/
      app_theme.dart
    utils/
      validators.dart
      expedition_calculator.dart

  data/
    local/
      fake_auth_repository.dart
      adventurer_repository.dart
      quest_repository.dart
      expedition_repository.dart
    remote/
      monster_api_service.dart

  models/
    adventurer.dart
    quest.dart
    monster.dart
    expedition.dart

  screens/
    login/
      login_screen.dart
    home/
      home_screen.dart
    adventurers/
      adventurer_list_screen.dart
      adventurer_form_screen.dart
    quests/
      quest_list_screen.dart
      quest_form_screen.dart
    bestiary/
      bestiary_screen.dart
      monster_detail_screen.dart
    expeditions/
      expedition_form_screen.dart
      expedition_history_screen.dart

  widgets/
    app_drawer.dart
    stat_card.dart
    empty_state.dart
    loading_state.dart
    error_state.dart
```

---

## 10. Pacotes sugeridos

### Obrigatórios ou muito recomendados

```yaml
dependencies:
  flutter:
    sdk: flutter

  http: ^1.2.0
  shared_preferences: ^2.2.0
  uuid: ^4.0.0
```

### Opcionais

```yaml
dependencies:
  provider: ^6.0.0
```

### Para que serve cada pacote

#### http

Usado para consumir a API pública de monstros.

#### shared_preferences

Usado para salvar dados localmente de forma simples.

Pode salvar:

- Aventureiros.
- Missões.
- Expedições.
- Status de login.

#### uuid

Usado para gerar IDs únicos para os registros locais.

#### provider

Usado para organizar estado do app de forma mais limpa, caso a equipe queira um nível um pouco maior de qualidade.

---

## 11. Persistência local

Para manter o projeto simples, existem duas opções.

## Opção 1 — Memória

Mais fácil.

Os dados ficam em listas dentro de repositories ou controllers.

Vantagem:

- Mais rápido de implementar.
- Menos chance de erro.
- Bom para apresentação.

Desvantagem:

- Ao fechar o app, os dados somem.

## Opção 2 — SharedPreferences

Mais interessante para nota.

Os dados são convertidos para JSON e salvos localmente.

Vantagem:

- Os dados continuam salvos ao reiniciar o app.
- Demonstra persistência simples.
- Atende melhor ao requisito de armazenamento local.

Desvantagem:

- Dá um pouco mais de trabalho.

## Recomendação

Usar **SharedPreferences** para aventureiros, missões e expedições.

---

## 12. Consumo de API

## 12.1. Serviço remoto

Arquivo sugerido:

```txt
lib/data/remote/monster_api_service.dart
```

### Responsabilidade

- Fazer requisição HTTP.
- Converter JSON em objetos Monster.
- Tratar erro de conexão.
- Tratar resposta vazia.
- Expor métodos simples para a tela.

### Métodos sugeridos

```dart
Future<List<Monster>> searchMonsters(String query);
Future<Monster> getMonsterDetail(String index);
```

---

## 12.2. Fluxo da busca

1. Usuário digita o nome do monstro.
2. App exibe loading.
3. App chama a API.
4. App filtra os resultados por nome.
5. App exibe a lista.
6. Usuário toca em um monstro.
7. App abre a tela de detalhes.

---

## 13. Design visual

## 13.1. Estilo

Tema medieval/fantasia com aparência moderna.

### Paleta sugerida

- Fundo escuro: `#12100E`
- Marrom escuro: `#2B2118`
- Dourado: `#D4A017`
- Bege/pergaminho: `#E8D8B8`
- Vermelho escuro: `#7A1E1E`
- Verde musgo: `#3E5F3A`

### Tipografia

Usar fonte padrão do Flutter para evitar problemas, mas trabalhar bem com:

- Títulos grandes.
- Cards destacados.
- Ícones.
- Cores consistentes.

### Componentes visuais

- Cards com bordas arredondadas.
- Ícones para classes dos aventureiros.
- Chips para dificuldade.
- Chips para risco.
- Botões com destaque dourado.
- Fundo escuro com contraste bom.

---

## 14. Fluxo principal do usuário

```txt
Login
  ↓
Home/Dashboard
  ↓
Cadastrar aventureiros
  ↓
Cadastrar missões
  ↓
Buscar monstro no Bestiário
  ↓
Montar expedição
  ↓
Ver chance de sucesso e risco
  ↓
Salvar expedição
  ↓
Consultar histórico
```

---

## 15. Exemplo de demonstração na apresentação

### Parte 1 — Introdução

“Nosso app se chama GuildaQuest. Ele simula o gerenciamento de uma guilda medieval, onde é possível cadastrar aventureiros, criar missões, consultar monstros em uma API pública e montar expedições calculando risco e chance de sucesso.”

### Parte 2 — Login

- Mostrar login vazio.
- Mostrar login inválido.
- Mostrar login correto.

### Parte 3 — Menu

- Mostrar AppBar.
- Abrir Drawer.
- Mostrar opções de navegação.
- Explicar logout.

### Parte 4 — Cadastros

- Cadastrar um aventureiro.
- Cadastrar uma missão.
- Mostrar listagem.

### Parte 5 — API

- Abrir Bestiário.
- Buscar um monstro.
- Mostrar loading.
- Mostrar resultado.
- Abrir detalhes.

### Parte 6 — Movimento

- Montar expedição.
- Selecionar missão.
- Selecionar aventureiros.
- Selecionar monstro.
- Mostrar cálculo de poder, risco e chance.
- Salvar expedição.

### Parte 7 — Histórico

- Mostrar a expedição criada.
- Filtrar por status, se implementado.

### Parte 8 — Código

Cada integrante explica uma parte:

- Integrante 1: login, navegação e Drawer.
- Integrante 2: cadastros e persistência local.
- Integrante 3, se houver: API, cálculo da expedição e histórico.

---

## 16. Divisão de tarefas para dupla

## Pessoa 1

### Responsabilidades

- Tela de login.
- Home.
- Drawer.
- Cadastro de aventureiros.
- Tema visual.
- Validações de formulário.

### Precisa saber explicar

- Como o login valida os campos.
- Como o app navega entre telas.
- Como o Drawer chama as rotas.
- Como os dados do aventureiro são cadastrados e listados.

## Pessoa 2

### Responsabilidades

- Cadastro de missões.
- Consumo da API.
- Montagem de expedição.
- Histórico.
- Fórmulas de cálculo.

### Precisa saber explicar

- Onde a API é chamada.
- Como o JSON vira objeto Dart.
- Como funciona loading e erro.
- Como a chance de sucesso é calculada.
- Como a expedição cruza missão, aventureiros e monstro.

---

## 17. Divisão de tarefas para trio

Caso o professor permita trio, a terceira pessoa pode ficar responsável por:

- Dashboard.
- Ranking de aventureiros.
- Persistência com SharedPreferences.
- Melhorias visuais.
- Relatórios.

---

## 18. Critérios de sucesso

O projeto será considerado completo se conseguir demonstrar:

- Login funcionando.
- Menu lateral completo.
- Dois cadastros locais funcionando.
- API pública funcionando com busca/filtro.
- Tela de movimento cruzando dados.
- Cálculo de chance de sucesso.
- Histórico de expedições.
- Integrantes sabendo explicar o código.

---

## 19. Backlog priorizado

## Prioridade 1 — Obrigatório

- Criar projeto Flutter.
- Criar tela de login.
- Criar navegação principal.
- Criar Drawer.
- Criar cadastro de aventureiros.
- Criar cadastro de missões.
- Criar chamada à API de monstros.
- Criar tela de montagem de expedição.
- Criar histórico.

## Prioridade 2 — Qualidade

- Editar e excluir registros.
- Persistir dados com SharedPreferences.
- Criar estados de loading/erro/vazio.
- Melhorar layout com cards e chips.
- Validar todos os formulários.

## Prioridade 3 — Diferenciais

- Dashboard.
- Ranking.
- Filtros avançados.
- Favoritos.
- Animações simples.
- Tema medieval mais refinado.

---

## 20. Riscos do projeto

## Risco 1 — API fora do ar

### Solução

Criar uma lista de monstros mockados como fallback.

Exemplo:

```dart
final fallbackMonsters = [
  Monster(
    index: 'goblin',
    name: 'Goblin',
    type: 'Humanoid',
    hitPoints: 7,
    armorClass: 15,
    challengeRating: 0.25,
  ),
];
```

## Risco 2 — Internet falhar no dia

### Solução

Gravar um vídeo curto do app funcionando antes da apresentação.

Também manter alguns dados locais pré-cadastrados.

## Risco 3 — Projeto ficar grande demais

### Solução

Fazer primeiro o MVP e só depois adicionar extras.

## Risco 4 — Integrante não saber explicar

### Solução

Cada pessoa deve implementar e estudar uma parte do código.

---

## 21. Diferenciais que deixam o projeto mais forte

- Interface com identidade própria.
- Tema criativo e memorável.
- Regras de cálculo de risco.
- Relacionamento entre entidades.
- Uso real de API.
- Dashboard com indicadores.
- Código organizado por telas, modelos e serviços.
- Apresentação com storytelling.

---

## 22. Possível roteiro técnico para explicar ao professor

### Explicação da API

“O app consome uma API pública de monstros. O usuário digita um termo de busca, a tela mostra um indicador de carregamento, o serviço faz a requisição HTTP, converte o JSON para uma lista de objetos Monster e exibe os resultados. Caso ocorra erro, uma mensagem é mostrada.”

### Explicação da expedição

“A expedição é a tela de movimento do app. Ela usa uma missão cadastrada, uma lista de aventureiros cadastrados e um monstro vindo da API. Com esses dados, calculamos o poder total do grupo, a dificuldade da missão, o desafio do monstro e a chance final de sucesso.”

### Explicação da navegação

“Após o login, o usuário entra na Home. A partir dela, todas as telas são acessadas pelo Drawer. O logout limpa o estado de autenticação e retorna para a tela de login.”

---

## 23. Melhor versão possível para apresentar

A melhor versão do GuildaQuest teria:

- Login validado.
- Drawer completo.
- Home com dashboard.
- CRUD de aventureiros.
- CRUD de missões.
- Bestiário com API.
- Detalhe de monstro.
- Montagem de expedição.
- Histórico com filtros.
- Persistência local.
- Visual escuro medieval.
- Cada integrante dominando sua parte.

---

## 24. Conclusão

O **GuildaQuest** é um projeto diferenciado porque transforma os requisitos básicos de um app Flutter em uma experiência criativa e com regras próprias. Ele continua sendo viável para um trabalho acadêmico introdutório, mas tem muito mais personalidade do que sistemas comuns como estoque, agenda, cardápio ou oficina.

Além disso, o tema facilita uma apresentação mais interessante: em vez de apenas mostrar cadastros, a equipe pode contar uma pequena história, montar uma expedição ao vivo e demonstrar cálculos, API e navegação de forma clara.

O objetivo final é entregar um app funcional, bonito, explicável e memorável.
