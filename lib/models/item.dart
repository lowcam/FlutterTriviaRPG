enum ItemType { consumable, weapon, armor, accessory, spellbook }

enum StatType { level, strength, armorClass, intelligence, spellCasting }

class Item {
  final String id;
  final String name;
  final String description;
  final ItemType type;
  final int price;
  final int requiredValue;
  final StatType requiredStat;
  
  // Stats
  final int? hpRestore;
  final int? strengthBonus;
  final int? acBonus;
  final int? spellBonus;
  final double? xpMultiplier;

  Item({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.price,
    this.requiredValue = 1,
    this.requiredStat = StatType.level,
    this.hpRestore,
    this.strengthBonus,
    this.acBonus,
    this.spellBonus,
    this.xpMultiplier,
  });
}
