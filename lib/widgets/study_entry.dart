import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/study.dart';
import '../theme/app_theme.dart';

class StudyEntry extends StatelessWidget {
  final Study study;
  final VoidCallback onDelete;

  const StudyEntry({super.key, required this.study, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('d MMM', 'es_ES').format(study.date);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${dateStr.toUpperCase()} · ${study.area.toUpperCase()}',
                style: AppTextStyles.jetbrainsMono(
                    size: 11, color: AppColors.textFaint),
              ),
              Text(
                '${study.durationMinutes} min',
                style: AppTextStyles.jetbrainsMono(
                    size: 11, color: AppColors.textDim),
              ),
            ],
          ),
          if (study.what != null && study.what!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(study.what!,
                style: AppTextStyles.inter(size: 13, color: AppColors.text)),
          ],
          if (study.insight != null && study.insight!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(color: AppColors.accentDim, width: 2),
                ),
              ),
              child: Text(
                study.insight!,
                style: AppTextStyles.inter(size: 13, color: AppColors.text),
              ),
            ),
          ],
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text('Borrar',
                  style: AppTextStyles.inter(size: 11, color: AppColors.danger)),
            ),
          ),
        ],
      ),
    );
  }
}
