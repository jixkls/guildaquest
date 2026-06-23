class Adventurer {
  final String id;
  final String name;
  final String adventurerClass;
  final int level;
  final int health;
  final int attack;
  final int defense;
  final String? photoPath;
  final int goldBalance;
  final int xp;

  const Adventurer({
    required this.id,
    required this.name,
    required this.adventurerClass,
    required this.level,
    required this.health,
    required this.attack,
    required this.defense,
    this.photoPath,
    this.goldBalance = 0,
    this.xp = 0,
  });

  double get power => (level * 2) + attack + defense + (health / 10);

  /// Título honorário conforme o nível.
  String get title {
    if (level >= 15) return 'Lenda';
    if (level >= 10) return 'Herói';
    if (level >= 6) return 'Veterano';
    if (level >= 3) return 'Aventureiro';
    return 'Novato';
  }

  Adventurer copyWith({
    String? id,
    String? name,
    String? adventurerClass,
    int? level,
    int? health,
    int? attack,
    int? defense,
    Object? photoPath = _sentinel,
    int? goldBalance,
    int? xp,
  }) {
    return Adventurer(
      id: id ?? this.id,
      name: name ?? this.name,
      adventurerClass: adventurerClass ?? this.adventurerClass,
      level: level ?? this.level,
      health: health ?? this.health,
      attack: attack ?? this.attack,
      defense: defense ?? this.defense,
      photoPath: photoPath == _sentinel ? this.photoPath : photoPath as String?,
      goldBalance: goldBalance ?? this.goldBalance,
      xp: xp ?? this.xp,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'adventurerClass': adventurerClass,
        'level': level,
        'health': health,
        'attack': attack,
        'defense': defense,
        'photoPath': photoPath,
        'goldBalance': goldBalance,
        'xp': xp,
      };

  factory Adventurer.fromJson(Map<String, dynamic> json) => Adventurer(
        id: json['id'] as String,
        name: json['name'] as String,
        adventurerClass: json['adventurerClass'] as String,
        level: json['level'] as int,
        health: json['health'] as int,
        attack: json['attack'] as int,
        defense: json['defense'] as int,
        photoPath: json['photoPath'] as String?,
        goldBalance: json['goldBalance'] as int? ?? 0,
        xp: json['xp'] as int? ?? 0,
      );
}

// Sentinel para distinguir null explícito de "não fornecido" no copyWith de photoPath
const _sentinel = Object();
