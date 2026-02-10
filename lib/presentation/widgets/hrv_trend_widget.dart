import 'package:flutter/material.dart';

class HrvTrendWidget extends StatelessWidget {
  final List<double> values;

  const HrvTrendWidget({
    super.key,
    required this.values,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 60),
      painter: _HrvTrendPainter(values),
    );
  }
}

class _HrvTrendPainter extends CustomPainter {
  final List<double> values;

  _HrvTrendPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minVal = values.reduce((a, b) => a < b ? a : b);
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    final range = (maxVal - minVal).abs() < 0.1 ? 1 : (maxVal - minVal);
    final paint = Paint()
      ..color = const Color(0xFF7E8CFB)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final normalized = (values[i] - minVal) / range;
      final y = size.height - normalized * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HrvTrendPainter oldDelegate) => oldDelegate.values != values;
}
