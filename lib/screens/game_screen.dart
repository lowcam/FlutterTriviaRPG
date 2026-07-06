import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/game_state.dart';
import '../logic/game_data.dart';
import '../models/location.dart';
import '../models/item.dart';
import '../models/quest.dart';
import '../models/player_class.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();
    final showGameUI = gameState.mode != GameMode.landing &&
        gameState.mode != GameMode.characterCreation &&
        gameState.mode != GameMode.classSelection &&
        gameState.mode != GameMode.introduction;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final hideLogsOnMobile = isMobile &&
            (gameState.mode == GameMode.inventory ||
                gameState.mode == GameMode.shop ||
                gameState.mode == GameMode.map ||
                gameState.mode == GameMode.characterCreation ||
                gameState.mode == GameMode.classSelection ||
                gameState.mode == GameMode.introduction);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Trivia RPG'),
            centerTitle: true,
            actions: showGameUI
                ? [
                    if (!isMobile) _buildStats(context),
                    IconButton(
                      icon: const Icon(Icons.inventory),
                      onPressed: () =>
                          context.read<GameState>().toggleInventory(),
                    )
                  ]
                : null,
          ),
          body: Consumer<GameState>(
            builder: (context, gameState, child) {
              return Stack(
                children: [
                  _buildBackground(gameState),
                  SafeArea(
                    child: Column(
                      children: [
                        if (isMobile && showGameUI)
                          _buildMobileStats(player: gameState.player),
                        Expanded(
                            flex: 3,
                            child: _buildMainContent(
                                context, gameState, isMobile)),
                        if (!hideLogsOnMobile && gameState.logs.isNotEmpty)
                          Expanded(flex: 2, child: _buildLogs(gameState)),
                        _buildBottomInterface(gameState, isMobile),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildMobileStats({required dynamic player}) {
    return Container(
      color: Colors.black54,
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text('HP: ${player.hp}/${player.maxHp}',
              style: const TextStyle(color: Colors.white, fontSize: 12)),
          Text('XP: ${player.experience}',
              style: const TextStyle(color: Colors.white, fontSize: 12)),
          Text('${player.medallions} M',
              style: const TextStyle(
                  color: Colors.amber,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildBackground(GameState gameState) {
    String assetPath = "";
    if (gameState.mode == GameMode.map) {
      assetPath = "assets/images/map.jpg";
    } else if (gameState.mode == GameMode.characterCreation ||
        gameState.mode == GameMode.classSelection ||
        gameState.mode == GameMode.introduction ||
        gameState.mode == GameMode.landing) {
      assetPath = "assets/images/intro.jpg";
    } else {
      assetPath = gameState.currentLocation.backgroundImage;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        image: DecorationImage(
          image: AssetImage(assetPath),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.4), BlendMode.darken),
          onError: (exception, stackTrace) {},
        ),
      ),
    );
  }

  Widget _buildStats(BuildContext context) {
    final player = context.watch<GameState>().player;
    if (player.name.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('HP: ${player.hp}/${player.maxHp} | XP: ${player.experience}',
                style: const TextStyle(fontSize: 12, color: Colors.white)),
            Text('${player.medallions} Medallions',
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.amber[400],
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(
      BuildContext context, GameState gameState, bool isMobile) {
    switch (gameState.mode) {
      case GameMode.landing:
        return _buildLandingScreen(gameState, isMobile);
      case GameMode.characterCreation:
        return _buildCharacterCreation(gameState, isMobile);
      case GameMode.classSelection:
        return _buildClassSelection(gameState, isMobile);
      case GameMode.introduction:
        return _buildIntroduction(gameState, isMobile);
      case GameMode.combat:
        return _buildCombatView(gameState, isMobile);
      case GameMode.trivia:
        return _buildTriviaView(gameState, isMobile);
      case GameMode.subjectSelection:
        return _buildSubjectSelectionView(gameState, isMobile);
      case GameMode.shop:
        return _buildShopView(gameState, isMobile);
      case GameMode.inventory:
        return _buildInventoryView(context, gameState, isMobile);
      case GameMode.quests:
        return _buildQuestsView(gameState, isMobile);
      case GameMode.map:
        return _buildMapView(gameState, isMobile);
      case GameMode.gameOver:
        return _buildGameOverView(gameState, isMobile);
      case GameMode.win:
        return _buildWinView(gameState, isMobile);
      case GameMode.secondaryWin:
        return _buildSecondaryWinView(gameState, isMobile);
      case GameMode.exploring:
        return _buildLocationInfo(gameState.currentLocation, isMobile);
    }
  }

  Widget _buildLandingScreen(GameState gameState, bool isMobile) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(isMobile ? 20 : 30),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.amber, width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("TRIVIA RPG",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.amber,
                          fontSize: isMobile ? 32 : 42,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 5)),
                  const Text("A Fantasy Dark Ages Tale",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white70, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 30),
                  _buildLandingButton("NEW JOURNEY", Colors.amber,
                      () => gameState.startNewGame()),
                  const SizedBox(height: 15),
                  _buildLandingButton("IMPORT SAVE FILE (.json)", Colors.brown,
                      () => gameState.loadGame(fromFile: true)),
                ],
              ),
            ),
            if (gameState.logs.isNotEmpty) ...[
              const SizedBox(height: 20),
              Container(
                height: isMobile ? 120 : 150,
                width: isMobile ? 300 : 350,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white24),
                ),
                child: ListView.builder(
                  itemCount: gameState.logs.length,
                  itemBuilder: (context, index) => Text(
                    gameState.logs[index],
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLandingButton(
      String label, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: color, foregroundColor: Colors.white),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildCharacterCreation(GameState gameState, bool isMobile) {
    final nameController = TextEditingController();
    String selectedSex = 'Not Stated';
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(15)),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Text("Character Creation",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Character Name")),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: selectedSex,
              items: ['Male', 'Female', 'Not Stated']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (val) => selectedSex = val!,
              decoration: const InputDecoration(labelText: "Sex"),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  gameState.finishCharacterCreation(
                      nameController.text, selectedSex);
                }
              },
              child: const Text("Continue"),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildClassSelection(GameState gameState, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          const Text("Select Your Class",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Expanded(
            child: ListView(
              children: PlayerClass.getClasses()
                  .map((pClass) => Card(
                        child: ListTile(
                          title: Text(pClass.displayName),
                          subtitle: Text(
                              "${pClass.description}\n${pClass.specialAbility}"),
                          onTap: () => gameState.selectClass(pClass),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroduction(GameState gameState, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 30),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Text("A Humble Beginning",
              style: TextStyle(
                  fontSize: isMobile ? 22 : 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown[800])),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text(
                    "Listen closely, ${gameState.player.name}. While others are off slaying dragons or conquering kingdoms, you find yourself on a much more... practical mission. Your Aunt Matilda, famous for two things—her massive collection of gold medallions and her tendency to wander off into dangerous places while looking for the perfect tea leaf—has gone missing once again. Your pockets are lighter than a feather in a gale, and quite frankly, the 'inheritance' she always promised isn't going to collect itself.",
                    style: TextStyle(fontSize: isMobile ? 15 : 18, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "You've tracked her as far as the sleepy town of Oakvale, though your 'tracking' mostly involved following a trail of peculiar riddle-books and discarded silk scarves. You have a few coins, a slightly questionable set of skills, and a burning desire to find her before she accidentally funds a whole new wing of a university or, worse, gets eaten by a wolf with a taste for eccentric relatives. It's time to talk to the locals, solve some riddles, and maybe hit a bandit or two. Auntie is out there somewhere, and more importantly, so is her gold!",
                    style: TextStyle(fontSize: isMobile ? 15 : 18, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => gameState.startExploring(),
            style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                textStyle:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            child: const Text("Onward to Oakvale!"),
          )
        ],
      ),
    );
  }

  Widget _buildInventoryView(
      BuildContext context, GameState gameState, bool isMobile) {
    final player = gameState.player;
    double xpProgress = player.experience / player.xpToNextLevel;
    double hpProgress = player.hp / player.maxHp;

    return DefaultTabController(
      length: 3,
      child: Container(
        padding: EdgeInsets.all(isMobile ? 10 : 20),
        margin: EdgeInsets.all(isMobile ? 10 : 20),
        decoration: BoxDecoration(
            color: Colors.blueGrey[50]!.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(15)),
        child: Column(
          children: [
            Text("CHARACTER MENU",
                style: TextStyle(
                    fontSize: isMobile ? 20 : 24, fontWeight: FontWeight.bold)),
            const TabBar(
              tabs: [
                Tab(text: "Stats", icon: Icon(Icons.person)),
                Tab(text: "Inventory", icon: Icon(Icons.backpack)),
                Tab(text: "Clues", icon: Icon(Icons.search)),
              ],
              labelColor: Colors.blueGrey,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: TabBarView(
                children: [
                  _buildStatsTab(gameState, player, hpProgress, xpProgress, isMobile),
                  _buildInventoryTab(gameState, player, isMobile),
                  _buildCluesTab(gameState, isMobile),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(
                    onPressed: () => gameState.exportSave(),
                    child: const Text("Export Save (.json)")),
                ElevatedButton(
                    onPressed: () =>
                        _showMainMenuConfirmation(context, gameState),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[900],
                        foregroundColor: Colors.white),
                    child: const Text("Main Menu")),
                ElevatedButton(
                    onPressed: () => gameState.toggleInventory(),
                    child: const Text("Close")),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              "Build: ${GameState.buildTimestamp}",
              style: const TextStyle(fontSize: 9, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsTab(GameState gameState, dynamic player, double hpProgress, double xpProgress, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: Colors.blueGrey[100],
          borderRadius: BorderRadius.circular(10)),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Text(
                "${player.name} | Level ${player.level} ${player.playerClass?.displayName}",
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            // Health Bar
            const Text("Health",
                style:
                    TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 20,
                  child: LinearProgressIndicator(
                    value: hpProgress,
                    backgroundColor: Colors.grey[300],
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Text("${player.hp} / ${player.maxHp}",
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(blurRadius: 2, color: Colors.black54)
                        ])),
              ],
            ),
            const SizedBox(height: 12),
            // XP Bar
            const Text("Experience",
                style:
                    TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 20,
                  child: LinearProgressIndicator(
                    value: xpProgress,
                    backgroundColor: Colors.grey[300],
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Text("${player.experience} / ${player.xpToNextLevel}",
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(blurRadius: 2, color: Colors.black54)
                        ])),
              ],
            ),
            const Divider(height: 30),
            if (player.statPoints > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text("Available Stat Points: ${player.statPoints}",
                    style: TextStyle(
                        color: Colors.orange[900],
                        fontWeight: FontWeight.bold)),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColWithAction(
                    "STR",
                    player.effectiveStrength.toString(),
                    "Strength: Increases physical damage and attack rolls.",
                    player.statPoints > 0
                        ? () => gameState.increaseStrength()
                        : null),
                _buildStatColWithAction(
                    "AC",
                    player.effectiveAC.toString(),
                    "Armor Class: Makes it harder for enemies to hit you.",
                    player.statPoints > 0
                        ? () => gameState.increaseArmorClass()
                        : null),
                _buildStatColWithAction(
                    "INT",
                    player.intelligence.toString(),
                    "Intelligence: Affects trivia difficulty and rewards.",
                    player.statPoints > 0
                        ? () => gameState.increaseIntelligence()
                        : null),
                _buildStatColWithAction(
                    "SC",
                    player.effectiveSpellCasting.toString(),
                    "Spell Casting: Increases magical damage and spell success.",
                    player.statPoints > 0
                        ? () => gameState.increaseSpellCasting()
                        : null),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(),
            Text(
                "Equipped Weapon: ${player.equippedWeapon?.name ?? 'None'}",
                style: const TextStyle(fontSize: 11)),
            Text(
                "Equipped Armor: ${player.equippedArmor?.name ?? 'None'}",
                style: const TextStyle(fontSize: 11)),
            Text(
                "Equipped Spellbook: ${player.equippedSpellBook?.name ?? 'None'}",
                style: const TextStyle(fontSize: 11)),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Trivia Stats:",
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
                Text(
                  "Accuracy: ${player.questionsAnswered == 0 ? 0 : (player.questionsCorrect / player.questionsAnswered * 100).toStringAsFixed(1)}%",
                  style: TextStyle(fontSize: 12, color: Colors.blue[900]),
                ),
              ],
            ),
            Text(
              "Answered: ${player.questionsAnswered} | Correct: ${player.questionsCorrect}",
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryTab(GameState gameState, dynamic player, bool isMobile) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Text("CARRYING", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        ),
        Expanded(
          child: player.inventory.isEmpty
              ? const Center(child: Text("Your backpack is empty."))
              : ListView.builder(
                  itemCount: player.inventory.length,
                  itemBuilder: (context, index) {
                    final item = player.inventory[index];
                    bool isEq = player.equippedWeapon == item ||
                        player.equippedArmor == item ||
                        player.equippedSpellBook == item;
                    return Card(
                      color: isEq ? Colors.blue[50] : null,
                      child: ListTile(
                        dense: isMobile,
                        title: Text(item.name + (isEq ? " (Eq)" : "")),
                        subtitle: Text(item.description,
                            style: const TextStyle(fontSize: 11)),
                        trailing: ElevatedButton(
                            onPressed:
                                isEq ? null : () => gameState.useItem(item),
                            child: Text(item.type == ItemType.consumable ? "Use" : "Equip")),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showMainMenuConfirmation(BuildContext context, GameState gameState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Return to Main Menu?"),
        content: const Text(
            "Are you sure you want to do this? You will not be able to come back to your current journey unless you have saved or exported your game."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Stay")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              gameState.goToMainMenu();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Return to Menu"),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColWithAction(
      String label, String value, String message, VoidCallback? onAdd) {
    return Tooltip(
      message: message,
      child: Column(
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 10,
                  color: Colors.blueGrey[700],
                  decoration: TextDecoration.underline,
                  decorationStyle: TextDecorationStyle.dotted)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              if (onAdd != null)
                IconButton(
                  icon: const Icon(Icons.add_circle,
                      color: Colors.green, size: 20),
                  onPressed: onAdd,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.only(left: 4),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapView(GameState gameState, bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Container(
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.amber, width: 2)),
          child: Stack(
            children: [
              Center(
                  child: Text("WORLD MAP",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 24 : 32,
                          fontWeight: FontWeight.bold))),
              ...gameState.locations.values
                  .where((loc) =>
                      gameState.discoveredLocations.contains(loc.id) &&
                      loc.mapX != null)
                  .map((loc) {
                return Positioned(
                  left: (loc.mapX! * w * 0.8),
                  top: (loc.mapY! * h * 0.8),
                  child: GestureDetector(
                    onTap: () => gameState.moveTo(loc.id),
                    child: Column(children: [
                      Icon(Icons.location_on,
                          color: loc.id == gameState.currentLocationId
                              ? Colors.red
                              : Colors.amber,
                          size: isMobile ? 24 : 30),
                      Text(loc.title,
                          style: TextStyle(
                              color: Colors.white, fontSize: isMobile ? 7 : 8)),
                    ]),
                  ),
                );
              }),
              Positioned(
                  bottom: 10,
                  right: 10,
                  child: ElevatedButton(
                      onPressed: () => gameState.closeMap(),
                      child: const Text("Close"))),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWinView(GameState gameState, bool isMobile) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("QUEST COMPLETE",
                style: TextStyle(
                    color: Colors.amber, fontSize: isMobile ? 24 : 32)),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: () => gameState.continueExploring(),
                child: const Text("Continue Exploring")),
            const SizedBox(height: 10),
            ElevatedButton(
                onPressed: () => gameState.restartGame(),
                child: const Text("New Journey")),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryWinView(GameState gameState, bool isMobile) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
            color: Colors.amber[100]!.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 80),
            Text("LEGENDARY HERO",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: isMobile ? 24 : 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: () => gameState.restartGame(),
                child: const Text("Restart")),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestsView(GameState gameState, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.green[50]!.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          const Text("NOTICE BOARD",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Expanded(
            child: ListView.builder(
              itemCount: gameState.visibleQuests.length,
              itemBuilder: (context, index) {
                final quest = gameState.visibleQuests[index];
                return ListTile(
                  dense: isMobile,
                  title: Text(quest.title),
                  subtitle: Text(quest.description,
                      style: const TextStyle(fontSize: 11)),
                  trailing: quest.status == QuestStatus.completed
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : ElevatedButton(
                          onPressed: (quest.status == QuestStatus.active)
                              ? null
                              : () => gameState.acceptQuest(quest),
                          child: Text(quest.status == QuestStatus.active
                              ? "Active"
                              : "Accept")),
                );
              },
            ),
          ),
          ElevatedButton(
              onPressed: () => gameState.closeQuests(),
              child: const Text("Close"))
        ],
      ),
    );
  }

  Widget _buildShopView(GameState gameState, bool isMobile) {
    return DefaultTabController(
        length: 2,
        child: Container(
          padding: EdgeInsets.all(isMobile ? 10 : 20),
          margin: EdgeInsets.all(isMobile ? 10 : 20),
          decoration: BoxDecoration(
              color: Colors.amber[50]!.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(15)),
          child: Column(children: [
            Text("INN SHOP",
                style: TextStyle(
                    fontSize: isMobile ? 20 : 24, fontWeight: FontWeight.bold)),
            Text("Shopkeeper: ${gameState.shopkeeperMedallions} M",
                style: const TextStyle(fontSize: 12)),
            const TabBar(
                tabs: [Tab(text: "Buy"), Tab(text: "Sell")],
                labelColor: Colors.brown),
            Expanded(
                child: TabBarView(children: [
              ListView.builder(
                  itemCount: gameState.shopItems.length,
                  itemBuilder: (c, i) {
                    final item = gameState.shopItems[i];
                    bool canBuy = gameState.canAffordAndEquip(item);
                    String reqLabel = "";
                    switch (item.requiredStat) {
                      case StatType.level:
                        reqLabel = "Lvl";
                        break;
                      case StatType.strength:
                        reqLabel = "STR";
                        break;
                      case StatType.armorClass:
                        reqLabel = "AC";
                        break;
                      case StatType.intelligence:
                        reqLabel = "INT";
                        break;
                      case StatType.spellCasting:
                        reqLabel = "SC";
                        break;
                    }

                    return ListTile(
                      dense: isMobile,
                      title: Text(item.name,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          "${item.description}\nPrice: ${item.price} M | Req. $reqLabel: ${item.requiredValue}",
                          style: const TextStyle(fontSize: 11)),
                      trailing: ElevatedButton(
                          onPressed:
                              canBuy ? () => gameState.buyItem(item) : null,
                          child: const Text("Buy")),
                    );
                  }),
              ListView.builder(
                  itemCount: gameState.player.inventory.length,
                  itemBuilder: (c, i) {
                    final item = gameState.player.inventory[i];
                    int sellPrice = (item.price * 0.5).floor();
                    return ListTile(
                      dense: isMobile,
                      title:
                          Text(item.name, style: const TextStyle(fontSize: 14)),
                      subtitle: Text("Value: $sellPrice M",
                          style: const TextStyle(fontSize: 11)),
                      trailing: ElevatedButton(
                          onPressed: () => gameState.sellItem(item),
                          child: const Text("Sell")),
                    );
                  }),
            ])),
            ElevatedButton(
                onPressed: () => gameState.closeShop(),
                child: const Text("Leave"))
          ]),
        ));
  }

  Widget _buildLocationInfo(Location location, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(15)),
      child: SingleChildScrollView(
        child: Column(children: [
          Text(location.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: isMobile ? 20 : 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(location.description,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: isMobile ? 15 : 18)),
        ]),
      ),
    );
  }

  Widget _buildCombatView(GameState gameState, bool isMobile) {
    final enemy = gameState.currentEnemy!;
    final player = gameState.player;
    return Container(
      padding: EdgeInsets.all(isMobile ? 10 : 20),
      margin: EdgeInsets.all(isMobile ? 10 : 20),
      decoration: BoxDecoration(
          color: Colors.red[50]!.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.red, width: 2)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("COMBAT!",
                style: TextStyle(
                    fontSize: isMobile ? 24 : 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.red)),
            const SizedBox(height: 10),
            // Enemy Section
            Text(enemy.name,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(enemy.description,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
            const SizedBox(height: 5),
            LinearProgressIndicator(
              value: enemy.hp / enemy.maxHp,
              backgroundColor: Colors.grey[300],
              color: Colors.red,
              minHeight: 8,
            ),
            Text("Enemy HP: ${enemy.hp} / ${enemy.maxHp}",
                style: const TextStyle(fontSize: 10)),

            const Divider(height: 20, color: Colors.red),

            // Player Section
            Text("YOU (${player.name})",
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            LinearProgressIndicator(
              value: player.hp / player.maxHp,
              backgroundColor: Colors.grey[300],
              color: Colors.green,
              minHeight: 8,
            ),
            Text("Your HP: ${player.hp} / ${player.maxHp}",
                style: const TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildTriviaView(GameState gameState, bool isMobile) {
    final question = gameState.currentQuestion;
    if (question == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.blue[50]!.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.blue, width: 2)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(gameState.isCombatTrivia ? "COMBAT RIDDLE!" : "RIDDLE!",
              style: TextStyle(
                  fontSize: isMobile ? 20 : 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800])),
          Text("Subject: ${question.subject}",
              style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: Text(question.text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: isMobile ? 16 : 18,
                      fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOverView(GameState gameState, bool isMobile) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("YOU HAVE FALLEN",
                style: TextStyle(
                    color: Colors.red,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: () => gameState.restartGame(),
                child: const Text("Restart")),
          ],
        ),
      ),
    );
  }

  Widget _buildLogs(GameState gameState) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(10)),
      child: ListView.builder(
          itemCount: gameState.logs.length,
          itemBuilder: (c, i) => Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                child: Text(gameState.logs[i],
                    style: const TextStyle(color: Colors.white, fontSize: 11)),
              )),
    );
  }

  Widget _buildSubjectSelectionView(GameState gameState, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.blue[50]!.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.blue, width: 2)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("CHOOSE YOUR SUBJECT",
              style: TextStyle(
                  fontSize: isMobile ? 18 : 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800])),
          const SizedBox(height: 10),
          const Text("Select a high-level subject to be tested on.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14)),
          const SizedBox(height: 15),
          Expanded(
            child: ListView(
              children: gameState.availableSubjects
                  .where((s) => !gameState.usedSubjects.contains(s))
                  .map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: _buildButton(s, Colors.blue[700]!,
                            () => gameState.selectSubject(s)),
                      ))
                  .toList(),
            ),
          ),
          TextButton(
              onPressed: () => gameState.closeQuests(),
              child: const Text("Cancel")),
        ],
      ),
    );
  }

  Widget _buildBottomInterface(GameState gameState, bool isMobile) {
    if (gameState.mode != GameMode.exploring &&
        gameState.mode != GameMode.combat &&
        gameState.mode != GameMode.trivia) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: EdgeInsets.all(isMobile ? 10 : 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: isMobile ? 180 : 300),
        child: SingleChildScrollView(
          child: Column(
            children: _getOptions(gameState),
          ),
        ),
      ),
    );
  }

  List<Widget> _getOptions(GameState gameState) {
    if (gameState.mode == GameMode.combat) {
      return [
        _buildButton(
            "Standard Attack", Colors.red, () => gameState.attackEnemy()),
        _buildButton("Cast a Spell", Colors.purple, () => gameState.castSpell()),
        _buildButton("Riddle for Free Hit", Colors.blue,
            () => gameState.startCombatTrivia()),
      ];
    }
    if (gameState.mode == GameMode.trivia) {
      final question = gameState.currentQuestion;
      if (question == null) {
        return [const Center(child: CircularProgressIndicator())];
      }

      return question.options
          .asMap()
          .entries
          .map((e) => _buildButton(
              e.value, Colors.blue, () => gameState.answerTrivia(e.key)))
          .toList();
    }
    return gameState.currentLocation.options
        .map((o) => _buildButton(o.label, Colors.brown, o.action))
        .toList();
  }

  Widget _buildButton(String label, Color color, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: SizedBox(
        width: double.infinity,
        height: 45,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: color, foregroundColor: Colors.white),
          onPressed: onPressed,
          child: Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14)),
        ),
      ),
    );
  }

  Widget _buildCluesTab(GameState gameState, bool isMobile) {
    final clues = gameState.foundClues.toList()..sort();
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Text("DISCOVERED CLUES",
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        ),
        Expanded(
          child: clues.isEmpty
              ? const Center(child: Text("You haven't found any clues yet."))
              : ListView.builder(
                  itemCount: clues.length,
                  itemBuilder: (context, index) {
                    final clueId = clues[index];
                    final description = GameData.getClueDescription(clueId);
                    return Card(
                      child: ListTile(
                        dense: isMobile,
                        leading: const Icon(Icons.search, color: Colors.amber),
                        title: Text("Clue #${index + 1}"),
                        subtitle: Text(description,
                            style: const TextStyle(fontSize: 12)),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
