class Monster {
  final String index;
  final String name;
  final String type;
  final String size;
  final int hitPoints;
  final int armorClass;
  final double challengeRating;

  const Monster({
    required this.index,
    required this.name,
    required this.type,
    required this.size,
    required this.hitPoints,
    required this.armorClass,
    required this.challengeRating,
  });

  // Used for items in the listing (only index + name available)
  factory Monster.fromListJson(Map<String, dynamic> json) => Monster(
        index: json['index'] as String,
        name: json['name'] as String,
        type: '',
        size: '',
        hitPoints: 0,
        armorClass: 0,
        challengeRating: 0,
      );

  // Used for the detail endpoint (full object)
  factory Monster.fromDetailJson(Map<String, dynamic> json) {
    final acList = json['armor_class'] as List<dynamic>?;
    final acValue = acList != null && acList.isNotEmpty
        ? (acList[0] as Map<String, dynamic>)['value'] as int? ?? 0
        : 0;
    return Monster(
      index: json['index'] as String,
      name: json['name'] as String,
      type: json['type'] as String? ?? '',
      size: json['size'] as String? ?? '',
      hitPoints: json['hit_points'] as int? ?? 0,
      armorClass: acValue,
      challengeRating: ((json['challenge_rating'] ?? 0) as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'index': index,
        'name': name,
        'type': type,
        'size': size,
        'hitPoints': hitPoints,
        'armorClass': armorClass,
        'challengeRating': challengeRating,
      };

  factory Monster.fromJson(Map<String, dynamic> json) => Monster(
        index: json['index'] as String,
        name: json['name'] as String,
        type: json['type'] as String? ?? '',
        size: json['size'] as String? ?? '',
        hitPoints: json['hitPoints'] as int? ?? 0,
        armorClass: json['armorClass'] as int? ?? 0,
        challengeRating: ((json['challengeRating'] ?? 0) as num).toDouble(),
      );
}
