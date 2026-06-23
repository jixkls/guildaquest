import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/local/favorite_monster_repository.dart';
import '../../data/remote/monster_api_service.dart';
import '../../models/monster.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_state.dart';

class BestiaryScreen extends StatefulWidget {
  const BestiaryScreen({super.key});

  @override
  State<BestiaryScreen> createState() => _BestiaryScreenState();
}

class _BestiaryScreenState extends State<BestiaryScreen> {
  final _api = MonsterApiService();
  final _searchCtrl = TextEditingController();
  List<Monster>? _allMonsters;
  String? _error;
  String _query = '';
  bool _onlyFavorites = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _allMonsters = null; _error = null; });
    try {
      final monsters = await _api.fetchAllMonsters();
      if (mounted) setState(() => _allMonsters = monsters);
    } catch (e) {
      if (mounted) setState(() => _error = 'Não foi possível buscar os monstros. Verifique sua conexão.');
    }
  }

  List<Monster> get _filtered {
    final q = _query.toLowerCase();
    var list = _allMonsters ?? [];
    if (_onlyFavorites) {
      list = list
          .where((m) => FavoriteMonsterRepository.instance.isFavorite(m.index))
          .toList();
    }
    if (q.isEmpty) return list;
    return list.where((m) => m.name.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bestiário'),
        actions: [
          IconButton(
            icon: Icon(_onlyFavorites ? Icons.star : Icons.star_border),
            tooltip: _onlyFavorites ? 'Mostrar todos' : 'Apenas favoritos',
            onPressed: () => setState(() => _onlyFavorites = !_onlyFavorites),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                labelText: 'Buscar monstro',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_allMonsters == null && _error == null) {
      return const LoadingState(message: 'Carregando monstros...');
    }
    if (_error != null) {
      return ErrorState(message: _error!, onRetry: _load);
    }
    final list = _filtered;
    if (list.isEmpty) {
      return EmptyState(
        message: _onlyFavorites
            ? 'Nenhum monstro favoritado ainda.\nToque na estrela de um monstro para favoritar.'
            : 'Nenhum monstro encontrado.',
        icon: _onlyFavorites ? Icons.star_border : Icons.search_off,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final m = list[i];
        final isFavorite = FavoriteMonsterRepository.instance.isFavorite(m.index);
        return ListTile(
          leading: Hero(
            tag: 'monster-${m.index}',
            child: CircleAvatar(
              backgroundColor:
                  AppTheme.monsterDifficultyColor(m.challengeRating).withValues(alpha: 0.18),
              child: Icon(
                AppTheme.monsterIcon(m.challengeRating),
                color: AppTheme.monsterDifficultyColor(m.challengeRating),
              ),
            ),
          ),
          title: Text(m.name),
          subtitle: m.type.isNotEmpty ? Text(m.type) : null,
          trailing: IconButton(
            icon: Icon(
              isFavorite ? Icons.star : Icons.star_border,
              color: isFavorite ? const Color(0xFFD4A017) : null,
            ),
            tooltip: isFavorite ? 'Remover dos favoritos' : 'Favoritar',
            onPressed: () async {
              await FavoriteMonsterRepository.instance.toggle(m.index);
              if (mounted) setState(() {});
            },
          ),
          onTap: () => Navigator.of(context)
              .pushNamed('/bestiary/detail', arguments: m.index)
              .then((_) { if (mounted) setState(() {}); }),
        );
      },
    );
  }
}
