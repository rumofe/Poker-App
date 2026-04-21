import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

const kAreas = ['Postflop', 'Preflop', 'ICM', 'Mental', 'BRM', 'Teoría', 'Review'];

class AreaSelector extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelect;

  const AreaSelector({super.key, this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: kAreas.map((area) {
        final isSelected = selected == area;
        return GestureDetector(
          onTap: () => onSelect(area),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.accent.withAlpha(20) : AppColors.bg,
              border: Border.all(
                color: isSelected ? AppColors.accent : AppColors.border,
              ),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Text(
              area.toUpperCase(),
              style: AppTextStyles.jetbrainsMono(
                size: 11,
                color: isSelected ? AppColors.accent : AppColors.textDim,
                letterSpacing: 0.05,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
