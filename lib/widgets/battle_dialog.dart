import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/expedition.dart';

/// Resolve uma expedição "Em andamento" rolando um dado de 1 a 100 contra a
/// chance de sucesso calculada. Retorna true (vitória), false (derrota) ou
/// null se o usuário cancelar antes de rolar.
Future<bool?> showBattleDialog(BuildContext context, Expedition expedition) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _BattleDialog(expedition: expedition),
  );
}

class _BattleDialog extends StatefulWidget {
  final Expedition expedition;

  const _BattleDialog({required this.expedition});

  @override
  State<_BattleDialog> createState() => _BattleDialogState();
}

class _BattleDialogState extends State<_BattleDialog> {
  static const _rollDuration = Duration(milliseconds: 1500);
  static const _tick = Duration(milliseconds: 80);

  final _random = Random();
  Timer? _timer;
  int? _displayedRoll;
  bool _rolling = false;
  bool _finished = false;
  double _turns = 0;

  bool get _victory => _displayedRoll! <= widget.expedition.successChance;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _roll() {
    setState(() => _rolling = true);
    final finalRoll = _random.nextInt(100) + 1;
    final stopAt = DateTime.now().add(_rollDuration);

    _timer = Timer.periodic(_tick, (timer) {
      if (DateTime.now().isAfter(stopAt)) {
        timer.cancel();
        setState(() {
          _displayedRoll = finalRoll;
          _rolling = false;
          _finished = true;
          _turns = _turns.ceilToDouble(); // termina o giro em pé
        });
      } else {
        setState(() {
          _displayedRoll = _random.nextInt(100) + 1;
          _turns += 0.25;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = widget.expedition;
    final chance = e.successChance;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.sports_kabaddi),
          const SizedBox(width: 8),
          Expanded(
            child: Text(_finished
                ? (_victory ? 'Vitória!' : 'Derrota...')
                : 'Hora da batalha'),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${e.adventurers.isEmpty ? 'Ninguém' : e.adventurers.map((a) => a.name).join(', ')} '
            'vs ${e.monster.name}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'Chance de sucesso: ${chance.toStringAsFixed(0)}% • Risco: ${e.riskLevel}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          AnimatedScale(
            // "Pop" quando o resultado final aparece
            scale: _finished ? 1.2 : 1,
            duration: const Duration(milliseconds: 400),
            curve: Curves.elasticOut,
            child: AnimatedRotation(
              turns: _turns,
              duration: _tick,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 3,
                    color: !_finished
                        ? theme.colorScheme.primary
                        : _victory
                            ? AppTheme.riskColor('Baixo')
                            : AppTheme.riskColor('Extremo'),
                  ),
                ),
                child: Text(
                  _displayedRoll?.toString() ?? '?',
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (!_finished)
            Text(
              _rolling
                  ? 'O destino está sendo decidido...'
                  : 'Role o dado: 1 a ${chance.toStringAsFixed(0)} é vitória.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            )
          else
            Text(
              _victory
                  ? 'O grupo derrotou ${e.monster.name}!\nCada membro recebe '
                      '${e.rewardPerMember.toStringAsFixed(0)} de ouro e XP.'
                  : 'O grupo foi aniquilado por ${e.monster.name}.\n'
                      'A missão será reaberta com recompensa maior.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
        ],
      ),
      actions: [
        if (!_finished) ...[
          TextButton(
            onPressed: _rolling ? null : () => Navigator.pop(context),
            child: const Text('Recuar'),
          ),
          ElevatedButton.icon(
            onPressed: _rolling ? null : _roll,
            icon: const Icon(Icons.casino),
            label: const Text('Rolar o destino'),
          ),
        ] else
          ElevatedButton(
            onPressed: () => Navigator.pop(context, _victory),
            child: const Text('Aplicar resultado'),
          ),
      ],
    );
  }
}
