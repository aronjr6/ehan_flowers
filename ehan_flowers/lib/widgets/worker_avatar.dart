import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';

class WorkerAvatar extends StatelessWidget {
  final String name;
  final double size;

  const WorkerAvatar({super.key, required this.name, this.size = 40});

  @override
  Widget build(BuildContext context) {
    // Get a deterministic color based on the name
    final colorIndex = name.hashCode.abs() % AppColors.avatarColors.length;
    final color = AppColors.avatarColors[colorIndex];
    final initials = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Center(
        child: Text(
          initials,
          style:
              (size > 60
                      ? AppTextStyles.displayLarge
                      : AppTextStyles.headlineSmall)
                  .copyWith(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
