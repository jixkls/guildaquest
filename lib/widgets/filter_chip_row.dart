import 'package:flutter/material.dart';

/// Linha horizontal de [ChoiceChip]s usada como filtro em listas
/// (histórico, missões, ranking).
class FilterChipRow extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  /// Cor do chip quando selecionado; se null, usa a cor primária do tema.
  final Color? Function(String option)? colorFor;

  const FilterChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.colorFor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: options.map((option) {
          final isSelected = option == selected;
          final selectedColor =
              colorFor?.call(option) ?? theme.colorScheme.primary;
          // Sobre a cor primária (dourado claro) o texto escuro contrasta
          // melhor; sobre as demais cores (escuras), o texto claro.
          final selectedLabelColor = selectedColor == theme.colorScheme.primary
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurface;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(option),
              selected: isSelected,
              onSelected: (_) => onSelected(option),
              selectedColor: selectedColor,
              labelStyle: TextStyle(
                color: isSelected ? selectedLabelColor : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
