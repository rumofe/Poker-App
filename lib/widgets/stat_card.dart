import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String hint;
  final Color valueColor;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.hint,
    this.valueColor = AppColors.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: AppTextStyles.cardLabel()),
          const SizedBox(height: 6),
          Text(value,
              style: AppTextStyles.fraunces(size: 28, color: valueColor)),
          const SizedBox(height: 6),
          Text(hint,
              style: AppTextStyles.jetbrainsMono(
                  size: 11, color: AppColors.textDim)),
        ],
      ),
    );
  }
}
