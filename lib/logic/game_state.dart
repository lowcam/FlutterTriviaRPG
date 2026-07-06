import 'package:flutter/material.dart';
import 'dart:math';
import '../models/player.dart';
import '../models/location.dart';
import '../models/enemy.dart';
import '../models/question.dart';
import '../models/item.dart';
import '../models/quest.dart';
import '../models/player_class.dart';
import 'game_data.dart';
import 'dice.dart';
import 'trivia_service.dart';
import 'shop_data.dart';
import 'save_service.dart';

enum GameMode {
  landing,
  characterCreation,
  classSelection,
  introduction,
  exploring,
  trivia,
  subjectSelection,
  combat,
  shop,
  inventory,
  quests,
  map,
  gameOver,
  win,
  secondaryWin
}

class GameState extends ChangeNotifier {
  static const int maxXPGoal = 5000;
  static const String buildTimestamp = "2026-05-15 22:45";

  late Player player;
  late String currentLocationId;
  List<String> logs = [];
  late Map<String, Location> locations;
  List<Item> shopItems = ShopData.getShopItems();
  int shopkeeperMedallions = 500;

  Set<String> foundClues = {};
  final int totalCluesNeeded = 4;
  Set<String> discoveredLocations = {'oakvale_square'};
  bool mainQuestCompleted = false;
  Set<String> answeredQuestionIds = {};

  final List<String> regionProgression = [
    'oakvale',
    'scholars_peak',
    'shadowgrove',
    'arcane_reach'
  ];

  final Map<String, String> regionSquares = {
    'oakvale': 'oakvale_square',
    'scholars_peak': 'scholars_peak_square',
    'shadowgrove': 'shadowgrove_square',
    'arcane_reach': 'arcane_reach_square'
  };

  List<Quest> availableQuests = [
    Quest(
      id: 'wolf_quest',
      title: 'The Wolf Menace',
      description: 'A pack of wolves is attacking livestock near Oakvale.',
      objective: 'Defeat the Alpha Wolf in the Howling Den.',
      xpReward: 100,
      medallionReward: 50,
      targetLocationId: 'wolf_den',
      regionId: 'oakvale',
    ),
    Quest(
      id: 'hermit_quest',
      title: 'The Silent Scholar',
      description:
          'A hermit near Scholar\'s Peak has stolen a University scroll.',
      objective: 'Answer the Hermit\'s riddles to retrieve the scroll.',
      xpReward: 150,
      medallionReward: 75,
      targetLocationId: 'abandoned_shack',
      regionId: 'scholars_peak',
    ),
    Quest(
      id: 'wizard_catalyst',
      title: 'The Arcane Catalyst',
      description:
          'The Wizard of Arcane Reach needs a rare crystal from a hidden deep grotto.',
      objective: 'Find the Catalyst in the depths of the Crystalline Grotto.',
      xpReward: 300,
      medallionReward: 200,
      targetLocationId: 'catalyst_cave',
      regionId: 'shadowgrove',
    ),
    Quest(
      id: 'university_exam',
      title: 'The Master\'s Exam',
      description:
          'The High Master of Arcane Reach is looking for an honorary master.',
      objective: 'Pass the advanced trivia challenges in the Master\'s Hall.',
      xpReward: 500,
      medallionReward: 300,
      targetLocationId: 'masters_hall',
      regionId: 'arcane_reach',
    ),
  ];

  GameMode mode = GameMode.landing;
  GameMode? _previousMode;
  Enemy? currentEnemy;
  Question? currentQuestion;
  String? activeQuestId;
  bool isCombatTrivia = false;
  bool isFixedSubjectTrivia = false;
  String? playedTriviaLocationId;
  String? workedAtLocationId;
  int triviaSessionRemaining = 0;
  int triviaSessionCorrect = 0;
  List<String> availableSubjects = [
    "Sports",
    "Science & Nature",
    "Computers",
    "Mathematics",
    "Gadgets",
    "Geography",
    "History",
    "Animals",
    "Film",
    "Board Games",
    "Music",
    "Vehicles"
  ];

  List<String> usedSubjects = [];
  String? currentFixedSubject;

