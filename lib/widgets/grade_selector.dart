import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

const gradeHints = {
  'A': 'Decisiones sólidas, proceso limpio',
  'B': 'Bien en general con errores menores',
  'C': 'Errores que sabías identificar al momento',
  'D': 'Sesión descontrolada, muchas fugas',
};

class GradeSelector extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelect;

  const GradeSelector({super.key, this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: ['A', 'B', 'C', 'D'].map((g) {
            final isSelected = selected == g;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => onSelect(g),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accent.withAlpha(20)
                          : AppColors.bg,
                      border: Border.all(
                        color:
                            isSelected ? AppColors.accent : AppColors.border,
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      g,
                      style: AppTextStyles.fraunces(
                        size: 18,
                        color: isSelected ? AppColors.accent : AppColors.textDim,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        if (selected != null) ...[
          const SizedBox(height: 6),
          Text(
            gradeHints[selected]!,
            style: AppTextStyles.inter(size: 12, color: AppColors.textFaint),
          ),
        ],
      ],
    );
  }
}
