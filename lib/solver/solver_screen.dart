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
  String? _vsPosition; // only for BB defend/call spots
  String? _selectedHand;

  // When position changes, reset vsPosition and apply a sensible default for BB.
  void _setPosition(String pos) {
    setState(() {
      _position = pos;
      _selectedHand = null;
      _vsPosition = pos == 'BB' ? 'BTN' : null;
    });
  }

  void _setStack(int bb) {
    setState(() {
      _stack = bb;
      _selectedHand = null;
      // keep vsPosition if already in BB
    });
  }

  @override
  Widget build(BuildContext context) {
    final range = findRange(
      stackBB: _stack,
      position: _position,
      vsPosition: _position == 'BB' ? _vsPosition : null,
    );

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Preflop GTO · MTT'),
        backgroundColor: AppColors.bg,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSelectorCard(),
            const SizedBox(height: 12),
            if (range != null)
              _buildRangeCard(range)
            else
              _buildNoRangeCard(),
            const SizedBox(height: 12),
            _buildDisclaimerCard(),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  // Selector card
  // ──────────────────────────────────────────────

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
              return _pill(
                label: '${bb}bb',
                active: _stack == bb,
                onTap: () => _setStack(bb),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Text('POSICIÓN', style: AppTextStyles.cardLabel()),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: positions.map((p) {
              return _pill(
                label: p,
                active: _position == p,
                onTap: () => _setPosition(p),
              );
            }).toList(),
          ),
          // Show opener selector when in BB
          if (_position == 'BB') ...[
            const SizedBox(height: 14),
            Text('ABRE DESDE', style: AppTextStyles.cardLabel()),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: openerPositions.map((p) {
                return _pill(
                  label: p,
                  active: _vsPosition == p,
                  onTap: () => setState(() {
                    _vsPosition = p;
                    _selectedHand = null;
                  }),
                );
              }).toList(),
            ),
          ],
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

  // ──────────────────────────────────────────────
  // Range card
  // ──────────────────────────────────────────────

  Widget _buildRangeCard(RangeData range) {
    final contextLabel = _contextLabel(range.context);
    final isBBDefend = range.context == SpotContext.defendVsOpen;
    final isPushFold = range.context == SpotContext.pushFold;
    final isCallAI = range.context == SpotContext.defendVsPush;

    // Primary colour: danger for push/call-ai, accent for open/call-defend
    final primaryColor = (isPushFold || isCallAI)
        ? AppColors.danger
        : AppColors.accent;
    // Secondary colour (3bet) only relevant in BB defend vs open
    const secondaryColor = AppColors.danger;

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
            _rangeTitle(range),
            style: AppTextStyles.fraunces(size: 18, color: AppColors.text),
          ),
          const SizedBox(height: 16),
          RangeGrid(
            primaryFrequencies: range.frequencies,
            secondaryFrequencies:
                isBBDefend ? range.threeBetFrequencies : const {},
            primaryColor: primaryColor,
            secondaryColor: secondaryColor,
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

  String _contextLabel(SpotContext ctx) {
    switch (ctx) {
      case SpotContext.pushFold:
        return 'PUSH / FOLD';
      case SpotContext.openRaise:
        return 'OPEN RAISE (RFI)';
      case SpotContext.defendVsPush:
        return 'BB vs PUSH (CALL ALL-IN)';
      case SpotContext.defendVsOpen:
        return 'BB DEFEND vs OPEN';
    }
  }

  String _rangeTitle(RangeData range) {
    if (range.vsPosition != null) {
      return '${range.actionLabel} · BB vs ${range.vsPosition} · ${range.stackLabel}';
    }
    return '${range.actionLabel} · ${range.position} · ${range.stackLabel}';
  }

  Widget _buildLegend(RangeData range) {
    final isBBDefend = range.context == SpotContext.defendVsOpen;
    final isPushFold = range.context == SpotContext.pushFold ||
        range.context == SpotContext.defendVsPush;
    final primaryColor = isPushFold ? AppColors.danger : AppColors.accent;

    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        _legendDot(primaryColor, range.actionLabel),
        if (isBBDefend) _legendDot(AppColors.danger, '3-bet'),
        _legendDot(AppColors.surface2, 'Fold'),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(label,
            style:
                AppTextStyles.jetbrainsMono(size: 10, color: AppColors.textDim)),
      ],
    );
  }

  Widget _buildHandDetail(RangeData range) {
    final hand = _selectedHand!;
    final primFreq = range.frequencies[hand] ?? 0.0;
    final threeBetFreq = range.threeBetFrequencies[hand] ?? 0.0;
    final isBBDefend = range.context == SpotContext.defendVsOpen;

    String actionText;
    Color actionColor;
    String freqText;

    if (isBBDefend) {
      if (threeBetFreq > 0) {
        actionText = '3-BET';
        actionColor = AppColors.danger;
        freqText = threeBetFreq < 1.0
            ? 'Frecuencia ${(threeBetFreq * 100).toStringAsFixed(0)}%'
            : 'Siempre';
      } else if (primFreq > 0) {
        actionText = 'CALL';
        actionColor = AppColors.accent;
        freqText = primFreq < 1.0
            ? 'Frecuencia ${(primFreq * 100).toStringAsFixed(0)}%'
            : 'Siempre';
      } else {
        actionText = 'FOLD';
        actionColor = AppColors.textDim;
        freqText = 'Fuera de rango';
      }
    } else {
      final inRange = primFreq > 0;
      final isPushFold = range.context == SpotContext.pushFold ||
          range.context == SpotContext.defendVsPush;
      actionText = inRange ? range.actionLabel.toUpperCase() : 'FOLD';
      actionColor = inRange
          ? (isPushFold ? AppColors.danger : AppColors.accent)
          : AppColors.textDim;
      freqText = inRange && primFreq < 1.0
          ? 'Frecuencia ${(primFreq * 100).toStringAsFixed(0)}%'
          : (inRange ? 'Siempre' : 'Fuera de rango');
    }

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
            hand,
            style: AppTextStyles.fraunces(size: 22, color: AppColors.accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  actionText,
                  style: AppTextStyles.jetbrainsMono(
                    size: 12,
                    weight: FontWeight.w600,
                    color: actionColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  freqText,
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

  // ──────────────────────────────────────────────
  // Empty state
  // ──────────────────────────────────────────────

  Widget _buildNoRangeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          'Sin rango disponible para esta combinación',
          style: AppTextStyles.inter(size: 13, color: AppColors.textFaint),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  // Disclaimer
  // ──────────────────────────────────────────────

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
            'Rangos GTO de torneo. Referencia para estudio — ajusta según '
            'tendencias del campo, ICM y tamaño de ante.',
            style: AppTextStyles.inter(size: 12, color: AppColors.textDim),
          ),
          const SizedBox(height: 8),
          Text(
            '· ≤15bb → push/fold (Nash)\n'
            '· 25–100bb → open raise (RFI) + BB defend\n'
            '· Colores: verde/dorado = call/open · rojo = push/3-bet',
            style: AppTextStyles.inter(size: 12, color: AppColors.textFaint),
          ),
        ],
      ),
    );
  }
}