  GameState() {
    player = Player(name: "");
    currentLocationId = "oakvale_square";
    _updateLocations();
  }

  // --- Serialization ---
  Map<String, dynamic> toMap() {
    return {
      'player': {
        'name': player.name,
        'sex': player.sex,
        'level': player.level,
        'experience': player.experience,
        'hp': player.hp,
        'maxHp': player.maxHp,
        'strength': player.strength,
        'intelligence': player.intelligence,
        'armorClass': player.armorClass,
        'spellCasting': player.spellCasting,
        'medallions': player.medallions,
        'statPoints': player.statPoints,
        'questionsAnswered': player.questionsAnswered,
        'questionsCorrect': player.questionsCorrect,
        'className': player.playerClass?.name.name,
        'inventory': player.inventory.map((item) => item.id).toList()..sort(),
        'equippedWeaponId': player.equippedWeapon?.id,
        'equippedArmorId': player.equippedArmor?.id,
        'equippedSpellBookId': player.equippedSpellBook?.id,
      },
      'currentLocationId': currentLocationId,
      'foundClues': foundClues.toList()..sort(),
      'discoveredLocations': discoveredLocations.toList()..sort(),
      'answeredQuestionIds': answeredQuestionIds.toList()..sort(),
      'activeQuestId': activeQuestId,
      'mainQuestCompleted': mainQuestCompleted,
      'questStatuses': {
        for (var q in availableQuests) q.id: q.status.name
      },
      'shopkeeperMedallions': shopkeeperMedallions,
    };
  }

  // --- Save/Load ---
  Future<void> exportSave() async {
    await SaveService.exportToFile(this);
    addLog("Save file exported.");
  }

  Future<void> loadGame({bool fromFile = true}) async {
    try {
      Map<String, dynamic>? data = await SaveService.loadFromPicker(addLog);
      if (data != null) {
        _applySaveData(data);
        addLog("Game Loaded Successfully!");
        mode = GameMode.exploring;
      } else {
        addLog("ERROR: Corrupted save file detected!");
      }
      notifyListeners();
    } catch (e) {
      addLog("ERROR: Loading failed - $e");
      notifyListeners();
    }
  }

  void _applySaveData(Map<String, dynamic> data) {
    try {
      var pData = Map<String, dynamic>.from(data['player']);
      player = Player(
        name: pData['name'] ?? "Hero",
        sex: pData['sex'] ?? "Not Stated",
        level: pData['level'] ?? 1,
        experience: pData['experience'] ?? 0,
        hp: pData['hp'] ?? 20,
        maxHp: pData['maxHp'] ?? 20,
        strength: pData['strength'] ?? 10,
        intelligence: pData['intelligence'] ?? 10,
        armorClass: pData['armorClass'] ?? 10,
        spellCasting: pData['spellCasting'] ?? 0,
        medallions: pData['medallions'] ?? 50,
      );
      player.statPoints = pData['statPoints'] ?? 0;
      player.questionsAnswered = pData['questionsAnswered'] ?? 0;
      player.questionsCorrect = pData['questionsCorrect'] ?? 0;

      if (pData['className'] != null) {
        try {
          PlayerClassName cn = PlayerClassName.values
              .firstWhere((e) => e.name == pData['className']);
          player.playerClass =
              PlayerClass.getClasses().firstWhere((c) => c.name == cn);
        } catch (e) { /* Class not found */ }
      }
      
      // Safe Item Reconstruction
      List<String> invIds = List<String>.from(pData['inventory'] ?? []);
      player.inventory = invIds
          .map((id) => ShopData.findItem(id))
          .whereType<Item>()
          .toList();
          
      player.equippedWeapon = ShopData.findItem(pData['equippedWeaponId']);
      player.equippedArmor = ShopData.findItem(pData['equippedArmorId']);
      player.equippedSpellBook = ShopData.findItem(pData['equippedSpellBookId']);

      currentLocationId = data['currentLocationId'] ?? "oakvale_square";
      foundClues = Set<String>.from(data['foundClues'] ?? []);
      discoveredLocations = Set<String>.from(data['discoveredLocations'] ?? ['oakvale_square']);
      answeredQuestionIds = Set<String>.from(data['answeredQuestionIds'] ?? []);
      activeQuestId = data['activeQuestId'];
      mainQuestCompleted = data['mainQuestCompleted'] ?? false;
      shopkeeperMedallions = data['shopkeeperMedallions'] ?? 500;

      // Restore Quests safely
      Map<String, dynamic> qStats = Map<String, dynamic>.from(data['questStatuses'] ?? {});
      for (var q in availableQuests) {
        if (qStats.containsKey(q.id)) {
          try {
            q.status = QuestStatus.values.firstWhere((e) => e.name == qStats[q.id]);
          } catch (e) { /* Status not found */ }
        }
      }
      _updateLocations();
    } catch (e) {
      debugPrint("MAPPER ERROR: $e");
      throw Exception("Invalid data structure in save file.");
    }
  }

