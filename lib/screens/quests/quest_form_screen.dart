import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/validators.dart';
import '../../data/local/quest_repository.dart';
import '../../models/quest.dart';

const _difficulties = ['Fácil', 'Média', 'Difícil', 'Lendária'];

class QuestFormScreen extends StatefulWidget {
  const QuestFormScreen({super.key});

  @override
  State<QuestFormScreen> createState() => _QuestFormScreenState();
}

class _QuestFormScreenState extends State<QuestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _regionCtrl = TextEditingController();
  final _rewardCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _monsterCtrl = TextEditingController();
  String? _selectedDifficulty;
  Quest? _editing;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is Quest) {
        _editing = arg;
        _titleCtrl.text = arg.title;
        _regionCtrl.text = arg.region;
        _selectedDifficulty = arg.difficulty;
        _rewardCtrl.text = '${arg.reward}';
        _descCtrl.text = arg.description;
        _monsterCtrl.text = arg.targetMonster;
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _regionCtrl.dispose();
    _rewardCtrl.dispose();
    _descCtrl.dispose();
    _monsterCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final quest = Quest(
      id: _editing?.id ?? const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      region: _regionCtrl.text.trim(),
      difficulty: _selectedDifficulty!,
      reward: int.parse(_rewardCtrl.text.trim()),
      description: _descCtrl.text.trim(),
      targetMonster: _monsterCtrl.text.trim(),
    );
    await QuestRepository.instance.save(quest);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _editing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Editar Missão' : 'Nova Missão')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Título'),
                textInputAction: TextInputAction.next,
                validator: (v) => validateRequired(v, field: 'Título'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _regionCtrl,
                decoration: const InputDecoration(labelText: 'Região'),
                textInputAction: TextInputAction.next,
                validator: (v) => validateRequired(v, field: 'Região'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedDifficulty,
                decoration: const InputDecoration(labelText: 'Dificuldade'),
                items: _difficulties
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedDifficulty = v),
                validator: (v) => v == null ? 'Dificuldade é obrigatória.' : null,
                dropdownColor: const Color(0xFF2B2118),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rewardCtrl,
                decoration: const InputDecoration(
                  labelText: 'Recompensa (ouro)',
                  prefixIcon: Icon(Icons.monetization_on),
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: (v) => validatePositiveInt(v, field: 'Recompensa'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _monsterCtrl,
                decoration: const InputDecoration(labelText: 'Monstro-alvo'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 3,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(isEdit ? 'Salvar Alterações' : 'Cadastrar Missão'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
