import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/local/adventurer_repository.dart';
import '../../models/adventurer.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fade_slide_in.dart';

class AdventurerListScreen extends StatefulWidget {
  const AdventurerListScreen({super.key});

  @override
  State<AdventurerListScreen> createState() => _AdventurerListScreenState();
}

class _AdventurerListScreenState extends State<AdventurerListScreen> {
  List<Adventurer> get _adventurers => AdventurerRepository.instance.getAll().toList();

  Future<void> _delete(Adventurer a) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir aventureiro'),
        content: Text('Deseja excluir ${a.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir', style: TextStyle(color: Color(0xFF7A1E1E))),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await AdventurerRepository.instance.delete(a.id);
      if (mounted) setState(() {});
    }
  }

  void _edit(Adventurer a) {
    Navigator.of(context)
        .pushNamed('/adventurers/form', arguments: a)
        .then((r) { if (r == true && mounted) setState(() {}); });
  }

  @override
  Widget build(BuildContext context) {
    final items = _adventurers;
    return Scaffold(
      appBar: AppBar(title: const Text('Aventureiros')),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .pushNamed('/adventurers/form')
            .then((r) { if (r == true && mounted) setState(() {}); }),
        child: const Icon(Icons.add),
      ),
      body: items.isEmpty
          ? const EmptyState(
              message: 'Nenhum aventureiro cadastrado.\nToque em + para adicionar.',
              icon: Icons.people_outline,
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: items.length,
              itemBuilder: (_, i) => FadeSlideIn(
                index: i,
                child: _AdventurerCard(
                  adventurer: items[i],
                  onEdit: () => _edit(items[i]),
                  onDelete: () => _delete(items[i]),
                ),
              ),
            ),
    );
  }
}

class _AdventurerCard extends StatelessWidget {
  final Adventurer adventurer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdventurerCard({
    required this.adventurer,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
              child: Icon(AppTheme.classIcon(adventurer.adventurerClass),
                  color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(adventurer.name, style: theme.textTheme.titleMedium),
                  Text(adventurer.adventurerClass, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    children: [
                      _StatChip(label: 'Nível ${adventurer.level}'),
                      _StatChip(label: '❤ ${adventurer.health}'),
                      _StatChip(label: '⚔ ${adventurer.attack}'),
                      _StatChip(label: '🛡 ${adventurer.defense}'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Poder: ${adventurer.power.toStringAsFixed(1)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.difficultyColor('Média'),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: onEdit,
                  tooltip: 'Editar',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20, color: Color(0xFF7A1E1E)),
                  onPressed: onDelete,
                  tooltip: 'Excluir',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  const _StatChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1A16),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFF4A3828)),
      ),
      child: Text(label, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}