  void startNewGame() {
    mode = GameMode.characterCreation;
    notifyListeners();
  }

  void finishCharacterCreation(String name, String sex) {
    player.name = name;
    player.sex = sex;
    mode = GameMode.classSelection;
    notifyListeners();
  }

  void selectClass(PlayerClass pClass) {
    player.applyClass(pClass);
    mode = GameMode.introduction;
    notifyListeners();
  }

  void startExploring() {
    mode = GameMode.exploring;
    addLog("Welcome to Oakvale, ${player.name}!");
    notifyListeners();
  }

  void _updateLocations() {
    Set<String> activeIds = {};
    if (activeQuestId != null) activeIds.add(activeQuestId!);
    locations = GameData.getLocations(moveTo,
        finalTownUnlocked: finalTownUnlocked, activeQuests: activeIds);

    // Auto-discover sub-locations for all discovered regions
    Set<String> discoveredRegions = {};
    for (var locId in discoveredLocations) {
      if (locations.containsKey(locId) && locations[locId]!.regionId != null) {
        discoveredRegions.add(locations[locId]!.regionId!);
      }
    }

    for (var loc in locations.values) {
      if (loc.regionId != null && discoveredRegions.contains(loc.regionId)) {
        discoveredLocations.add(loc.id);
      }
    }

    // Ensure discovered quest targets remain discovered while active
    if (activeQuestId == 'wolf_quest') discoveredLocations.add('wolf_den');
    if (activeQuestId == 'hermit_quest') {
      discoveredLocations.add('abandoned_shack');
    }
    if (activeQuestId == 'university_exam') {
      discoveredLocations.add('masters_hall');
    }
  }

  Location get currentLocation {
    return locations[currentLocationId] ??
        locations['oakvale_square'] ??
        locations.values.first;
  }

  String get currentRegionId {
    return currentLocation.regionId ?? 'oakvale';
  }

  List<Quest> get visibleQuests {
    // Collect discovered regions
    Set<String> discoveredRegions = {};
    for (var locId in discoveredLocations) {
      if (locations.containsKey(locId) && locations[locId]!.regionId != null) {
        discoveredRegions.add(locations[locId]!.regionId!);
      }
    }

    return availableQuests.where((q) {
      bool isCompleted = q.status == QuestStatus.completed;
      bool isDiscoveredRegion = discoveredRegions.contains(q.regionId);
      bool isCurrentRegion = q.regionId == currentRegionId;
      
      // Hide if it's a future region that hasn't been discovered yet
      if (!isDiscoveredRegion) return false;
      
      // Show if completed OR if it's the quest for the region we are currently in
      return isCompleted || isCurrentRegion;
    }).toList();
  }

  bool get finalTownUnlocked =>
      discoveredLocations.contains('aunts_estate_square');

  void addLog(String message) {
    logs.insert(0, message);
    if (logs.length > 50) logs.removeLast();
    notifyListeners();
  }

  void toggleInventory() {
    if (mode == GameMode.inventory) {
      mode = _previousMode ?? GameMode.exploring;
      _previousMode = null;
    } else {
      _previousMode = mode;
      mode = GameMode.inventory;
    }
    notifyListeners();
  }

  void openShop() {
    mode = GameMode.shop;
    notifyListeners();
  }

  void closeShop() {
    mode = GameMode.exploring;
    notifyListeners();
  }

  void openQuests() {
    mode = GameMode.quests;
    notifyListeners();
  }

