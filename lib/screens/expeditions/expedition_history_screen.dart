import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/expedition_calculator.dart';
import '../../data/local/adventurer_repository.dart';
import '../../data/local/chronicle_repository.dart';
import '../../data/local/expedition_repository.dart';
import '../../data/local/guild_treasury_repository.dart';
import '../../models/expedition.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/battle_dialog.dart';
import '../../widgets/color_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/filter_chip_row.dart';

const _filterOptions = ['Todas', ...ExpeditionStatus.all];

class ExpeditionHistoryScreen extends StatefulWidget {
  const ExpeditionHistoryScreen({super.key});

  @override
  State<ExpeditionHistoryScreen> createState() => _ExpeditionHistoryScreenState();
}

class _ExpeditionHistoryScreenState extends State<ExpeditionHistoryScreen> {
  String _filter = 'Todas';

  List<Expedition> get _filtered {
    final all = ExpeditionRepository.instance.getAll().toList().reversed.toList();
    if (_filter == 'Todas') return all;
    return all.where((e) => e.status == _filter).toList();
  }

  Future<void> _start(Expedition e) async {
    await ExpeditionRepository.instance
        .save(e.copyWith(status: ExpeditionStatus.inProgress));
    if (mounted) setState(() {});
  }

  /// Abre o formulário de expedição para montar o grupo de uma
  /// expedição reaberta (que nasce sem aventureiros).
  void _regroup(Expedition e) {
    Navigator.of(context)
        .pushNamed('/expeditions/new', arguments: e)
        .then((_) { if (mounted) setState(() {}); });
  }

