import 'package:flutter/material.dart';
import '../../data/local/chronicle_repository.dart';
import '../../models/chronicle_entry.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fade_slide_in.dart';

class ChronicleScreen extends StatelessWidget {
  const ChronicleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = ChronicleRepository.instance.getAll();
    return Scaffold(
      appBar: AppBar(title: const Text('Crônicas da Guilda')),
      drawer: const AppDrawer(),
      body: entries.isEmpty
          ? const EmptyState(
              message: 'As crônicas ainda estão em branco.\n'
                  'Lance expedições e recrute aventureiros para escrever a história.',
              icon: Icons.menu_book,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (_, i) => FadeSlideIn(
                index: i,
                child: _ChronicleTile(entry: entries[i]),
              ),
            ),
    );
  }
}

class _ChronicleTile extends StatelessWidget {
  final ChronicleEntry entry;

  const _ChronicleTile({required this.entry});

  IconData get _icon {
    switch (entry.type) {
      case 'launch':
        return Icons.flag;
      case 'victory':
        return Icons.emoji_events;
      case 'defeat':
        return Icons.dangerous;
      case 'recruit':
        return Icons.handshake;
      case 'levelup':
        return Icons.trending_up;
      default:
        return Icons.menu_book;
    }
  }

  Color _color(BuildContext context) {
    switch (entry.type) {
      case 'victory':
        return const Color(0xFF3E5F3A);
      case 'defeat':
        return const Color(0xFF7A1E1E);
      case 'levelup':
        return const Color(0xFF1E4A6B);
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  String get _formattedDate {
    final d = entry.date;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} às ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _color(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(_icon, color: color, size: 20),
        ),
        title: Text(entry.text, style: theme.textTheme.bodyMedium),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(_formattedDate, style: theme.textTheme.bodySmall),
        ),
      ),
    );
  }
}