  void closeQuests() {
    mode = GameMode.exploring;
    notifyListeners();
  }

  void openMap() {
    mode = GameMode.map;
    notifyListeners();
  }

  void closeMap() {
    mode = GameMode.exploring;
    notifyListeners();
  }

  void continueExploring() {
    mainQuestCompleted = true;
    mode = GameMode.exploring;
    addLog("Exploring further...");
    notifyListeners();
  }

  void acceptQuest(Quest quest) {
    quest.status = QuestStatus.active;
    activeQuestId = quest.id;
    _updateLocations();
    closeQuests();
    notifyListeners();
  }

  void _completeQuest(String questId) {
    final quest = availableQuests.firstWhere((q) => q.id == questId);
    quest.status = QuestStatus.completed;
    
    // If the player is in the quest location, move them back to the town square
    if (currentLocationId == quest.targetLocationId) {
      currentLocationId = regionSquares[quest.regionId] ?? 'oakvale_square';
    }

    activeQuestId = null;
    player.addExperience(quest.xpReward);
    player.medallions += quest.medallionReward;
    if (player.experience >= maxXPGoal) mode = GameMode.secondaryWin;

    addLog("QUEST COMPLETE: ${quest.title}!");

    // Progression logic
    _checkRegionProgression(quest.regionId);

    _updateLocations();
    notifyListeners();
  }

  void _checkRegionProgression(String regionId) {
    // Check if all quests in this region are completed
    bool allCompleted = availableQuests
        .where((q) => q.regionId == regionId)
        .every((q) => q.status == QuestStatus.completed);

    if (allCompleted) {
      int currentIndex = regionProgression.indexOf(regionId);
      if (currentIndex != -1 && currentIndex < regionProgression.length - 1) {
        String nextRegion = regionProgression[currentIndex + 1];
        String nextSquare = regionSquares[nextRegion]!;
        if (!discoveredLocations.contains(nextSquare)) {
          discoveredLocations.add(nextSquare);
          addLog("You have earned knowledge of a new town: ${locations[nextSquare]?.title ?? nextRegion}!");
        }
      } else if (currentIndex == regionProgression.length - 1) {
        // Last region completed, unlock final boss
        if (!discoveredLocations.contains('aunts_estate_square')) {
          discoveredLocations.add('aunts_estate_square');
          addLog("CRITICAL KNOWLEDGE: You finally know where the Aunt is being kept! The Final Battle awaits at the Golden Estate.");
        }
      }
    }
  }

  void moveTo(String locationId) {
    if (mode == GameMode.map) mode = GameMode.exploring;
    if (mode != GameMode.exploring) return;
    if (locationId == 'map_screen') {
      openMap();
      return;
    }
    if (locationId == 'shop_trigger') {
      openShop();
      return;
    }
    if (locationId == 'notice_board') {
      openQuests();
      return;
    }
    if (locationId == 'trivia_trigger') {
      startLocationTrivia();
      return;
    }
    if (locationId == 'trivia_selection_trigger') {
      startResearchTrivia();
      return;
    }
    if (locationId == 'combat_trigger') {
      _startCombat();
      return;
    }
    if (locationId == 'win_trigger') {
      // Final Battle check? Let's just make it win for now or add a final boss.
      _startCombat(isQuest: true, questId: 'final_boss');
      return;
    }
    if (locationId == 'quest_combat_wolf') {
      _startCombat(isQuest: true, questId: 'wolf_quest');
      return;
    }
    if (locationId == 'quest_combat_catalyst') {
      _startCombat(isQuest: true, questId: 'wizard_catalyst');
      return;
    }
    if (locationId == 'quest_trivia_hermit') {
      _startTrivia(currentLocationId, isQuest: true, questId: 'hermit_quest');
      return;
    }
    if (locationId == 'rest_trigger') {
      player.hp = player.maxHp;
      notifyListeners();
      return;
    }
    if (locationId == 'work_farm') {
      if (workedAtLocationId == currentLocationId) {
        addLog("You are too tired to work more here today!");
      } else {
        int xpGained = Random().nextInt(10) + 1;
        int hpLost = Random().nextInt(5) + 1;
        
        player.addExperience(xpGained);
        player.hp -= hpLost;
        workedAtLocationId = currentLocationId;
        
        addLog("You helped with chores. Gained $xpGained XP but lost $hpLost HP.");
        
        if (player.hp <= 0) {
          mode = GameMode.gameOver;
          addLog("You worked yourself to death...");
        }
      }
      notifyListeners();
      return;
    }
    if (locationId == 'explore_action') {
      addLog("You searched the area but found nothing but hay and dust.");
      notifyListeners();
      return;
    }
    if (locations.containsKey(locationId)) {
      if (!discoveredLocations.contains(locationId) &&
          !locationId.contains('trigger')) {
        addLog("You haven't discovered that location yet!");
        return;
      }
      if (locationId != currentLocationId) {
        playedTriviaLocationId = null; // Reset trivia availability when moving
        workedAtLocationId = null; // Reset work availability when moving
      }
      if (Random().nextDouble() < 0.25 && !locationId.endsWith('_square')) {
        _triggerRandomEncounter(locationId);
      } else {
        currentLocationId = locationId;
        String? clueId = currentLocation.clueId;
        if (clueId != null && !foundClues.contains(clueId)) {
          foundClues.add(clueId);
          String desc = GameData.getClueDescription(clueId);
          addLog("CLUE FOUND: $desc");
        }
      }
      notifyListeners();
    }
  }

