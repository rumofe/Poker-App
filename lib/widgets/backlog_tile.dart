import 'package:flutter/material.dart';
import '../models/backlog_item.dart';
import '../theme/app_theme.dart';

class BacklogTile extends StatelessWidget {
  final BacklogItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const BacklogTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final priorityLabel = {'high': 'ALTA', 'med': 'MEDIA', 'low': 'BAJA'};
    final priorityColor = {
      'high': AppColors.danger,
      'med': AppColors.accent,
      'low': AppColors.textDim,
    };
    final priorityBg = {
      'high': AppColors.danger.withAlpha(38),
      'med': AppColors.accent.withAlpha(38),
      'low': AppColors.textDim.withAlpha(38),
    };

    return Opacity(
      opacity: item.done ? 0.5 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.borderSoft),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: priorityBg[item.priority],
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                priorityLabel[item.priority] ?? item.priority.toUpperCase(),
                style: AppTextStyles.jetbrainsMono(
                    size: 10,
                    color: priorityColor[item.priority] ?? AppColors.textDim,
                    letterSpacing: 0.08),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.text,
                    style: AppTextStyles.inter(size: 13, color: AppColors.text)
                        .copyWith(
                      decoration: item.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.area.toUpperCase(),
                    style: AppTextStyles.jetbrainsMono(
                        size: 10,
                        color: AppColors.textFaint,
                        letterSpacing: 0.08),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: onToggle,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      item.done ? 'Reabrir' : '✓ Hecho',
                      style:
                          AppTextStyles.inter(size: 11, color: AppColors.textDim),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      '✕',
                      style:
                          AppTextStyles.inter(size: 11, color: AppColors.danger),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
