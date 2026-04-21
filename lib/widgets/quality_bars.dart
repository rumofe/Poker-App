import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/session.dart';

class QualityBars extends StatelessWidget {
  final List<Session> sessions;

  const QualityBars({super.key, required this.sessions});

  @override
  Widget build(BuildContext context) {
    final last10 = sessions.length > 10 ? sessions.sublist(sessions.length - 10) : sessions;
    final counts = {'A': 0, 'B': 0, 'C': 0, 'D': 0};
    for (final s in last10) {
      if (s.grade != null && counts.containsKey(s.grade)) {
        counts[s.grade!] = counts[s.grade!]! + 1;
      }
    }
    final maxCount = counts.values.reduce((a, b) => a > b ? a : b);
    final max = maxCount == 0 ? 1 : maxCount;

    return Column(
      children: ['A', 'B', 'C', 'D'].map((g) {
        final count = counts[g]!;
        final pct = count / max;
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              SizedBox(
                width: 16,
                child: Text(
                  g,
                  style: AppTextStyles.fraunces(
                      size: 14, color: AppColors.accent),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor: AppColors.bg,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.accent),
                    minHeight: 6,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 20,
                child: Text(
                  count.toString(),
                  textAlign: TextAlign.right,
                  style: AppTextStyles.jetbrainsMono(
                      size: 11, color: AppColors.textDim),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
