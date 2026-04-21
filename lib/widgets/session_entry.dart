import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/session.dart';
import '../theme/app_theme.dart';

class SessionEntry extends StatelessWidget {
  final Session session;
  final VoidCallback onDelete;
  final VoidCallback onAddToBacklog;

  const SessionEntry({
    super.key,
    required this.session,
    required this.onDelete,
    required this.onAddToBacklog,
  });

  @override
  Widget build(BuildContext context) {
    final result = session.result ?? 0;
    final resultColor =
        result > 0 ? AppColors.success : result < 0 ? AppColors.danger : AppColors.text;
    final dateStr = DateFormat('d MMM', 'es_ES').format(session.date);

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
                '${dateStr.toUpperCase()} · ${session.type}',
                style: AppTextStyles.jetbrainsMono(
                    size: 11, color: AppColors.textFaint),
              ),
              Wrap(
                spacing: 12,
                children: [
                  _meta('R', '${result >= 0 ? '+' : ''}${result.toStringAsFixed(2)}€',
                      valueColor: resultColor),
                  _meta('Cal', session.grade ?? '—'),
                  _meta('Tilt', '${session.tilt}/10'),
                  if (session.volume != null && session.volume!.isNotEmpty)
                    _meta('Vol', session.volume!),
                ],
              ),
            ],
          ),
          if (session.notes != null && session.notes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              session.notes!,
              style: AppTextStyles.inter(
                      size: 13, color: AppColors.text)
                  .copyWith(fontStyle: FontStyle.italic),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              _ghostBtn('→ A backlog', onAddToBacklog),
              const SizedBox(width: 6),
              _dangerBtn('Borrar', onDelete),
            ],
          ),
        ],
      ),
    );
  }

  Widget _meta(String k, String v, {Color valueColor = AppColors.text}) {
    return RichText(
      text: TextSpan(
        style: AppTextStyles.jetbrainsMono(size: 11),
        children: [
          TextSpan(text: '$k: ', style: TextStyle(color: AppColors.textFaint)),
          TextSpan(text: v, style: TextStyle(color: valueColor)),
        ],
      ),
    );
  }

  Widget _ghostBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(label,
            style: AppTextStyles.inter(size: 11, color: AppColors.textDim)),
      ),
    );
  }

  Widget _dangerBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(label,
            style: AppTextStyles.inter(size: 11, color: AppColors.danger)),
      ),
    );
  }
}
