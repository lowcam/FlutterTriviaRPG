class Enemy {
  final String name;
  final String description;
  int hp;
  int maxHp;
  final int strength;
  final int armorClass;
  final int xpReward;
  final int medallionReward;

  Enemy({
    required this.name,
    required this.description,
    required this.hp,
    required this.maxHp,
    required this.strength,
    required this.armorClass,
    required this.xpReward,
    required this.medallionReward,
  });

  bool get isDead => hp <= 0;
}
