import 'package:flutter/material.dart';

import '../../domain/entities/lens_card.dart';

class LensCardWidget extends StatelessWidget {
  final LensCard card;
  final bool selected;
  final VoidCallback? onTap;

  const LensCardWidget({
    super.key,
    required this.card,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(card.colorSeed);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(20),
        width: 260,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? color : Colors.transparent, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(card.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(card.description, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