  /// Rola o dado contra a chance de sucesso e aplica o desfecho:
  /// vitória premia o grupo, derrota mata o grupo e reabre a missão.
  /// O cofre da guilda recebe dízimo na vitória e paga ritos fúnebres
  /// na derrota; tudo fica registrado nas Crônicas.
  Future<void> _battle(Expedition e) async {
    final victory = await showBattleDialog(context, e);
    if (victory == null) return;

    final snackText = victory ? await _applyVictory(e) : await _applyDefeat(e);

    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(snackText)),
    );
  }

  Future<String> _applyVictory(Expedition e) async {
    for (final member in e.adventurers) {
      // Premia o estado atual do aventureiro: a cópia guardada na
      // expedição pode estar desatualizada (ex.: level-up em outra missão).
      final current = AdventurerRepository.instance.getById(member.id) ?? member;
      final updated = ExpeditionCalculator.applyExpeditionReward(
        current,
        e.quest.difficulty,
        e.rewardPerMember,
      );
      await AdventurerRepository.instance.save(updated);
      if (updated.level > current.level) {
        await ChronicleRepository.instance.add(
          'levelup',
          '${current.name} subiu para o nível ${updated.level} '
          'após a vitória em "${e.quest.title}".',
        );
      }
    }
    await ExpeditionRepository.instance
        .save(e.copyWith(status: ExpeditionStatus.concluded));

    final tithe = ExpeditionCalculator.tithe(e.totalReward);
    await GuildTreasuryRepository.instance.earn(tithe);

    final names = e.adventurers.map((a) => a.name).join(', ');
    await ChronicleRepository.instance.add(
      'victory',
      '$names derrotaram ${e.monster.name} em "${e.quest.title}". '
      'A guilda recebeu $tithe de ouro de dízimo.',
    );
    return '${e.quest.title}: vitória! Recompensas distribuídas (+$tithe ao cofre).';
  }

  Future<String> _applyDefeat(Expedition e) async {
    await ExpeditionRepository.instance.handleFailure(e);

    final funeralCost = await GuildTreasuryRepository.instance
        .spendUpTo(ExpeditionCalculator.funeralCost(e.adventurers.length));

    final names = e.adventurers.map((a) => a.name).join(', ');
    await ChronicleRepository.instance.add(
      'defeat',
      '${names.isEmpty ? 'A expedição' : names} caiu diante de '
      '${e.monster.name} em "${e.quest.title}". A guilda pagou '
      '$funeralCost de ouro em ritos fúnebres e reabriu o contrato.',
    );
    return '${e.quest.title}: derrota. Missão reaberta com '
        '${ExpeditionCalculator.reopenedReward(e.totalReward)} ouro.';
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return Scaffold(
      appBar: AppBar(title: const Text('Histórico de Expedições')),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          FilterChipRow(
            options: _filterOptions,
            selected: _filter,
            onSelected: (s) => setState(() => _filter = s),
          ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    message: 'Nenhuma expedição encontrada.',
                    icon: Icons.explore_off,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (_, i) => FadeSlideIn(
                      key: ValueKey('${items[i].id}-$_filter'),
                      index: i,
                      child: _ExpeditionCard(
                        expedition: items[i],
                        onStart: () => _start(items[i]),
                        onRegroup: () => _regroup(items[i]),
                        onBattle: () => _battle(items[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ExpeditionCard extends StatelessWidget {
  final Expedition expedition;
  final VoidCallback onStart;
  final VoidCallback onRegroup;
  final VoidCallback onBattle;

  const _ExpeditionCard({
    required this.expedition,
    required this.onStart,
    required this.onRegroup,
    required this.onBattle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = expedition;
    final isPending = e.status == ExpeditionStatus.pending;
    final hasParty = e.adventurers.isNotEmpty;
    final canStart = isPending && hasParty;
    final needsParty = isPending && !hasParty;
    final canBattle = e.status == ExpeditionStatus.inProgress;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(e.quest.title, style: theme.textTheme.titleMedium),
                      if (e.isReopened) ...[
                        const SizedBox(width: 6),
                        const ColorBadge(
                          label: 'Reaberta',
                          color: Color(0xFF6B1E6B),
                          small: true,
                        ),
                      ],
                    ],
                  ),
                ),
                ColorBadge(label: e.status, color: AppTheme.statusColor(e.status)),
              ],
            ),
            const SizedBox(height: 8),
            _InfoRow(
              icon: AppTheme.monsterIcon(e.monster.challengeRating),
              text: 'Monstro: ${e.monster.name}',
            ),
            if (!hasParty)
              const _InfoRow(
                icon: Icons.people_outline,
                text: 'Grupo: aguardando montagem',
              )
            else
              _InfoRow(
                icon: Icons.people,
                text: 'Grupo: ${e.adventurers.map((a) => a.name).join(', ')}',
              ),
            if (e.acceptedAdventurerIds.isNotEmpty)
              _InfoRow(
                icon: Icons.check_circle_outline,
                text: 'Aceitaram: ${e.acceptedAdventurerIds.length}/${e.adventurers.length}',
              ),
            const Divider(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow(
                        icon: Icons.bolt,
                        text: 'Poder: ${e.groupPower.toStringAsFixed(1)}',
                      ),
                      _InfoRow(
                        icon: Icons.percent,
                        text: 'Chance: ${e.successChance.toStringAsFixed(0)}%',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.warning_amber, size: 16),
                          const SizedBox(width: 4),
                          Text('Risco: ', style: theme.textTheme.bodySmall),
                          ColorBadge(
                            label: e.riskLevel,
                            color: AppTheme.riskColor(e.riskLevel),
                            small: true,
                          ),
                        ],
                      ),
                      _InfoRow(
                        icon: Icons.monetization_on,
                        text: '${e.totalReward} ouro${e.rewardPerMember > 0 ? ' (${e.rewardPerMember.toStringAsFixed(0)}/membro)' : ''}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (canStart || needsParty || canBattle) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (canStart)
                    OutlinedButton.icon(
                      onPressed: onStart,
                      icon: const Icon(Icons.flag, size: 18),
                      label: const Text('Iniciar expedição'),
                    ),
                  if (needsParty)
                    OutlinedButton.icon(
                      onPressed: onRegroup,
                      icon: const Icon(Icons.group_add, size: 18),
                      label: const Text('Montar grupo'),
                    ),
                  if (canBattle)
                    ElevatedButton.icon(
                      onPressed: onBattle,
                      icon: const Icon(Icons.casino, size: 18),
                      label: const Text('Resolver batalha'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Theme.of(context).iconTheme.color),
          const SizedBox(width: 4),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