  void _triggerRandomEncounter(String target) {
    if (Random().nextBool()) {
      _startCombat();
    } else {
      _startTrivia(target);
    }
  }

  void _startCombat({bool isQuest = false, String? questId}) {
    mode = GameMode.combat;

    if (isQuest) {
      if (questId == 'wolf_quest') {
        currentEnemy = Enemy(
          name: "Alpha Wolf",
          description:
              "The leader of the pack that has been terrorizing Oakvale. It snarls at you with bloodshot eyes.",
          hp: 35,
          maxHp: 35,
          strength: 4,
          armorClass: 12,
          xpReward: 0,
          medallionReward: 0,
        );
      } else if (questId == 'wizard_catalyst') {
        currentEnemy = Enemy(
          name: "Grotto Guardian",
          description: "A magical construct made of stone and crystal. It hums with a dangerous frequency.",
          hp: 50,
          maxHp: 50,
          strength: 5,
          armorClass: 13,
          xpReward: 0,
          medallionReward: 0,
        );
      } else if (questId == 'final_boss') {
        currentEnemy = Enemy(
          name: "The Greedy Baron",
          description:
              "He has captured your Aunt and wants her medallions. He draws a golden blade.",
          hp: 100,
          maxHp: 100,
          strength: 8,
          armorClass: 15,
          xpReward: 1000,
          medallionReward: 0,
        );
      } else {
        currentEnemy = Enemy(
          name: "Quest Guardian",
          description: "A formidable opponent guarding your objective.",
          hp: 40,
          maxHp: 40,
          strength: 5,
          armorClass: 13,
          xpReward: 0,
          medallionReward: 0,
        );
      }
    } else {
      // Random non-quest encounters
      final random = Random();
      final enemies = [
        {
          'name': 'Highway Bandit',
          'desc':
              'A desperate man with a rusted blade, looking for easy medallions.',
          'hp': 20,
          'ac': 11,
          'str': 3,
          'xp': 60,
          'gold': 25
        },
        {
          'name': 'Corrupted Peasant',
          'desc':
              'Driven mad by the dark ages, they mistake you for a royal tax collector.',
          'hp': 18,
          'ac': 10,
          'str': 2,
          'xp': 50,
          'gold': 15
        },
        {
          'name': 'Shadow Stalker',
          'desc':
              'A creature of pure darkness that has strayed too far from Shadowgrove.',
          'hp': 22,
          'ac': 12,
          'str': 4,
          'xp': 80,
          'gold': 30
        },
        {
          'name': 'Wild Boar',
          'desc': 'An angry, tusking beast protecting its territory.',
          'hp': 25,
          'ac': 11,
          'str': 4,
          'xp': 70,
          'gold': 0
        },
      ];

      final e = enemies[random.nextInt(enemies.length)];
      currentEnemy = Enemy(
        name: e['name'] as String,
        description: e['desc'] as String,
        hp: e['hp'] as int,
        maxHp: e['hp'] as int,
        strength: e['str'] as int,
        armorClass: e['ac'] as int,
        xpReward: e['xp'] as int,
        medallionReward: e['gold'] as int,
      );
    }

    addLog("BATTLE: You are facing a ${currentEnemy!.name}!");
    addLog(currentEnemy!.description);
  }

