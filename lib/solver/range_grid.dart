import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'range_parser.dart';

class RangeGrid extends StatelessWidget {
  final Map<String, double> primaryFrequencies;
  final Map<String, double> secondaryFrequencies; // overlay (e.g. 3bet)
  final Color primaryColor;
  final Color secondaryColor;
  final String? selectedHand;
  final ValueChanged<String>? onHandTap;

  const RangeGrid({
    super.key,
    required this.primaryFrequencies,
    this.secondaryFrequencies = const {},
    this.primaryColor = AppColors.accent,
    this.secondaryColor = AppColors.danger,
    this.selectedHand,
    this.onHandTap,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (ctx, constraints) {
          // Descontamos 13 px totales si usáramos margin. Sin margin, cada
          // celda mide exactamente maxWidth / 13 y el borde interno no sobra.
          final cellSize = constraints.maxWidth / 13;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(13, (row) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(13, (col) {
                  final hand = handAtCell(row, col);
                  final primary = primaryFrequencies[hand] ?? 0.0;
                  final secondary = secondaryFrequencies[hand] ?? 0.0;
                  return _HandCell(
                    hand: hand,
                    primary: primary,
                    secondary: secondary,
                    primaryColor: primaryColor,
                    secondaryColor: secondaryColor,
                    size: cellSize,
                    isSelected: selectedHand == hand,
                    onTap: onHandTap == null ? null : () => onHandTap!(hand),
                  );
                }),
              );
            }),
          );
        },
      ),
    );
  }
}

class _HandCell extends StatelessWidget {
  final String hand;
  final double primary;
  final double secondary;
  final Color primaryColor;
  final Color secondaryColor;
  final double size;
  final bool isSelected;
  final VoidCallback? onTap;

  const _HandCell({
    required this.hand,
    required this.primary,
    required this.secondary,
    required this.primaryColor,
    required this.secondaryColor,
    required this.size,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // La secundaria (3bet) tiene prioridad visual si está presente.
    Color bg;
    bool inRange = false;
    if (secondary > 0) {
      final alpha = (120 + 135 * secondary).round().clamp(120, 255);
      bg = secondaryColor.withAlpha(alpha);
      inRange = true;
    } else if (primary > 0) {
      final alpha = (100 + 155 * primary).round().clamp(100, 255);
      bg = primaryColor.withAlpha(alpha);
      inRange = true;
    } else {
      bg = AppColors.surface2;
    }

    final textColor = inRange && (primary > 0.4 || secondary > 0.4)
        ? AppColors.bg
        : (inRange ? AppColors.text : AppColors.textFaint);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(
              color: isSelected ? Colors.white : AppColors.bg,
              width: isSelected ? 1.2 : 0.5,
            ),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(1),
              child: Text(
                hand,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight:
                      inRange ? FontWeight.w600 : FontWeight.w400,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
