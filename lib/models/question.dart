enum QuestionDifficulty { easy, medium, hard }

class Question {
  final String id;
  final String text;
  final List<String> options;
  final int correctAnswerIndex;
  final String subject;
  final int xpReward;
  final QuestionDifficulty difficulty;

  Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctAnswerIndex,
    required this.subject,
    this.xpReward = 20,
    this.difficulty = QuestionDifficulty.easy,
  });
}