  void attackEnemy() {
    if (currentEnemy == null) return;
    int roll = Dice.d20();
    int bonus = (player.effectiveStrength - 10) ~/ 2;
    if (roll + bonus >= currentEnemy!.armorClass) {
      currentEnemy!.hp -= (Dice.roll(6) + bonus);
      addLog("You hit the enemy!");
    } else {
      addLog("You missed!");
    }
    _checkEnemyDefeated();
    if (mode == GameMode.combat) {
      _enemyTurn();
    }
    notifyListeners();
  }

  void _checkEnemyDefeated() {
    if (currentEnemy!.isDead) {
      if (activeQuestId != null && (currentEnemy!.name.contains("Alpha Wolf") || currentEnemy!.name.contains("Guardian") || currentEnemy!.name.contains("Grotto Guardian"))) {
         _completeQuest(activeQuestId!);
      } else if (currentEnemy!.name.contains("Greedy Baron")) {
          mode = GameMode.win;
          addLog("You have defeated the Greedy Baron and rescued your Aunt!");
          return;
      } else {
        player.addExperience(currentEnemy!.xpReward, isCombat: true);
        player.medallions += currentEnemy!.medallionReward;
        addLog(
            "Defeated! Gained ${currentEnemy!.xpReward} XP and ${currentEnemy!.medallionReward} M.");
      }
      mode = player.experience >= maxXPGoal
          ? GameMode.secondaryWin
          : GameMode.exploring;
      currentEnemy = null;
    }
  }

  void _enemyTurn() {
    if (Dice.d20() + currentEnemy!.strength >= player.effectiveAC) {
      int dmg = Dice.roll(4) + currentEnemy!.strength;
      player.hp -= dmg;
      addLog("Enemy hit you for $dmg damage!");
    } else {
      addLog("Enemy missed!");
    }
    if (player.hp <= 0) mode = GameMode.gameOver;
  }

  void startCombatTrivia() {
    isCombatTrivia = true;
    _startTrivia(currentLocationId);
  }

  QuestionDifficulty _calculateDifficulty() {
    int intel = player.intelligence;
    if (intel < 13) return QuestionDifficulty.easy;
    if (intel < 18) return QuestionDifficulty.medium;
    return QuestionDifficulty.hard;
  }

  void startLocationTrivia() {
    if (playedTriviaLocationId == currentLocationId) {
      addLog("You've already played trivia here recently. Come back later!");
      return;
    }
    if (player.medallions < 5) {
      addLog("You need 5 Medallions to enter the trivia game!");
      return;
    }

    player.medallions -= 5;
    playedTriviaLocationId = currentLocationId;
    triviaSessionRemaining = 5;
    triviaSessionCorrect = 0;
    usedSubjects = [];
    isFixedSubjectTrivia = false;
    currentFixedSubject = null;
    
    addLog("Paid 5 M to enter. Trivia session started! (5 questions)");
    startTriviaSelection();
  }

  void startTriviaSelection() {
    mode = GameMode.subjectSelection;
    notifyListeners();
  }

  void startResearchTrivia() {
    if (playedTriviaLocationId == currentLocationId) {
      addLog("You've already researched here recently. Try another town!");
      return;
    }
    if (player.medallions < 5) {
      addLog("You need 5 Medallions to access the research materials!");
      return;
    }
    player.medallions -= 5;
    playedTriviaLocationId = currentLocationId;
    triviaSessionRemaining = 5;
    triviaSessionCorrect = 0;
    isFixedSubjectTrivia = true;
    currentFixedSubject = null;
    
    startTriviaSelection();
  }

  void selectSubject(String subject) {
    if (isFixedSubjectTrivia) {
      currentFixedSubject = subject;
      _startTrivia(currentLocationId, subject: subject);
    } else {
      usedSubjects.add(subject);
      _startTrivia(currentLocationId, subject: subject);
    }
  }

