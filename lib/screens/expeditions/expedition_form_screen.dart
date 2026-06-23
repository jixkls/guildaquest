import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/expedition_calculator.dart';
import '../../data/local/adventurer_repository.dart';
import '../../data/local/chronicle_repository.dart';
import '../../data/local/expedition_repository.dart';
import '../../data/local/quest_repository.dart';
import '../../data/remote/monster_api_service.dart';
import '../../models/adventurer.dart';
import '../../models/expedition.dart';
import '../../models/monster.dart';
import '../../models/quest.dart';

class ExpeditionFormScreen extends StatefulWidget {
  const ExpeditionFormScreen({super.key});

  @override
  State<ExpeditionFormScreen> createState() => _ExpeditionFormScreenState();
}

class _ExpeditionFormScreenState extends State<ExpeditionFormScreen> {
  Quest? _selectedQuest;
  Monster? _selectedMonster;
  final Set<String> _selectedAdventurerIds = {};

  /// Quando recebida via argumentos, estamos montando o grupo de uma
  /// expedição reaberta: missão, monstro e recompensa ficam fixos.
  Expedition? _reopened;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Expedition) {
      _reopened = arg;
      _selectedQuest = arg.quest;
      _selectedMonster = arg.monster;
    }
  }

  int get _totalReward => _reopened?.totalReward ?? _selectedQuest?.reward ?? 0;

  List<Quest> get _quests => QuestRepository.instance.getAll().toList();
  List<Adventurer> get _adventurers => AdventurerRepository.instance.getAll().toList();

  List<Adventurer> get _selectedAdventurers =>
      _adventurers.where((a) => _selectedAdventurerIds.contains(a.id)).toList();

  double get _groupPower => ExpeditionCalculator.calcGroupPower(_selectedAdventurers);

  double get _successChance {
    if (_selectedQuest == null) return 0;
    return ExpeditionCalculator.successChance(
      _groupPower,
      _selectedQuest!.difficulty,
      _selectedMonster?.challengeRating ?? 0,
    );
  }

  String get _riskLevel => ExpeditionCalculator.riskLevel(_successChance);

  void _toggleAdventurer(String id) {
    setState(() {
      if (_selectedAdventurerIds.contains(id)) {
        _selectedAdventurerIds.remove(id);
      } else {
        if (_selectedAdventurerIds.length < ExpeditionCalculator.maxPartySize) {
          _selectedAdventurerIds.add(id);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Máximo de ${ExpeditionCalculator.maxPartySize} aventureiros por expedição.',
              ),
            ),
          );
        }
      }
    });
  }

  Future<void> _pickMonster() async {
    final api = MonsterApiService();
    final searchCtrl = TextEditingController();
    List<Monster>? all;
    String query = '';

    final result = await showDialog<Monster>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setS) {
            void load() async {
              if (all != null) return;
              final monsters = await api.fetchAllMonsters();
              setS(() => all = monsters);
            }

            load();

            final filtered = all == null
                ? <Monster>[]
                : all!.where((m) => m.name.toLowerCase().contains(query.toLowerCase())).toList();

            return Dialog(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextField(
                      controller: searchCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Buscar monstro',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) => setS(() => query = v),
                    ),
                  ),
                  Expanded(
                    child: all == null
                        ? const Center(child: CircularProgressIndicator())
                        : filtered.isEmpty
                            ? const Center(child: Text('Nenhum monstro encontrado.'))
                            : ListView.builder(
                                itemCount: filtered.length,
                                itemBuilder: (_, i) => ListTile(
                                  title: Text(filtered[i].name),
                                  onTap: () => Navigator.pop(ctx, filtered[i]),
                                ),
                              ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      // Fetch full details for challengeRating
      final detail = await api.getDetail(result.index);
      if (mounted) setState(() => _selectedMonster = detail);
    }
  }

  Future<void> _launch() async {
    if (_selectedQuest == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione uma missão.')),
      );
      return;
    }
    if (_selectedAdventurers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione pelo menos 1 aventureiro.')),
      );
      return;
    }
    if (_selectedMonster == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um monstro.')),
      );
      return;
    }

    final chance = _successChance;
    // No modo "montar grupo", a expedição reaberta é atualizada (mesmo id,
    // recompensa já aumentada); caso contrário, nasce uma expedição nova.
    final expedition = Expedition(
      id: _reopened?.id ?? const Uuid().v4(),
      quest: _selectedQuest!,
      monster: _selectedMonster!,
      adventurers: _selectedAdventurers,
      groupPower: _groupPower,
      successChance: chance,
      riskLevel: _riskLevel,
      status: ExpeditionStatus.pending,
      totalReward: _totalReward,
      rewardPerMember: ExpeditionCalculator.rewardPerMember(
        _totalReward,
        _selectedAdventurers.length,
      ),
      isReopened: _reopened != null,
    );

    await ExpeditionRepository.instance.save(expedition);
    await ChronicleRepository.instance.add(
      'launch',
      '${_selectedAdventurers.map((a) => a.name).join(', ')} partiram para '
      '"${_selectedQuest!.title}" atrás de ${_selectedMonster!.name} '
      '(chance de ${chance.toStringAsFixed(0)}%).',
    );
    if (!mounted) return;
    if (_reopened != null) {
      // Veio do histórico: volta para ele, que se atualiza ao retornar.
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/expeditions/history');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quests = _quests;
    final adventurers = _adventurers;
    final showCalc = _selectedQuest != null && _selectedAdventurers.isNotEmpty;

    final isRegroup = _reopened != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isRegroup ? 'Montar Grupo (missão reaberta)' : 'Montar Expedição'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Missão (fixa quando se está remontando uma expedição reaberta)
            Text('Missão', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (isRegroup)
              Text(
                '${_selectedQuest!.title} — $_totalReward ouro '
                '(recompensa aumentada)',
                style: theme.textTheme.bodyMedium,
              )
            else if (quests.isEmpty)
              const Text('Nenhuma missão cadastrada. Cadastre uma primeiro.')
            else
              DropdownButtonFormField<Quest>(
                initialValue: _selectedQuest,
                decoration: const InputDecoration(labelText: 'Selecione a missão'),
                items: quests
                    .map((q) => DropdownMenuItem(
                          value: q,
                          child: Text(q.title, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedQuest = v),
                dropdownColor: const Color(0xFF2B2118),
              ),

            const SizedBox(height: 24),

            // Monstro (fixo no modo reaberta)
            Text('Monstro', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (isRegroup)
              Text(_selectedMonster!.name, style: theme.textTheme.bodyMedium)
            else
              OutlinedButton.icon(
                onPressed: _pickMonster,
                icon: Icon(
                  _selectedMonster == null
                      ? Icons.bug_report
                      : AppTheme.monsterIcon(_selectedMonster!.challengeRating),
                ),
                label: Text(_selectedMonster?.name ?? 'Selecionar monstro do Bestiário'),
              ),
            if (_selectedMonster != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'CR: ${_selectedMonster!.challengeRating}  |  HP: ${_selectedMonster!.hitPoints}  |  AC: ${_selectedMonster!.armorClass}',
                  style: theme.textTheme.bodySmall,
                ),
              ),

            const SizedBox(height: 24),

            // Aventureiros
            Text(
              'Aventureiros (${_selectedAdventurerIds.length}/4)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (adventurers.isEmpty)
              const Text('Nenhum aventureiro cadastrado. Cadastre um primeiro.')
            else
              ...adventurers.map((a) {
                final selected = _selectedAdventurerIds.contains(a.id);
                return CheckboxListTile(
                  value: selected,
                  onChanged: (_) => _toggleAdventurer(a.id),
                  title: Text('${a.name} — ${a.adventurerClass}'),
                  subtitle: Text('Nível ${a.level}  |  Poder ${a.power.toStringAsFixed(1)}'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                );
              }),

            const SizedBox(height: 24),

            // Cálculo em tempo real (entra/sai com fade + ajuste de tamanho)
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: !showCalc
                    ? const SizedBox.shrink()
                    : Column(
                        key: const ValueKey('calc'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(),
                          const SizedBox(height: 16),
                          Text('Análise da Expedição', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 12),
                          _CalcRow(
                              label: 'Poder do grupo',
                              value: _groupPower.toStringAsFixed(1)),
                          if (_selectedQuest != null)
                            _CalcRow(
                              label: 'Peso da dificuldade',
                              value:
                                  '${ExpeditionCalculator.difficultyWeight(_selectedQuest!.difficulty)}',
                            ),
                          if (_selectedMonster != null)
                            _CalcRow(
                              label: 'Desafio do monstro',
                              value: ExpeditionCalculator.monsterChallenge(
                                      _selectedMonster!.challengeRating)
                                  .toStringAsFixed(0),
                            ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text('Chance de sucesso: ', style: theme.textTheme.bodyLarge),
                              Text(
                                '${_successChance.toStringAsFixed(0)}%',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Barra que desliza até a chance atual, na cor do risco
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: _successChance / 100),
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOutCubic,
                            builder: (_, animated, child) => ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: animated,
                                minHeight: 10,
                                color: AppTheme.riskColor(_riskLevel),
                                backgroundColor: const Color(0xFF1E1A16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text('Risco: ', style: theme.textTheme.bodyLarge),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.riskColor(_riskLevel)
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: AppTheme.riskColor(_riskLevel)),
                                ),
                                child: Text(
                                  _riskLevel,
                                  style: TextStyle(
                                    color: AppTheme.riskColor(_riskLevel),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_selectedQuest != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Recompensa por membro: ${ExpeditionCalculator.rewardPerMember(_selectedQuest!.reward, _selectedAdventurers.length).toStringAsFixed(0)} ouro',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                          const SizedBox(height: 16),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _launch,
                icon: const Icon(Icons.rocket_launch),
                label: const Text('Lançar Expedição'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _CalcRow extends StatelessWidget {
  final String label;
  final String value;

  const _CalcRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
