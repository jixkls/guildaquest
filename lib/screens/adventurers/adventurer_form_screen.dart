import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/validators.dart';
import '../../data/local/adventurer_repository.dart';
import '../../models/adventurer.dart';

const _classes = [
  'Guerreiro',
  'Mago',
  'Arqueiro',
  'Curandeiro',
  'Ladino',
  'Paladino',
];

class AdventurerFormScreen extends StatefulWidget {
  const AdventurerFormScreen({super.key});

  @override
  State<AdventurerFormScreen> createState() => _AdventurerFormScreenState();
}

class _AdventurerFormScreenState extends State<AdventurerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _levelCtrl = TextEditingController();
  final _healthCtrl = TextEditingController();
  final _attackCtrl = TextEditingController();
  final _defenseCtrl = TextEditingController();
  String? _selectedClass;
  Adventurer? _editing;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is Adventurer) {
        _editing = arg;
        _nameCtrl.text = arg.name;
        _selectedClass = arg.adventurerClass;
        _levelCtrl.text = '${arg.level}';
        _healthCtrl.text = '${arg.health}';
        _attackCtrl.text = '${arg.attack}';
        _defenseCtrl.text = '${arg.defense}';
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _levelCtrl.dispose();
    _healthCtrl.dispose();
    _attackCtrl.dispose();
    _defenseCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final adventurer = Adventurer(
      id: _editing?.id ?? const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      adventurerClass: _selectedClass!,
      level: int.parse(_levelCtrl.text.trim()),
      health: int.parse(_healthCtrl.text.trim()),
      attack: int.parse(_attackCtrl.text.trim()),
      defense: int.parse(_defenseCtrl.text.trim()),
    );
    await AdventurerRepository.instance.save(adventurer);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _editing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Aventureiro' : 'Novo Aventureiro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome'),
                textInputAction: TextInputAction.next,
                validator: (v) => validateRequired(v, field: 'Nome'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedClass,
                decoration: const InputDecoration(labelText: 'Classe'),
                items: _classes
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedClass = v),
                validator: (v) => v == null ? 'Classe é obrigatória.' : null,
                dropdownColor: const Color(0xFF2B2118),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _levelCtrl,
                      decoration: const InputDecoration(labelText: 'Nível'),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (v) => validatePositiveInt(v, field: 'Nível'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _healthCtrl,
                      decoration: const InputDecoration(labelText: 'Vida'),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (v) => validatePositiveInt(v, field: 'Vida'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _attackCtrl,
                      decoration: const InputDecoration(labelText: 'Ataque'),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (v) => validateNonNegativeInt(v, field: 'Ataque'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _defenseCtrl,
                      decoration: const InputDecoration(labelText: 'Defesa'),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _save(),
                      validator: (v) => validateNonNegativeInt(v, field: 'Defesa'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(isEdit ? 'Salvar Alterações' : 'Cadastrar Aventureiro'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