  Future<void> _startTrivia(String loc,
      {bool isQuest = false, String? questId, String? subject}) async {
    mode = GameMode.trivia;
    currentQuestion = null; // Clear old question to show loader
    notifyListeners();

    QuestionDifficulty diff = _calculateDifficulty();

    if (!isCombatTrivia) {
      addLog("Question ${6 - triviaSessionRemaining} of 5...");
    }

    addLog("Difficulty: ${diff.name.toUpperCase()} challenge!");
    if (subject != null) addLog("Subject: $subject");

    try {
      currentQuestion = await TriviaService.fetchRemoteQuestion(diff,
              subject: subject, excludeIds: answeredQuestionIds) ??
          TriviaService.getLocalQuestion(diff,
              subject: subject, excludeIds: answeredQuestionIds);

      // If absolutely no questions left, allow duplicates by resetting (rare case)
      currentQuestion ??= await TriviaService.fetchRemoteQuestion(diff,
              subject: subject) ??
          TriviaService.getLocalQuestion(diff, subject: subject);
    } catch (e) {
      addLog("Trivia Connection Error. Check your internet.");
    }

    if (currentQuestion == null) {
      addLog("The library is exhausted! Try another subject or town.");
      mode = GameMode.exploring;
    }

    notifyListeners();
  }

  void answerTrivia(int index) {
    if (currentQuestion == null) return;
    player.questionsAnswered++;
    answeredQuestionIds.add(currentQuestion!.id);

    if (index == currentQuestion!.correctAnswerIndex) {
      player.questionsCorrect++;
      if (isCombatTrivia) {
        addLog("Correct! You get a free hit!");
        isCombatTrivia = false;
        mode = GameMode.combat;
        int bonus = (player.effectiveStrength - 10) ~/ 2;
        int dmg = Dice.roll(8) + bonus;
        currentEnemy!.hp -= dmg;
        addLog("Free hit dealt $dmg damage!");
        _checkEnemyDefeated();
      } else {
        triviaSessionCorrect++;
        int xp = 20;
        if (currentQuestion!.difficulty == QuestionDifficulty.medium) xp = 40;
        if (currentQuestion!.difficulty == QuestionDifficulty.hard) xp = 80;

        player.addExperience(xp, isTrivia: true);
        player.medallions += 2;
        addLog("Correct! Gained $xp XP and 2 Medallions.");

        _checkTriviaSessionEnd();
      }
    } else {
      String correctAns = currentQuestion!.options[currentQuestion!.correctAnswerIndex];
      if (isCombatTrivia) {
        addLog("Incorrect! The correct answer was: $correctAns");
        addLog("The enemy counter-attacks!");
        isCombatTrivia = false;
        mode = GameMode.combat;
        _enemyTurn();
      } else {
        addLog("Incorrect! The correct answer was: $correctAns");
        _checkTriviaSessionEnd();
      }
    }
    notifyListeners();
  }

  void _checkTriviaSessionEnd() {
    triviaSessionRemaining--;
    if (triviaSessionRemaining <= 0) {
      addLog("Trivia Session Over! Score: $triviaSessionCorrect/5");
      if (triviaSessionCorrect >= 3) {
        int bonusM = triviaSessionCorrect * 2;
        player.medallions += bonusM;
        addLog("Bonus for good performance: $bonusM Medallions!");
      }

      if (activeQuestId != null && (currentLocationId == 'abandoned_shack' || currentLocationId == 'masters_hall')) {
        _completeQuest(activeQuestId!);
      }

      mode = player.experience >= maxXPGoal
          ? GameMode.secondaryWin
          : GameMode.exploring;
    } else {
      if (isFixedSubjectTrivia) {
        _startTrivia(currentLocationId, subject: currentFixedSubject);
      } else {
        startTriviaSelection();
      }
    }
  }

  void buyItem(Item item) {
    if (!canAffordAndEquip(item)) {
      addLog(
          "Your ${item.requiredStat.name} is too low to purchase ${item.name}!");
      return;
    }
    if (player.medallions >= item.price) {
      player.medallions -= item.price;
      shopkeeperMedallions += item.price;
      player.inventory.add(item);
      addLog("Bought ${item.name}.");
    } else {
      addLog("Not enough medallions!");
    }
    notifyListeners();
  }

