import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'mtt_ranges.dart';
import 'range_grid.dart';

class SolverScreen extends StatefulWidget {
  const SolverScreen({super.key});

  @override
  State<SolverScreen> createState() => _SolverScreenState();
}

class _SolverScreenState extends State<SolverScreen> {
  int _stack = 25;
  String _position = 'BTN';
  String? _selectedHand;

  @override
  Widget build(BuildContext context) {
    final range = findRange(stackBB: _stack, position: _position);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Preflop GTO · MTT'),
        backgroundColor: AppColors.bg,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSelectorCard(),
            const SizedBox(height: 12),
            if (range != null) _buildRangeCard(range),
            const SizedBox(height: 12),
            _buildDisclaimerCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectorCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('STACK EFECTIVO', style: AppTextStyles.cardLabel()),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: stackBuckets.map((bb) {
              final active = _stack == bb;
              return _pill(
                label: '${bb}bb',
                active: active,
                onTap: () => setState(() {
                  _stack = bb;
                  _selectedHand = null;
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Text('POSICIÓN', style: AppTextStyles.cardLabel()),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: positions.map((p) {
              final active = _position == p;
              return _pill(
                label: p,
                active: active,
                onTap: () => setState(() {
                  _position = p;
                  _selectedHand = null;
                }),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _pill({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.accent.withAlpha(20) : AppColors.bg,
          border: Border.all(
            color: active ? AppColors.accent : AppColors.border,
          ),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          label,
          style: AppTextStyles.jetbrainsMono(
            size: 12,
            color: active ? AppColors.accent : AppColors.textDim,
            weight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildRangeCard(RangeData range) {
    final contextLabel = range.context == SpotContext.pushFold
        ? 'PUSH / FOLD'
        : 'OPEN RAISE';
    return Container(
      padding: const EdgeInsets.all(16),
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
              Text(contextLabel, style: AppTextStyles.cardLabel()),
              Text(
                '${range.pctPlayed.toStringAsFixed(1)}% jugado',
                style: AppTextStyles.jetbrainsMono(
                    size: 11, color: AppColors.textDim),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${range.actionLabel} · ${range.position} · ${range.stackLabel}',
            style: AppTextStyles.fraunces(size: 18, color: AppColors.text),
          ),
          const SizedBox(height: 16),
          RangeGrid(
            frequencies: range.frequencies,
            actionColor: range.context == SpotContext.pushFold
                ? AppColors.danger
                : AppColors.accent,
            selectedHand: _selectedHand,
            onHandTap: (h) => setState(() => _selectedHand = h),
          ),
          const SizedBox(height: 12),
          _buildLegend(range),
          if (_selectedHand != null) ...[
            const SizedBox(height: 12),
            _buildHandDetail(range),
          ],
        ],
      ),
    );
  }

  Widget _buildLegend(RangeData range) {
    final color = range.context == SpotContext.pushFold
        ? AppColors.danger
        : AppColors.accent;
    return Row(
      children: [
        Container(width: 12, height: 12, color: color),
        const SizedBox(width: 6),
        Text(range.actionLabel,
            style: AppTextStyles.jetbrainsMono(
                size: 10, color: AppColors.textDim)),
        const SizedBox(width: 16),
        Container(width: 12, height: 12, color: AppColors.surface2),
        const SizedBox(width: 6),
        Text('Fold',
            style: AppTextStyles.jetbrainsMono(
                size: 10, color: AppColors.textDim)),
      ],
    );
  }

  Widget _buildHandDetail(RangeData range) {
    final freq = range.frequencies[_selectedHand] ?? 0.0;
    final inRange = freq > 0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        children: [
          Text(
            _selectedHand!,
            style: AppTextStyles.fraunces(
                size: 22, color: AppColors.accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inRange ? range.actionLabel.toUpperCase() : 'FOLD',
                  style: AppTextStyles.jetbrainsMono(
                    size: 12,
                    weight: FontWeight.w600,
                    color: inRange
                        ? (range.context == SpotContext.pushFold
                            ? AppColors.danger
                            : AppColors.accent)
                        : AppColors.textDim,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  inRange && freq < 1.0
                      ? 'Frecuencia ${(freq * 100).toStringAsFixed(0)}%'
                      : (inRange ? 'Siempre' : 'Fuera de rango'),
                  style: AppTextStyles.jetbrainsMono(
                      size: 10, color: AppColors.textFaint),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('NOTAS', style: AppTextStyles.cardLabel()),
          const SizedBox(height: 8),
          Text(
            'Rangos aproximados compilados de charts públicos (Nash push-fold '
            'tipo HoldemResources, open ranges estilo Upswing). No son '
            'soluciones GTO exactas — sirven como referencia de estudio.',
            style: AppTextStyles.inter(size: 12, color: AppColors.textDim),
          ),
          const SizedBox(height: 8),
          Text(
            '· ≤15bb → push/fold (Nash)\n'
            '· ≥25bb → open raise (RFI)\n'
            '· Sin ajuste ICM, ante, ni respuestas vs open (próxima iteración)',
            style: AppTextStyles.inter(size: 12, color: AppColors.textFaint),
          ),
        ],
      ),
    );
  }
}
