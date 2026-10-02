/// Semantic states, independent of how supplied artwork is animated.
enum DogiMood {
  idle,
  curious,
  thinking,
  searching,
  happy,
  matchFound,
  celebrate,
  sleeping,
  confused;

  String get assetPath =>
      'assets/mascot/static/${switch (this) {
        DogiMood.thinking => 'curious',
        DogiMood.matchFound => 'celebrate',
        _ => name,
      }}.png';

  static DogiMood forMatch(int percentage) => switch (percentage) {
    >= 90 => DogiMood.matchFound,
    >= 75 => DogiMood.happy,
    _ => DogiMood.curious,
  };
}
