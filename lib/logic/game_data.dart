import '../models/location.dart';

class GameData {
  static Map<String, Location> getLocations(Function(String) onNavigate,
      {bool finalTownUnlocked = false, Set<String> activeQuests = const {}}) {
    Map<String, Location> locations = {
      // --- REGION 1: OAKVALE ---
      'oakvale_square': Location(
        id: 'oakvale_square',
        regionId: 'oakvale',
        title: 'Oakvale Town Square',
        description:
            'A bustling square in the town of Oakvale. The air smells of pine and fresh bread.',
        backgroundImage: 'assets/images/oakvale.jpg',
        mapX: 0.5,
        mapY: 0.7,
        options: [
          GameOption(
              label: 'View Notice Board (Quests)',
              action: () => onNavigate('notice_board')),
          GameOption(
              label: 'Go to the Farm', action: () => onNavigate('oakvale_farm')),
          GameOption(
              label: 'Visit the Oakvale Inn',
              action: () => onNavigate('oakvale_inn')),
          GameOption(
              label: 'Visit the Stables',
              action: () => onNavigate('oakvale_stables')),
          GameOption(
              label: 'Town Square Trivia (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'View World Map', action: () => onNavigate('map_screen')),
        ],
      ),
      'oakvale_farm': Location(
        id: 'oakvale_farm',
        regionId: 'oakvale',
        title: 'Green Pastures Farm',
        description:
            'Sunlight bathes the golden fields. A perfect place to find clues about your Aunt.',
        backgroundImage: 'assets/images/farm.jpg',
        clueId: 'clue_mountains',
        options: [
          GameOption(
              label: 'Help with chores (Work)',
              action: () => onNavigate('work_farm')),
          GameOption(
              label: 'Farmer\'s Almanac Trivia (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'Back to Square', action: () => onNavigate('oakvale_square')),
        ],
      ),
      'oakvale_inn': Location(
        id: 'oakvale_inn',
        regionId: 'oakvale',
        title: 'The Traveler\'s Rest',
        description:
            'Warm hearth and cold ale. The innkeeper has seen many travelers pass through.',
        backgroundImage: 'assets/images/inn.jpg',
        options: [
          GameOption(
              label: 'Browse Shop', action: () => onNavigate('shop_trigger')),
          GameOption(
              label: 'Join Trivia Night (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'Rest (Heal)', action: () => onNavigate('rest_trigger')),
          GameOption(
              label: 'Back to Square', action: () => onNavigate('oakvale_square')),
        ],
      ),
      'oakvale_stables': Location(
        id: 'oakvale_stables',
        regionId: 'oakvale',
        title: 'Village Stables',
        description: 'The smell of hay and horses. A worker is looking for someone to challenge in trivia.',
        backgroundImage: 'assets/images/stables.jpg',
        options: [
          GameOption(
              label: 'Stables Trivia Challenge (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'Search for Items', action: () => onNavigate('explore_action')),
          GameOption(
              label: 'Back to Square', action: () => onNavigate('oakvale_square')),
        ],
      ),

      // --- REGION 2: SCHOLAR\'S PEAK ---
      'scholars_peak_square': Location(
        id: 'scholars_peak_square',
        regionId: 'scholars_peak',
        title: 'Scholar\'s Peak Square',
        description: 'A quiet town perched on a snowy mountain ridge.',
        backgroundImage: 'assets/images/scholars_peak.jpg',
        mapX: 0.5,
        mapY: 0.2,
        options: [
          GameOption(
              label: 'Research Contracts (Quests)',
              action: () => onNavigate('notice_board')),
          GameOption(
              label: 'The Grand Library', action: () => onNavigate('library')),
          GameOption(
              label: 'The University', action: () => onNavigate('university')),
          GameOption(
              label: 'Peak Trivia Challenge (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'View World Map', action: () => onNavigate('map_screen')),
        ],
      ),
      'library': Location(
        id: 'library',
        regionId: 'scholars_peak',
        title: 'The Grand Library',
        description: 'Ancient stone walls lined with thousands of dusty tomes.',
        backgroundImage: 'assets/images/library.jpg',
        clueId: 'clue_shadows',
        options: [
          GameOption(
              label: 'Research Trivia (Cost: 5 M)',
              action: () => onNavigate('trivia_selection_trigger')),
          GameOption(
              label: 'Back to Square',
              action: () => onNavigate('scholars_peak_square')),
        ],
      ),
      'university': Location(
        id: 'university',
        regionId: 'scholars_peak',
        title: 'The Great University',
        description:
            'Young scholars and old masters debate the secrets of the world.',
        backgroundImage: 'assets/images/university.jpg',
        options: [
          GameOption(
              label: 'Academic Trivia Exam (Cost: 5 M)',
              action: () => onNavigate('trivia_selection_trigger')),
          GameOption(
              label: 'Back to Square',
              action: () => onNavigate('scholars_peak_square')),
        ],
      ),

      // --- REGION 3: SHADOWGROVE ---
      'shadowgrove_square': Location(
        id: 'shadowgrove_square',
        regionId: 'shadowgrove',
        title: 'Shadowgrove Square',
        description:
            'Mist clings to the dark oak buildings. Silence rules the streets.',
        backgroundImage: 'assets/images/shadowgrove.jpg',
        mapX: 0.2,
        mapY: 0.5,
        options: [
          GameOption(
              label: 'Bounty Board (Quests)',
              action: () => onNavigate('notice_board')),
          GameOption(
              label: 'The Dark Cave', action: () => onNavigate('dark_cave')),
          GameOption(
              label: 'The Eerie Inn', action: () => onNavigate('eerie_inn')),
          GameOption(
              label: 'Gloomy Trivia Night (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'View World Map', action: () => onNavigate('map_screen')),
        ],
      ),
      'dark_cave': Location(
        id: 'dark_cave',
        regionId: 'shadowgrove',
        title: 'The Dark Cave',
        description: 'Dripping water and the smell of rot. Danger is near.',
        backgroundImage: 'assets/images/cave.jpg',
        clueId: 'clue_monsters',
        options: [
          GameOption(
              label: 'Explore (Combat)',
              action: () => onNavigate('combat_trigger')),
          GameOption(
              label: 'Cryptic Cave Riddles (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'Back to Square',
              action: () => onNavigate('shadowgrove_square')),
        ],
      ),
      'eerie_inn': Location(
        id: 'eerie_inn',
        regionId: 'shadowgrove',
        title: 'The Eerie Inn',
        description: 'Shadows seem to move on their own here.',
        backgroundImage: 'assets/images/inn_dark.jpg',
        options: [
          GameOption(
              label: 'Cryptic Trivia (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'Browse Shop', action: () => onNavigate('shop_trigger')),
          GameOption(
              label: 'Back to Square',
              action: () => onNavigate('shadowgrove_square')),
        ],
      ),

      // --- REGION 4: ARCANE REACH ---
      'arcane_reach_square': Location(
        id: 'arcane_reach_square',
        regionId: 'arcane_reach',
        title: 'Arcane Reach Square',
        description:
            'Buildings of strange architecture float slightly above the ground.',
        backgroundImage: 'assets/images/arcane_reach.jpg',
        mapX: 0.8,
        mapY: 0.5,
        options: [
          GameOption(
              label: 'Guild Contracts (Quests)',
              action: () => onNavigate('notice_board')),
          GameOption(
              label: 'The Wizard Tower',
              action: () => onNavigate('wizard_tower')),
          GameOption(
              label: 'Arcane Trivia (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'Magic Shop', action: () => onNavigate('shop_trigger')),
          GameOption(
              label: 'View World Map', action: () => onNavigate('map_screen')),
        ],
      ),
      'wizard_tower': Location(
        id: 'wizard_tower',
        regionId: 'arcane_reach',
        title: 'The Azure Wizard Tower',
        description: 'A spire of blue crystal that reaches for the stars.',
        backgroundImage: 'assets/images/tower.jpg',
        clueId: 'clue_illusion',
        options: [
          GameOption(
              label: 'Wizardly Riddles (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'Practice (Combat)',
              action: () => onNavigate('combat_trigger')),
          GameOption(
              label: 'Back to Square',
              action: () => onNavigate('arcane_reach_square')),
        ],
      ),
    };

    // Add active quest locations as buttons to their respective region squares
    if (activeQuests.contains('wolf_quest')) {
      locations['oakvale_square']!.options.insert(1, GameOption(label: 'GO TO THE HOWLING DEN (Quest)', action: () => onNavigate('wolf_den')));
    }
    if (activeQuests.contains('hermit_quest')) {
      locations['scholars_peak_square']!.options.insert(1, GameOption(label: 'GO TO THE HERMIT SHACK (Quest)', action: () => onNavigate('abandoned_shack')));
    }
    if (activeQuests.contains('wizard_catalyst')) {
      locations['shadowgrove_square']!.options.insert(1, GameOption(label: 'GO TO THE CRYSTALLINE GROTTO (Quest)', action: () => onNavigate('catalyst_cave')));
    }
    if (activeQuests.contains('university_exam')) {
      locations['arcane_reach_square']!.options.insert(1, GameOption(label: 'GO TO THE MASTER\'S HALL (Quest)', action: () => onNavigate('masters_hall')));
    }
    // Note: dark_cave and university are already in their respective squares, so no extra button needed for those quests.

    if (activeQuests.contains('wolf_quest')) {
      locations['wolf_den'] = Location(
        id: 'wolf_den',
        regionId: 'oakvale',
        title: 'The Howling Den',
        description: 'A dark lair filled with the bones of livestock.',
        backgroundImage: 'assets/images/den.jpg',
        mapX: 0.4,
        mapY: 0.8,
        options: [
          GameOption(
              label: 'Fight the Alpha (Combat)',
              action: () => onNavigate('quest_combat_wolf')),
          GameOption(
              label: 'Alpha Wolf Riddles (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'Back to Square', action: () => onNavigate('oakvale_square')),
        ],
      );
    }
    if (activeQuests.contains('hermit_quest')) {
      locations['abandoned_shack'] = Location(
        id: 'abandoned_shack',
        regionId: 'scholars_peak',
        title: 'The Hermit\'s Shack',
        description: 'A crumbling hut at the edge of the world.',
        backgroundImage: 'assets/images/shack.jpg',
        mapX: 0.6,
        mapY: 0.1,
        options: [
          GameOption(
              label: 'Answer Riddles (Trivia) (Quest)',
              action: () => onNavigate('quest_trivia_hermit')),
          GameOption(
              label: 'Hermit\'s Wisdom Trivia (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'Back to Square',
              action: () => onNavigate('scholars_peak_square')),
        ],
      );
    }
    if (activeQuests.contains('wizard_catalyst')) {
      locations['catalyst_cave'] = Location(
        id: 'catalyst_cave',
        regionId: 'shadowgrove',
        title: 'Crystalline Grotto',
        description: 'A hidden cavern where glowing crystals hum with arcane power.',
        backgroundImage: 'assets/images/cave.jpg',
        mapX: 0.1,
        mapY: 0.6,
        options: [
          GameOption(
              label: 'Defeat Grotto Guardian (Combat)',
              action: () => onNavigate('quest_combat_catalyst')),
          GameOption(
              label: 'Crystalline Trivia (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'Back to Square',
              action: () => onNavigate('shadowgrove_square')),
        ],
      );
    }

    if (activeQuests.contains('university_exam')) {
      locations['masters_hall'] = Location(
        id: 'masters_hall',
        regionId: 'arcane_reach',
        title: 'The Master\'s Hall',
        description: 'A grand chamber where the High Masters of Arcane Reach test the worthy.',
        backgroundImage: 'assets/images/university.jpg',
        mapX: 0.85,
        mapY: 0.4,
        options: [
          GameOption(
              label: 'Begin the Master\'s Exam (Trivia)',
              action: () => onNavigate('trivia_selection_trigger')),
          GameOption(
              label: 'Back to Square',
              action: () => onNavigate('arcane_reach_square')),
        ],
      );
    }

    if (finalTownUnlocked) {
      locations['aunts_estate_square'] = Location(
        id: 'aunts_estate_square',
        regionId: 'aunts_estate',
        title: 'The Golden Estate',
        description:
            'A massive manor of white stone and gold leaf. Your Aunt is here, guarded by the Greedy Baron.',
        backgroundImage: 'assets/images/estate.jpg',
        mapX: 0.5,
        mapY: 0.45,
        options: [
          GameOption(label: 'Face the Baron (FINAL BATTLE)', action: () => onNavigate('win_trigger')),
          GameOption(
              label: 'Gardens (Combat)',
              action: () => onNavigate('combat_trigger')),
          GameOption(
              label: 'Estate Trivia Night (Cost: 5 M)',
              action: () => onNavigate('trivia_trigger')),
          GameOption(
              label: 'View World Map', action: () => onNavigate('map_screen')),
        ],
      );
    }

    return locations;
  }

  static String getClueDescription(String clueId) {
    switch (clueId) {
      case 'clue_mountains':
        return "Matilda was seen heading towards the northern mountains, Scholar's Peak.";
      case 'clue_shadows':
        return "A traveler mentioned a lady matching Matilda's description was looking for rare herbs in Shadowgrove.";
      case 'clue_monsters':
        return "A merchant escaped a bandit attack and saw a woman being escorted by guards toward the Arcane Reach.";
      case 'clue_illusion':
        return "The Baron has Matilda locked away in his Golden Estate, hidden by arcane veils.";
      default:
        return "A mysterious hint about your Aunt.";
    }
  }

  // Helper for static logic
  static void addLogStatic(String msg) {
    // This is just a placeholder action
  }
}
