enum DogLevel {
  pup(0, 'Pup', 50),
  learner(1, 'Learner', 150),
  goodDog(2, 'Good Dog', 350),
  pro(3, 'Pro', 700),
  expert(4, 'Expert', 1200),
  champion(5, 'Champion', 999999);

  const DogLevel(this.value, this.label, this.xpThreshold);

  final int value;
  final String label;
  final int xpThreshold;

  static DogLevel fromXp(int xp) {
    if (xp < 50) return DogLevel.pup;
    if (xp < 150) return DogLevel.learner;
    if (xp < 350) return DogLevel.goodDog;
    if (xp < 700) return DogLevel.pro;
    if (xp < 1200) return DogLevel.expert;
    return DogLevel.champion;
  }

  DogLevel? get next {
    final idx = DogLevel.values.indexOf(this);
    if (idx < DogLevel.values.length - 1) return DogLevel.values[idx + 1];
    return null;
  }
}
