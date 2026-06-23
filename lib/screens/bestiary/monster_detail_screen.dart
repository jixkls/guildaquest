import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/expedition_calculator.dart';
import '../../data/local/favorite_monster_repository.dart';
import '../../data/remote/monster_api_service.dart';
import '../../models/monster.dart';
import '../../widgets/color_badge.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_state.dart';

class MonsterDetailScreen extends StatefulWidget {
  const MonsterDetailScreen({super.key});

  @override
  State<MonsterDetailScreen> createState() => _MonsterDetailScreenState();
}

class _MonsterDetailScreenState extends State<MonsterDetailScreen> {
  final _api = MonsterApiService();
  Monster? _monster;
  String? _error;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final index = ModalRoute.of(context)?.settings.arguments as String?;
      if (index != null) _load(index);
    }
  }

  Future<void> _load(String index) async {
    setState(() { _monster = null; _error = null; });
    try {
      final m = await _api.getDetail(index);
      if (mounted) setState(() => _monster = m);
    } catch (_) {
      if (mounted) setState(() => _error = 'Não foi possível carregar os detalhes.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_monster?.name ?? 'Detalhes'),
        actions: [
          if (_monster != null)
            IconButton(
              icon: Icon(
                FavoriteMonsterRepository.instance.isFavorite(_monster!.index)
                    ? Icons.star
                    : Icons.star_border,
              ),
              tooltip: 'Favoritar',
              onPressed: () async {
                await FavoriteMonsterRepository.instance.toggle(_monster!.index);
                if (mounted) setState(() {});
              },
            ),
        ],
      ),
      body: Builder(builder: (_) {
        if (_monster == null && _error == null) {
          return const LoadingState(message: 'Carregando detalhes...');
        }
        if (_error != null) {
          return ErrorState(
            message: _error!,
            onRetry: () {
              final index = ModalRoute.of(context)?.settings.arguments as String?;
              if (index != null) _load(index);
            },
          );
        }
        final m = _monster!;
        final challenge = ExpeditionCalculator.monsterChallenge(m.challengeRating);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Hero(
                  tag: 'monster-${m.index}',
                  child: Icon(
                    AppTheme.monsterIcon(m.challengeRating),
                    size: 80,
                    color: AppTheme.monsterDifficultyColor(m.challengeRating),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(child: Text(m.name, style: theme.textTheme.headlineMedium)),
              if (m.type.isNotEmpty || m.size.isNotEmpty)
                Center(
                  child: Text(
                    [if (m.size.isNotEmpty) m.size, if (m.type.isNotEmpty) m.type].join(' • '),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 10),
              Center(
                child: ColorBadge(
                  label: ExpeditionCalculator.monsterDifficultyTier(m.challengeRating),
                  color: AppTheme.monsterDifficultyColor(m.challengeRating),
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              _StatRow(label: 'Pontos de vida', value: '${m.hitPoints}', icon: Icons.favorite),
              _StatRow(label: 'Classe de armadura', value: '${m.armorClass}', icon: Icons.shield),
              _StatRow(
                label: 'Nível de desafio',
                value: '${m.challengeRating}',
                icon: Icons.whatshot,
              ),
              const Divider(),
              const SizedBox(height: 8),
              _StatRow(
                label: 'Desafio para expedição',
                value: challenge.toStringAsFixed(0),
                icon: Icons.sports_kabaddi,
                highlight: true,
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;

  const _StatRow({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Text(label, style: theme.textTheme.bodyMedium),
          const Spacer(),
          Text(
            value,
            style: highlight
                ? theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)
                : theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
