import 'item.dart';
import 'player_class.dart';

class Player {
  String name;
  String sex;
  PlayerClass? playerClass;
  int level;
  int experience;
  int hp;
  int maxHp;
  int strength;
  int intelligence;
  int armorClass;
  int spellCasting;
  int medallions;
  int statPoints = 0;
  int questionsAnswered = 0;
  int questionsCorrect = 0;
  List<Item> inventory = [];
  Item? equippedWeapon;
  Item? equippedArmor;
  Item? equippedSpellBook;

  Player({
    required this.name,
    this.sex = 'Not Stated',
    this.playerClass,
    this.level = 1,
    this.experience = 0,
    this.hp = 20,
    this.maxHp = 20,
    this.strength = 10,
    this.intelligence = 10,
    this.armorClass = 12,
    this.spellCasting = 0,
    this.medallions = 50,
  });

  int get effectiveStrength => strength + (equippedWeapon?.strengthBonus ?? 0);
  int get effectiveAC => armorClass + (equippedArmor?.acBonus ?? 0);
  int get effectiveSpellCasting => spellCasting + (equippedSpellBook?.spellBonus ?? 0);
  int get xpToNextLevel => level * 100;

  void applyClass(PlayerClass pClass) {
    playerClass = pClass;
    strength = pClass.baseStrength;
    intelligence = pClass.baseIntelligence;
    armorClass = pClass.baseAC;
    spellCasting = pClass.baseSpellCasting;
  }

  void addExperience(int amount, {bool isCombat = false, bool isTrivia = false}) {
    double multiplier = 1.0;
    
    // Class bonuses
    if (isCombat) multiplier *= (playerClass?.combatXpBonus ?? 1.0);
    if (isTrivia) multiplier *= (playerClass?.triviaXpBonus ?? 1.0);

    // Equipment bonuses
    if (equippedWeapon?.xpMultiplier != null) multiplier += equippedWeapon!.xpMultiplier!;
    if (equippedArmor?.xpMultiplier != null) multiplier += equippedArmor!.xpMultiplier!;
    
    int totalXP = (amount * multiplier).round();
    experience += totalXP;

    while (experience >= xpToNextLevel) {
      levelUp();
    }
  }

  void levelUp() {
    experience -= xpToNextLevel;
    level++;
    maxHp += 10;
    hp = maxHp;
    statPoints += 2; // Add 2 points per level
  }
}
