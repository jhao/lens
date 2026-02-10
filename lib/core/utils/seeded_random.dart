import 'dart:math';

class SeededRandom {
  final Random _random;

  SeededRandom(String seed) : _random = Random(seed.hashCode);

  int nextInt(int max) => _random.nextInt(max);

  double nextDouble() => _random.nextDouble();
}
