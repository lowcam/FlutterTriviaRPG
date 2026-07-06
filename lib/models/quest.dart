enum QuestStatus { available, active, completed }

class Quest {
  final String id;
  final String title;
  final String description;
  final String objective;
  final int xpReward;
  final int medallionReward;
  final String targetLocationId; // The "hidden" location that opens
  final String regionId; // The region this quest belongs to
  QuestStatus status;

  Quest({
    required this.id,
    required this.title,
    required this.description,
    required this.objective,
    required this.xpReward,
    required this.medallionReward,
    required this.targetLocationId,
    required this.regionId,
    this.status = QuestStatus.available,
  });
}
