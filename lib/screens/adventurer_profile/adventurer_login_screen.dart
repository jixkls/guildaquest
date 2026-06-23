import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/local/adventurer_repository.dart';
import '../../models/adventurer.dart';
import '../../widgets/empty_state.dart';

class AdventurerLoginScreen extends StatefulWidget {
  const AdventurerLoginScreen({super.key});

  @override
  State<AdventurerLoginScreen> createState() => _AdventurerLoginScreenState();
}

class _AdventurerLoginScreenState extends State<AdventurerLoginScreen> {
  List<Adventurer> get _adventurers =>
      AdventurerRepository.instance.getAll().toList();

  @override
  Widget build(BuildContext context) {
    final adventurers = _adventurers;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Entrar como Aventureiro')),
      body: adventurers.isEmpty
          ? const EmptyState(
              message: 'Nenhum aventureiro cadastrado.\nPeça ao administrador para te adicionar.',
              icon: Icons.person_off,
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    'Escolha seu personagem',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: adventurers.length,
                    itemBuilder: (_, i) =>
                        _AdventurerPickCard(adventurer: adventurers[i]),
                  ),
                ),
              ],
            ),
    );
  }
}

class _AdventurerPickCard extends StatelessWidget {
  final Adventurer adventurer;

  const _AdventurerPickCard({required this.adventurer});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPhoto =
        adventurer.photoPath != null && File(adventurer.photoPath!).existsSync();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 28,
          backgroundImage: hasPhoto ? FileImage(File(adventurer.photoPath!)) : null,
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
          child: hasPhoto
              ? null
              : Icon(AppTheme.classIcon(adventurer.adventurerClass),
                  color: theme.colorScheme.primary, size: 28),
        ),
        title: Text(adventurer.name, style: theme.textTheme.titleMedium),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${adventurer.adventurerClass}  •  Nível ${adventurer.level}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.monetization_on, size: 13, color: Color(0xFFD4A017)),
                const SizedBox(width: 3),
                Text('${adventurer.goldBalance} ouro', style: theme.textTheme.bodySmall),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            Navigator.of(context).pushNamed('/adventurer-profile', arguments: adventurer.id),
      ),
    );
  }
}
