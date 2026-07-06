import 'dart:math';

class Dice {
  static final _random = Random();

  static int roll(int sides) {
    return _random.nextInt(sides) + 1;
  }

  static int d20() => roll(20);
}
