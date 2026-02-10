import 'dart:async';
import 'dart:math';

class HrvSimulator {
  final _controller = StreamController<double>.broadcast();
  final Random _random = Random();
  Timer? _timer;
  double _current = 68;

  Stream<double> get stream => _controller.stream;
  double get current => _current;

  void start() {
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      _current += _random.nextDouble() * 4 - 2;
      _current = _current.clamp(45, 110);
      _controller.add(_current);
    });
  }

  void spike() {
    _current = 95 + _random.nextDouble() * 10;
    _controller.add(_current);
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}
