import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/expedition_calculator.dart';
import '../../data/local/adventurer_repository.dart';
import '../../data/local/expedition_repository.dart';
import '../../models/adventurer.dart';
import '../../models/expedition.dart';
import '../../widgets/color_badge.dart';

class AdventurerProfileScreen extends StatefulWidget {
  const AdventurerProfileScreen({super.key});

  @override
  State<AdventurerProfileScreen> createState() => _AdventurerProfileScreenState();
}

class _AdventurerProfileScreenState extends State<AdventurerProfileScreen> {
  Adventurer? _adventurer;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _load();
    }
  }

  void _load() {
    final id = ModalRoute.of(context)?.settings.arguments as String?;
    if (id == null) return;
    final a = AdventurerRepository.instance.getById(id);
    if (mounted) setState(() => _adventurer = a);
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image == null || _adventurer == null) return;
    final updated = _adventurer!.copyWith(photoPath: image.path);
    await AdventurerRepository.instance.save(updated);
    if (mounted) setState(() => _adventurer = updated);
  }

  Future<void> _acceptExpedition(Expedition e) async {
    if (_adventurer == null) return;
    final updated = e.copyWith(
      acceptedAdventurerIds: [...e.acceptedAdventurerIds, _adventurer!.id],
    );
    await ExpeditionRepository.instance.save(updated);
    if (mounted) setState(() {});
  }

  Future<void> _refuseExpedition(Expedition e) async {
    if (_adventurer == null) return;
    final updatedAdventurers =
        e.adventurers.where((a) => a.id != _adventurer!.id).toList();
    final updatedAccepted =
        e.acceptedAdventurerIds.where((id) => id != _adventurer!.id).toList();
    final updated = e.copyWith(
      adventurers: updatedAdventurers,
      acceptedAdventurerIds: updatedAccepted,
    );
    await ExpeditionRepository.instance.save(updated);
    if (mounted) setState(() {});
  }

  List<Expedition> get _pendingExpeditions {
    if (_adventurer == null) return [];
    return ExpeditionRepository.instance
        .getAll()
        .where((e) =>
            e.status == ExpeditionStatus.pending &&
            e.adventurers.any((a) => a.id == _adventurer!.id))
        .toList();
  }

  List<Expedition> get _completedExpeditions {
    if (_adventurer == null) return [];
    return ExpeditionRepository.instance
        .getAll()
        .where((e) =>
            e.status == ExpeditionStatus.concluded &&
            e.adventurers.any((a) => a.id == _adventurer!.id))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_adventurer == null) {
      return const Scaffold(
        body: Center(child: Text('Aventureiro não encontrado.')),
      );
    }
    final a = _adventurer!;
    final theme = Theme.of(context);
    final hasPhoto = a.photoPath != null && File(a.photoPath!).existsSync();
    final xpForNext = ExpeditionCalculator.xpThreshold(a.level);
    final xpProgress = xpForNext > 0 ? (a.xp / xpForNext).clamp(0.0, 1.0) : 0.0;
    final pending = _pendingExpeditions;
    final completed = _completedExpeditions;

    return Scaffold(
      appBar: AppBar(
        title: Text(a.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _load();
              setState(() {});
            },
            tooltip: 'Atualizar',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickPhoto,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 54,
                          backgroundImage:
                              hasPhoto ? FileImage(File(a.photoPath!)) : null,
                          backgroundColor:
                              theme.colorScheme.primary.withValues(alpha: 0.15),
                          child: hasPhoto
                              ? null
                              : Icon(AppTheme.classIcon(a.adventurerClass),
                                  size: 54, color: theme.colorScheme.primary),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.camera_alt,
                              size: 16, color: theme.colorScheme.onPrimary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(a.name, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(a.adventurerClass, style: theme.textTheme.bodyMedium),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: theme.colorScheme.primary),
                        ),
                        child: Text(
                          'Nível ${a.level}',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── XP e Ouro ──
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.monetization_on,
                                color: Color(0xFFD4A017), size: 20),
                            const SizedBox(width: 6),
                            Text('${a.goldBalance} ouro',
                                style: theme.textTheme.titleMedium?.copyWith(
                                    color: const Color(0xFFD4A017))),
                          ],
                        ),
                        Text(
                          '${completed.length} missões concluídas',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('XP: ${a.xp} / $xpForNext',
                            style: theme.textTheme.bodySmall),
                        Text('Próximo nível: ${a.level + 1}',
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: xpProgress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFF1E1A16),
                        valueColor: AlwaysStoppedAnimation<Color>(
                            theme.colorScheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Stats ──
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Atributos', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _StatTile(label: 'Poder', value: a.power.toStringAsFixed(1)),
                        _StatTile(label: '❤ Vida', value: '${a.health}'),
                        _StatTile(label: '⚔ Ataque', value: '${a.attack}'),
                        _StatTile(label: '🛡 Defesa', value: '${a.defense}'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Expedições pendentes ──
            Text('Expedições para responder', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (pending.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text('Nenhuma expedição pendente.',
                    style: theme.textTheme.bodySmall),
              )
            else
              ...pending.map((e) => _PendingExpeditionCard(
                    expedition: e,
                    adventurerId: a.id,
                    onAccept: () => _acceptExpedition(e),
                    onRefuse: () => _refuseExpedition(e),
                  )),

            const SizedBox(height: 8),

            // ── Missões concluídas ──
            Text('Missões concluídas', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (completed.isEmpty)
              Text('Nenhuma missão concluída ainda.', style: theme.textTheme.bodySmall)
            else
              ...completed.map((e) => _CompletedExpeditionCard(expedition: e)),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.primary)),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _PendingExpeditionCard extends StatelessWidget {
  final Expedition expedition;
  final String adventurerId;
  final VoidCallback onAccept;
  final VoidCallback onRefuse;

  const _PendingExpeditionCard({
    required this.expedition,
    required this.adventurerId,
    required this.onAccept,
    required this.onRefuse,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = expedition;
    final alreadyAccepted = e.acceptedAdventurerIds.contains(adventurerId);
    final diffColor = AppTheme.difficultyColor(e.quest.difficulty);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text(e.quest.title, style: theme.textTheme.titleSmall)),
                ColorBadge(label: e.quest.difficulty, color: diffColor, small: true),
              ],
            ),
            const SizedBox(height: 6),
            Text('Monstro: ${e.monster.name}', style: theme.textTheme.bodySmall),
            Text(
              'Recompensa: ${e.totalReward} ouro  •  ${e.adventurers.length} aventureiros',
              style: theme.textTheme.bodySmall,
            ),
            if (e.isReopened)
              Text('⚠ Missão reaberta (a equipe anterior pereceu)',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: const Color(0xFF6B1E6B))),
            const SizedBox(height: 10),
            if (alreadyAccepted)
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF3E5F3A), size: 18),
                  const SizedBox(width: 6),
                  Text('Aceito', style: theme.textTheme.bodySmall),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: onRefuse,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF7A1E1E),
                      side: const BorderSide(color: Color(0xFF7A1E1E)),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Recusar'),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onRefuse,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF7A1E1E),
                        side: const BorderSide(color: Color(0xFF7A1E1E)),
                      ),
                      child: const Text('Recusar'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onAccept,
                      child: const Text('Aceitar'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _CompletedExpeditionCard extends StatelessWidget {
  final Expedition expedition;

  const _CompletedExpeditionCard({required this.expedition});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = expedition;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.check_circle, color: Color(0xFF3E5F3A)),
        title: Text(e.quest.title, style: theme.textTheme.bodyMedium),
        subtitle: Text(
          '${e.quest.difficulty}  •  ${e.rewardPerMember.toStringAsFixed(0)} ouro ganhos',
          style: theme.textTheme.bodySmall,
        ),
        trailing: Text(
          '+${ExpeditionCalculator.xpForDifficulty(e.quest.difficulty)} XP',
          style: TextStyle(
            color: theme.colorScheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
