import '../models/item.dart';

class ShopData {
  static final List<Item> _items = [
    Item(
      id: 'health_potion',
      name: 'Health Potion',
      description: 'Restores 15 HP.',
      type: ItemType.consumable,
      price: 20,
      requiredValue: 1,
      requiredStat: StatType.level,
      hpRestore: 15,
    ),
    Item(
      id: 'iron_sword',
      name: 'Iron Sword',
      description: '+2 Strength and +5% XP bonus.',
      type: ItemType.weapon,
      price: 100,
      requiredValue: 12,
      requiredStat: StatType.strength,
      strengthBonus: 2,
      xpMultiplier: 0.05,
    ),
    Item(
      id: 'leather_armor',
      name: 'Leather Armor',
      description: '+2 Armor Class.',
      type: ItemType.armor,
      price: 80,
      requiredValue: 13,
      requiredStat: StatType.armorClass,
      acBonus: 2,
    ),
    Item(
      id: 'steel_blade',
      name: 'Steel Blade',
      description: '+4 Strength and +10% XP bonus.',
      type: ItemType.weapon,
      price: 300,
      requiredValue: 16,
      requiredStat: StatType.strength,
      strengthBonus: 4,
      xpMultiplier: 0.10,
    ),
    Item(
      id: 'plate_armor',
      name: 'Plate Armor',
      description: '+5 Armor Class.',
      type: ItemType.armor,
      price: 400,
      requiredValue: 18,
      requiredStat: StatType.armorClass,
      acBonus: 5,
    ),
    Item(
      id: 'scroll_knowledge',
      name: 'Scroll of Knowledge',
      description: 'Permanent +10% XP bonus when equipped (Accessory).',
      type: ItemType.accessory,
      price: 150,
      requiredValue: 14,
      requiredStat: StatType.intelligence,
      xpMultiplier: 0.10,
    ),
    Item(
      id: 'basic_grimoire',
      name: 'Basic Grimoire',
      description: '+3 Spell Casting bonus.',
      type: ItemType.spellbook,
      price: 120,
      requiredValue: 10,
      requiredStat: StatType.spellCasting,
      spellBonus: 3,
    ),
    Item(
      id: 'arcane_tome',
      name: 'Arcane Tome',
      description: '+6 Spell Casting bonus.',
      type: ItemType.spellbook,
      price: 350,
      requiredValue: 18,
      requiredStat: StatType.spellCasting,
      spellBonus: 6,
    ),
  ];

  static List<Item> getShopItems() => List.unmodifiable(_items);
  
  static Item? findItem(String? id) {
    if (id == null) return null;
    try {
      return _items.firstWhere((i) => i.id == id);
    } catch (e) {
      return null;
    }
  }
}
