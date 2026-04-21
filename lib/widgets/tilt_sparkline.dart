import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../models/session.dart';

class TiltSparkline extends StatelessWidget {
  final List<Session> sessions;

  const TiltSparkline({super.key, required this.sessions});

  @override
  Widget build(BuildContext context) {
    final last10 = sessions.length > 10 ? sessions.sublist(sessions.length - 10) : sessions;

    if (last10.length < 2) {
      return Center(
        child: Text(
          'Necesitas al menos 2 sesiones',
          style: AppTextStyles.jetbrainsMono(size: 10, color: AppColors.textFaint),
        ),
      );
    }

    final spots = last10.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.tilt.toDouble());
    }).toList();

    final first = last10.first.tilt;
    final last = last10.last.tilt;
    final delta = last - first;
    final trendText = delta < -0 ? '↓ Tilt bajando — buen control'
        : delta > 0 ? '↑ Tilt subiendo — revisa mental game'
        : '→ Estable';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 60,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: 10,
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: AppColors.accent,
                  barWidth: 1.5,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, bar, index) =>
                        FlDotCirclePainter(
                      radius: 2,
                      color: AppColors.accent,
                      strokeWidth: 0,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x4DC9A86A),
                        Color(0x00C9A86A),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          trendText,
          style: AppTextStyles.jetbrainsMono(size: 11, color: AppColors.textFaint),
        ),
      ],
    );
  }
}