  bool canAffordAndEquip(Item item) {
    int currentStatValue = 0;
    switch (item.requiredStat) {
      case StatType.level:
        currentStatValue = player.level;
        break;
      case StatType.strength:
        currentStatValue = player.strength;
        break;
      case StatType.armorClass:
        currentStatValue = player.armorClass;
        break;
      case StatType.intelligence:
        currentStatValue = player.intelligence;
        break;
      case StatType.spellCasting:
        currentStatValue = player.spellCasting;
        break;
    }
    return currentStatValue >= item.requiredValue;
  }

  void sellItem(Item item) {
    int price = (item.price * 0.5).floor();
    if (shopkeeperMedallions >= price) {
      if (player.equippedWeapon == item) player.equippedWeapon = null;
      if (player.equippedArmor == item) player.equippedArmor = null;
      player.inventory.remove(item);
      player.medallions += price;
      shopkeeperMedallions -= price;
      addLog("Sold ${item.name} for $price M.");
    } else {
      addLog("Shopkeeper is out of money!");
    }
    notifyListeners();
  }

  void useItem(Item item) {
    if (item.type == ItemType.consumable) {
      int restore = item.hpRestore ?? 0;
      player.hp = (player.hp + restore).clamp(0, player.maxHp);
      player.inventory.remove(item);
      addLog("Used ${item.name}. Restored $restore HP.");
    } else if (item.type == ItemType.weapon) {
      player.equippedWeapon = item;
      addLog("Equipped ${item.name}.");
    } else if (item.type == ItemType.armor) {
      player.equippedArmor = item;
      addLog("Equipped ${item.name}.");
    } else if (item.type == ItemType.spellbook) {
      player.equippedSpellBook = item;
      addLog("Equipped ${item.name}.");
    }
    notifyListeners();
  }

  void goToMainMenu() {
    mode = GameMode.landing;
    notifyListeners();
  }

  void increaseStrength() {
    if (player.statPoints > 0) {
      player.strength++;
      player.statPoints--;
      addLog("Increased Strength!");
      notifyListeners();
    }
  }

  void increaseIntelligence() {
    if (player.statPoints > 0) {
      player.intelligence++;
      player.statPoints--;
      addLog("Increased Intelligence!");
      notifyListeners();
    }
  }

  void increaseArmorClass() {
    if (player.statPoints > 0) {
      player.armorClass++;
      player.statPoints--;
      addLog("Increased Armor Class!");
      notifyListeners();
    }
  }

  void increaseSpellCasting() {
    if (player.statPoints > 0) {
      player.spellCasting++;
      player.statPoints--;
      addLog("Increased Spell Casting!");
      notifyListeners();
    }
  }

  void castSpell() {
    if (currentEnemy == null) return;

    int roll = Dice.d20();
    int bonus = (player.effectiveSpellCasting - 10) ~/ 2;
    int total = roll + bonus;

    addLog(
        "You cast a spell! Roll: $roll + $bonus = $total vs AC ${currentEnemy!.armorClass}");

    if (total >= currentEnemy!.armorClass) {
      int damage = Dice.roll(6) + Dice.roll(6) + bonus;
      currentEnemy!.hp -= damage;
      addLog("The spell erupts! Dealt $damage magic damage.");
    } else {
      addLog("The spell fizzles!");
    }

    _checkEnemyDefeated();
    if (mode == GameMode.combat) {
      _enemyTurn();
    }
    notifyListeners();
  }

  void restartGame() {
    player = Player(name: "");
    currentLocationId = "oakvale_square";
    foundClues.clear();
    activeQuestId = null;
    mainQuestCompleted = false;
    discoveredLocations = {'oakvale_square'};
    answeredQuestionIds = {};
    _previousMode = null;
    for (var q in availableQuests) {
      q.status = QuestStatus.available;
    }
    _updateLocations();
    mode = GameMode.characterCreation;
    logs = ["Game Restarted!"];
    notifyListeners();
  }
}
