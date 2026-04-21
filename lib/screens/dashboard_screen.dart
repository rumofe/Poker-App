import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../widgets/tilt_sparkline.dart';
import '../widgets/quality_bars.dart';

class DashboardScreen extends ConsumerWidget {
  final VoidCallback onGoToGoal;

  const DashboardScreen({super.key, required this.onGoToGoal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    final studies = ref.watch(studiesProvider);
    final goalState = ref.watch(goalProvider);

    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    final recentSess = sessions.where((s) => s.date.isAfter(thirtyDaysAgo)).toList();
    final recentStudy = studies.where((s) => s.date.isAfter(thirtyDaysAgo)).toList();

    final totalResult =
        recentSess.fold<double>(0, (sum, s) => sum + (s.result ?? 0));
    final avgTilt = recentSess.isEmpty
        ? null
        : recentSess.fold<double>(0, (sum, s) => sum + s.tilt) / recentSess.length;
    final studyHours = recentStudy.fold<double>(
            0, (sum, s) => sum + s.durationMinutes) /
        60;
    final gradeA = recentSess.where((s) => s.grade == 'A').length;
    final gradeAPct = recentSess.isEmpty ? 0 : (gradeA / recentSess.length * 100).round();

    final resultColor = totalResult > 0
        ? AppColors.success
        : totalResult < 0
            ? AppColors.danger
            : AppColors.text;
    final tiltColor = avgTilt == null
        ? AppColors.text
        : avgTilt <= 2
            ? AppColors.success
            : avgTilt >= 5
                ? AppColors.danger
                : AppColors.warning;

    final activeGoal = goalState.active;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.3,
            children: [
              StatCard(
                label: 'Resultado · 30d',
                value: '${totalResult >= 0 ? '+' : ''}${totalResult.toStringAsFixed(2)}€',
                hint: '${recentSess.length} sesiones',
                valueColor: resultColor,
              ),
              StatCard(
                label: 'Tilt medio · 30d',
                value: avgTilt == null ? '—' : avgTilt.toStringAsFixed(1),
                hint: avgTilt == null ? 'sin datos' : 'de 10',
                valueColor: tiltColor,
              ),
              StatCard(
                label: 'Horas estudio · 30d',
                value: '${studyHours.toStringAsFixed(1)}h',
                hint: '${recentStudy.length} sesiones',
              ),
              StatCard(
                label: 'Calidad A · 30d',
                value: '$gradeAPct%',
                hint: '$gradeA de ${recentSess.length}',
              ),
            ],
          ),
          const SizedBox(height: 12),
          _card(
            label: 'OBJETIVO ACTIVO',
            child: activeGoal != null
                ? _buildGoalSummary(activeGoal, studies)
                : Column(
                    children: [
                      Text('Sin objetivo definido',
                          style: AppTextStyles.inter(
                              size: 13, color: AppColors.textDim)),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: onGoToGoal,
                        child: const Text('Definir objetivo'),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          _card(
            label: 'TILT · ÚLTIMAS 10 SESIONES',
            child: TiltSparkline(sessions: sessions),
          ),
          const SizedBox(height: 12),
          _card(
            label: 'CALIDAD · ÚLTIMAS 10 SESIONES',
            child: QualityBars(sessions: sessions),
          ),
          const SizedBox(height: 12),
          _card(
            label: 'ACTIVIDAD RECIENTE',
            child: _buildRecentActivity(sessions, studies),
          ),
        ],
      ),
    );
  }

  Widget _card({required String label, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.cardLabel()),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildGoalSummary(goal, studies) {
    final goalStudies = studies.where((s) =>
        s.area == goal.area && s.date.isAfter(goal.createdAt)).toList();
    final done = goalStudies.fold<double>(0, (sum, s) => sum + s.durationMinutes) / 60;
    final pct = (done / goal.hours * 100).clamp(0, 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(goal.title,
            style: AppTextStyles.fraunces(size: 18, color: AppColors.text)),
        if (goal.description != null && goal.description!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(goal.description!,
              style: AppTextStyles.inter(size: 13, color: AppColors.textDim)),
        ],
        const SizedBox(height: 12),
        Divider(color: AppColors.borderSoft, height: 1),
        const SizedBox(height: 12),
        Row(
          children: [
            _goalStat('PROGRESO', '${done.toStringAsFixed(1)} / ${goal.hours}h'),
            const SizedBox(width: 20),
            _goalStat('COMPLETADO', '$pct%'),
            const SizedBox(width: 20),
            _goalStat('ÁREA', goal.area),
          ],
        ),
      ],
    );
  }

  Widget _goalStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.cardLabel()),
        const SizedBox(height: 2),
        Text(value,
            style: AppTextStyles.fraunces(size: 18, color: AppColors.accent)),
      ],
    );
  }

  Widget _buildRecentActivity(sessions, studies) {
    final combined = [
      ...sessions
          .toList()
          .reversed
          .take(5)
          .map((s) => (type: 'session', date: s.date, data: s)),
      ...studies
          .toList()
          .reversed
          .take(5)
          .map((s) => (type: 'study', date: s.date, data: s)),
    ];
    combined.sort((a, b) => b.date.compareTo(a.date));
    final recent = combined.take(6).toList();

    if (recent.isEmpty) {
      return Text('Sin actividad registrada todavía',
          style: AppTextStyles.inter(size: 13, color: AppColors.textDim));
    }

    return Column(
      children: recent.asMap().entries.map((entry) {
        final a = entry.value;
        final isLast = entry.key == recent.length - 1;
        final dateStr = DateFormat('d MMM', 'es_ES').format(a.date);

        Widget row;
        if (a.type == 'session') {
          final s = a.data;
          final r = s.result ?? 0;
          final rColor = r > 0 ? AppColors.success : r < 0 ? AppColors.danger : AppColors.text;
          row = Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${dateStr.toUpperCase()} · Sesión ${s.type}',
                style: AppTextStyles.inter(size: 13, color: AppColors.text),
              ),
              Text(
                '${r >= 0 ? '+' : ''}${r.toStringAsFixed(2)}€ · ${s.grade ?? '—'} · T${s.tilt}',
                style: AppTextStyles.jetbrainsMono(size: 11, color: rColor),
              ),
            ],
          );
        } else {
          final s = a.data;
          row = Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${dateStr.toUpperCase()} · ${s.area}',
                style: AppTextStyles.inter(size: 13, color: AppColors.text),
              ),
              Text(
                '${s.durationMinutes}min',
                style: AppTextStyles.jetbrainsMono(
                    size: 11, color: AppColors.textDim),
              ),
            ],
          );
        }

        return Column(
          children: [
            Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: row),
            if (!isLast) Divider(color: AppColors.borderSoft, height: 1),
          ],
        );
      }).toList(),
    );
  }
}
