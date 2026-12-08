import 'dart:convert';
import 'package:flutter/material.dart';
import '../theme.dart';

/// Shows a base64 photo, or a gradient placeholder if there is none.
class ItemPhoto extends StatelessWidget {
  final String? base64;
  final double? width;
  final double height;
  final double radius;
  final bool isLost;

  const ItemPhoto({
    super.key,
    required this.base64,
    this.width,
    this.height = 80,
    this.radius = 14,
    this.isLost = true,
  });

  @override
  Widget build(BuildContext context) {
    final child = base64 == null
        ? Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              gradient:
                  isLost ? AppColors.lostGradient : AppColors.foundGradient,
            ),
            child: Icon(Icons.inventory_2_outlined,
                color: Colors.white.withOpacity(0.9), size: height * 0.4),
          )
        : Image.memory(base64Decode(base64!),
            width: width, height: height, fit: BoxFit.cover);
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);
  }
}

class TypeBadge extends StatelessWidget {
  final bool isLost;
  const TypeBadge({super.key, required this.isLost});

  @override
  Widget build(BuildContext context) {
    final color = isLost ? AppColors.lost : AppColors.found;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(isLost ? Icons.search : Icons.check_circle_outline,
            size: 13, color: color),
        const SizedBox(width: 4),
        Text(isLost ? 'LOST' : 'FOUND',
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 11,
                letterSpacing: 0.6)),
      ]),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final bool resolved;
  const StatusBadge({super.key, required this.resolved});

  @override
  Widget build(BuildContext context) {
    final color = resolved ? AppColors.muted : AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(resolved ? Icons.verified : Icons.hourglass_top,
            size: 13, color: color),
        const SizedBox(width: 4),
        Text(resolved ? 'RESOLVED' : 'OPEN',
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 11,
                letterSpacing: 0.6)),
      ]),
    );
  }
}
