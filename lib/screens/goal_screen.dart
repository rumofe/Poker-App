import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/goal.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';

class GoalScreen extends ConsumerStatefulWidget {
  const GoalScreen({super.key});

  @override
  ConsumerState<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends ConsumerState<GoalScreen> {
  final _uuid = const Uuid();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _area = 'Postflop';
  double _hours = 3;
  bool _initialized = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _prefillFromGoal(Goal? goal) {
    if (goal != null && !_initialized) {
      _titleCtrl.text = goal.title;
      _descCtrl.text = goal.description ?? '';
      _area = goal.area;
      _hours = goal.hours;
      _initialized = true;
    }
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Ponle un título')));
      return;
    }
    final goal = Goal(
      id: _uuid.v4(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      area: _area,
      hours: _hours,
      createdAt: DateTime.now(),
    );
    await ref.read(goalProvider.notifier).save(goal);
    _initialized = false;
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Objetivo guardado')));
    }
  }

  Future<void> _archive() async {
    final goalState = ref.read(goalProvider);
    if (goalState.active == null) return;
    final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Archivar objetivo'),
            content: const Text('¿Archivar el objetivo actual?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Cancelar',
                    style: AppTextStyles.inter(
                        size: 13, color: AppColors.textDim)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Archivar',
                    style: AppTextStyles.inter(
                        size: 13, color: AppColors.accent)),
              ),
            ],
          ),
        ) ??
        false;
    if (!ok) return;
    await ref.read(goalProvider.notifier).archiveCurrent();
    _titleCtrl.clear();
    _descCtrl.clear();
    setState(() {
      _area = 'Postflop';
      _hours = 3;
      _initialized = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Archivado')));
    }
  }

  Widget _labeledField(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.cardLabel()),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final goalState = ref.watch(goalProvider);
    _prefillFromGoal(goalState.active);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.borderSoft),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Objetivo de estudio',
                    style:
                        AppTextStyles.fraunces(size: 18, color: AppColors.text)),
                const SizedBox(height: 4),
                Text(
                  'Principio: un frente a la vez. Elige un foco de estudio y mídelo aquí.',
                  style: AppTextStyles.inter(size: 13, color: AppColors.textDim)
                      .copyWith(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 16),
                _labeledField(
                  'TÍTULO DEL OBJETIVO',
                  TextField(
                    controller: _titleCtrl,
                    style: AppTextStyles.inter(size: 13, color: AppColors.text),
                    decoration: const InputDecoration(
                      hintText:
                          'ej. Dominar cbet en flops Axx como PFR',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _labeledField(
                  'DESCRIPCIÓN / CRITERIO DE ÉXITO',
                  TextField(
                    controller: _descCtrl,
                    maxLines: 3,
                    style: AppTextStyles.inter(size: 13, color: AppColors.text),
                    decoration: const InputDecoration(
                      hintText:
                          'Qué significa haberlo cumplido...',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _labeledField(
                        'ÁREA',
                        DropdownButtonFormField<String>(
                          value: _area,
                          dropdownColor: AppColors.surface2,
                          style: AppTextStyles.inter(
                              size: 13, color: AppColors.text),
                          decoration: const InputDecoration(),
                          items: [
                            'Postflop',
                            'Preflop',
                            'ICM',
                            'Mental',
                            'BRM',
                            'Teoría',
                            'Review'
                          ]
                              .map((a) => DropdownMenuItem(
                                  value: a, child: Text(a)))
                              .toList(),
                          onChanged: (v) => setState(() => _area = v!),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _labeledField(
                        'HORAS OBJETIVO',
                        TextField(
                          onChanged: (v) =>
                              setState(() => _hours = double.tryParse(v) ?? 3),
                          controller: TextEditingController(
                              text: _hours.toString()),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: AppTextStyles.inter(
                              size: 13, color: AppColors.text),
                          decoration: const InputDecoration(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton(
                        onPressed: _save, child: const Text('Guardar objetivo')),
                    const SizedBox(width: 8),
                    if (goalState.active != null)
                      OutlinedButton(
                          onPressed: _archive,
                          child: const Text('Archivar actual')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.borderSoft),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('HISTORIAL DE OBJETIVOS',
                    style: AppTextStyles.cardLabel()),
                const SizedBox(height: 12),
                if (goalState.history.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text('Sin objetivos archivados todavía',
                          style: AppTextStyles.inter(
                              size: 13, color: AppColors.textDim)),
                    ),
                  )
                else
                  ...goalState.history.map((g) => _historyItem(g)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyItem(Goal g) {
    final archivedStr = g.archivedAt != null
        ? DateFormat('d MMM', 'es_ES').format(g.archivedAt!)
        : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Text(g.title,
            style: AppTextStyles.fraunces(size: 15, color: AppColors.text)),
        const SizedBox(height: 4),
        Text(
          '${g.area.toUpperCase()} · ${g.hours}h · archivado $archivedStr'.toUpperCase(),
          style: AppTextStyles.jetbrainsMono(
              size: 10, color: AppColors.textFaint, letterSpacing: 0.08),
        ),
        if (g.description != null && g.description!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(g.description!,
              style: AppTextStyles.inter(size: 12, color: AppColors.textDim)),
        ],
        const SizedBox(height: 10),
        Divider(color: AppColors.borderSoft, height: 1),
      ],
    );
  }
}
