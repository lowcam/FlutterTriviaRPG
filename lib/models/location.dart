class GameOption {
  final String label;
  final Function() action;

  GameOption({required this.label, required this.action});
}

class Location {
  final String id;
  final String title;
  final String description;
  final String backgroundImage;
  final List<GameOption> options;
  final String? regionId;
  final String? clueId; 
  final double? mapX; // 0.0 to 1.0
  final double? mapY; // 0.0 to 1.0

  Location({
    required this.id,
    required this.title,
    required this.description,
    required this.backgroundImage,
    required this.options,
    this.regionId,
    this.clueId,
    this.mapX,
    this.mapY,
  });
}
