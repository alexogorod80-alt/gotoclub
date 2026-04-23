import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class ShadcnBadge extends StatelessWidget {
  final Widget child;
  final bool outline;
  final Color? color;

  const ShadcnBadge({
    super.key,
    required this.child,
    this.outline = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = color ?? AppColors.primary;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: outline ? Colors.transparent : bgColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: outline ? AppColors.border : bgColor.withOpacity(0.5),
        ),
      ),
      child: DefaultTextStyle(
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: outline ? AppColors.mutedForeground : bgColor,
        ),
        child: child,
      ),
    );
  }
}
