import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/utils/recruit_generator.dart';
import '../../data/local/adventurer_repository.dart';
import '../../data/local/chronicle_repository.dart';
import '../../data/local/guild_treasury_repository.dart';
import '../../models/adventurer.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/fade_slide_in.dart';

const _candidateCount = 3;
const _roundCost = 10;

class TavernScreen extends StatefulWidget {
  const TavernScreen({super.key});

  @override
  State<TavernScreen> createState() => _TavernScreenState();
}

class _TavernScreenState extends State<TavernScreen> {
  final _rng = Random();
  late List<Adventurer> _candidates;
  // Muda a cada rodada para reiniciar a animação de entrada dos cards
  int _round = 0;

  @override
  void initState() {
    super.initState();
    _candidates = _generate();
  }

  List<Adventurer> _generate() =>
      List.generate(_candidateCount, (_) => RecruitGenerator.generate(_rng));

  Future<void> _newRound() async {
    final paid = await GuildTreasuryRepository.instance.spend(_roundCost);
    if (!paid) {
      _warn('O cofre da guilda não tem $_roundCost de ouro para a rodada.');
      return;
    }
    setState(() {
      _round++;
      _candidates = _generate();
    });
  }

  Future<void> _recruit(Adventurer candidate) async {
    final cost = RecruitGenerator.hiringCost(candidate);
    final paid = await GuildTreasuryRepository.instance.spend(cost);
    if (!paid) {
      _warn('Ouro insuficiente no cofre ($cost necessários).');
      return;
    }

    await AdventurerRepository.instance.save(candidate);
    await ChronicleRepository.instance.add(
      'recruit',
      '${candidate.name} (${candidate.adventurerClass}, nível ${candidate.level}) '
      'foi contratado na taverna por $cost de ouro.',
    );

    if (!mounted) return;
    setState(() => _candidates.remove(candidate));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${candidate.name} juntou-se à guilda!')),
    );
  }

  void _warn(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gold = GuildTreasuryRepository.instance.gold;

    return Scaffold(
      appBar: AppBar(title: const Text('Taverna do Javali Dourado')),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.savings, color: Color(0xFFD4A017)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('Cofre da guilda', style: theme.textTheme.bodyLarge),
                    ),
                    Text(
                      '$gold ouro',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: const Color(0xFFD4A017),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Aventureiros à procura de trabalho:',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _newRound,
                  icon: const Icon(Icons.local_drink, size: 18),
                  label: const Text('Rodada ($_roundCost ouro)'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _candidates.isEmpty
                ? Center(
                    child: Text(
                      'A taverna está vazia.\nPague uma rodada para atrair novos rostos.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: _candidates.length,
                    itemBuilder: (_, i) => FadeSlideIn(
                      key: ValueKey('${_candidates[i].id}-$_round'),
                      index: i,
                      child: _CandidateCard(
                        candidate: _candidates[i],
                        affordable:
                            RecruitGenerator.hiringCost(_candidates[i]) <= gold,
                        onRecruit: () => _recruit(_candidates[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  final Adventurer candidate;
  final bool affordable;
  final VoidCallback onRecruit;

  const _CandidateCard({
    required this.candidate,
    required this.affordable,
    required this.onRecruit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = candidate;
    final cost = RecruitGenerator.hiringCost(a);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a.name, style: theme.textTheme.titleMedium),
            Text(
              '${a.adventurerClass} • ${a.title} • Nível ${a.level}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              '❤ ${a.health}   ⚔ ${a.attack}   🛡 ${a.defense}   '
              '⚡ ${a.power.toStringAsFixed(1)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$cost ouro',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: const Color(0xFFD4A017),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: affordable ? onRecruit : null,
                  icon: const Icon(Icons.handshake, size: 18),
                  label: const Text('Recrutar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
