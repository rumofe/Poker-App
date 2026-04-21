import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

const kTiltHints = [
  'Sin tilt — mente clara toda la sesión',
  'Ligeramente inquieto pero controlado',
  'Alguna frustración puntual, recuperaste',
  'Molestia persistente en segundo plano',
  'Frustración clara, afectando decisiones',
  'Tilt moderado — deberías haber parado',
  'Tilt alto — decisiones comprometidas',
  'Tilt fuerte — jugaste peor conscientemente',
  'Tilt severo — persiguiendo pérdidas',
  'Meltdown — deberías haber cerrado',
  'Catástrofe mental',
];

class TiltSlider extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const TiltSlider({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('NIVEL DE TILT', style: AppTextStyles.cardLabel()),
            Text(
              value.toString(),
              style: AppTextStyles.jetbrainsMono(
                  size: 14, color: AppColors.accent, weight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 10,
            divisions: 10,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        Text(
          kTiltHints[value],
          style: AppTextStyles.inter(size: 12, color: AppColors.textFaint),
        ),
      ],
    );
  }
}
