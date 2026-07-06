enum PlayerClassName { warrior, mage, rogue, charlatan, academic }

class PlayerClass {
  final PlayerClassName name;
  final String displayName;
  final String description;
  final int baseStrength;
  final int baseIntelligence;
  final int baseAC;
  final int baseSpellCasting;
  final double triviaXpBonus; // Bonus XP from trivia
  final double combatXpBonus; // Bonus XP from combat
  final String specialAbility;

  PlayerClass({
    required this.name,
    required this.displayName,
    required this.description,
    required this.baseStrength,
    required this.baseIntelligence,
    required this.baseAC,
    required this.baseSpellCasting,
    this.triviaXpBonus = 1.0,
    this.combatXpBonus = 1.0,
    required this.specialAbility,
  });

  static List<PlayerClass> getClasses() {
    return [
      PlayerClass(
        name: PlayerClassName.warrior,
        displayName: 'Warrior',
        description: 'A master of arms. High physical power and defense.',
        baseStrength: 14,
        baseIntelligence: 8,
        baseAC: 14,
        baseSpellCasting: 0,
        combatXpBonus: 1.2,
        specialAbility: 'Battle Hardened: +20% XP from combat.',
      ),
      PlayerClass(
        name: PlayerClassName.mage,
        displayName: 'Mage',
        description: 'A weaver of the arcane. Master of spells and ancient knowledge.',
        baseStrength: 6,
        baseIntelligence: 12,
        baseAC: 10,
        baseSpellCasting: 16,
        triviaXpBonus: 1.2,
        specialAbility: 'Arcane Mastery: High starting Spell Casting stat.',
      ),
      PlayerClass(
        name: PlayerClassName.rogue,
        displayName: 'Rogue',
        description: 'A shadow in the night. High AC and balanced stats.',
        baseStrength: 10,
        baseIntelligence: 10,
        baseAC: 16,
        baseSpellCasting: 4,
        combatXpBonus: 1.1,
        triviaXpBonus: 1.1,
        specialAbility: 'Evasive: High starting Armor Class.',
      ),
      PlayerClass(
        name: PlayerClassName.charlatan,
        displayName: 'Charlatan',
        description: 'A silver-tongued trickster. High medallions from all sources.',
        baseStrength: 9,
        baseIntelligence: 11,
        baseAC: 11,
        baseSpellCasting: 8,
        specialAbility: 'Smooth Talker: Extra medallions from contracts.',
      ),
      PlayerClass(
        name: PlayerClassName.academic,
        displayName: 'Academic',
        description: 'A dedicated researcher. Massive bonuses to trivia.',
        baseStrength: 7,
        baseIntelligence: 16,
        baseAC: 9,
        baseSpellCasting: 5,
        triviaXpBonus: 1.4,
        specialAbility: 'Deep Research: +40% XP from trivia.',
      ),
    ];
  }
}
