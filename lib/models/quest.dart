class Quest {
  final String id;
  final String title;
  final String region;
  final String difficulty;
  final int reward;
  final String description;
  final String targetMonster;

  const Quest({
    required this.id,
    required this.title,
    required this.region,
    required this.difficulty,
    required this.reward,
    required this.description,
    required this.targetMonster,
  });

  Quest copyWith({
    String? id,
    String? title,
    String? region,
    String? difficulty,
    int? reward,
    String? description,
    String? targetMonster,
  }) {
    return Quest(
      id: id ?? this.id,
      title: title ?? this.title,
      region: region ?? this.region,
      difficulty: difficulty ?? this.difficulty,
      reward: reward ?? this.reward,
      description: description ?? this.description,
      targetMonster: targetMonster ?? this.targetMonster,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'region': region,
        'difficulty': difficulty,
        'reward': reward,
        'description': description,
        'targetMonster': targetMonster,
      };

  factory Quest.fromJson(Map<String, dynamic> json) => Quest(
        id: json['id'] as String,
        title: json['title'] as String,
        region: json['region'] as String,
        difficulty: json['difficulty'] as String,
        reward: json['reward'] as int,
        description: json['description'] as String,
        targetMonster: json['targetMonster'] as String,
      );
}
