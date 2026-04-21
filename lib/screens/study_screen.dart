import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/study.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/area_selector.dart';
import '../widgets/study_entry.dart';

class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({super.key});

  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen> {
  final _uuid = const Uuid();
  DateTime _date = DateTime.now();
  final _durationCtrl = TextEditingController();
  String? _area;
  final _whatCtrl = TextEditingController();
  final _insightCtrl = TextEditingController();

  @override
  void dispose() {
    _durationCtrl.dispose();
    _whatCtrl.dispose();
    _insightCtrl.dispose();
    super.dispose();
  }

  void _clear() {
    setState(() {
      _date = DateTime.now();
      _durationCtrl.clear();
      _area = null;
      _whatCtrl.clear();
      _insightCtrl.clear();
    });
  }

  Future<void> _save() async {
    if (_area == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Selecciona un área')));
      return;
    }
    final duration = int.tryParse(_durationCtrl.text);
    if (duration == null || duration <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Introduce una duración válida')));
      return;
    }
    final study = Study(
      id: _uuid.v4(),
      date: _date,
      durationMinutes: duration,
      area: _area!,
      what: _whatCtrl.text.trim().isEmpty ? null : _whatCtrl.text.trim(),
      insight: _insightCtrl.text.trim().isEmpty ? null : _insightCtrl.text.trim(),
      createdAt: DateTime.now(),
    );
    await ref.read(studiesProvider.notifier).add(study);
    _clear();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Estudio registrado')));
    }
  }

  Future<void> _delete(String id) async {
    final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Confirmar'),
            content: const Text('¿Borrar este registro?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Cancelar',
                    style: AppTextStyles.inter(
                        size: 13, color: AppColors.textDim)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Confirmar',
                    style: AppTextStyles.inter(
                        size: 13, color: AppColors.danger)),
              ),
            ],
          ),
        ) ??
        false;
    if (!ok) return;
    await ref.read(studiesProvider.notifier).delete(id);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Borrado')));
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
    final studies = ref.watch(studiesProvider);
    final sorted = studies.reversed.toList();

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
                Text('Registrar estudio',
                    style:
                        AppTextStyles.fraunces(size: 18, color: AppColors.text)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _dateField()),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _labeledField(
                        'DURACIÓN (MIN)',
                        TextField(
                          controller: _durationCtrl,
                          keyboardType: TextInputType.number,
                          style: AppTextStyles.inter(
                              size: 13, color: AppColors.text),
                          decoration:
                              const InputDecoration(hintText: '45'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _labeledField(
                  'ÁREA',
                  AreaSelector(
                    selected: _area,
                    onSelect: (a) => setState(() => _area = a),
                  ),
                ),
                const SizedBox(height: 14),
                _labeledField(
                  'QUÉ ESTUDIASTE',
                  TextField(
                    controller: _whatCtrl,
                    maxLines: 3,
                    style: AppTextStyles.inter(size: 13, color: AppColors.text),
                    decoration: const InputDecoration(
                      hintText:
                          'ej. Cbet en flops Axx como PFR en 3bet pots...',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _labeledField(
                  'CONCLUSIÓN / APRENDIZAJE CLAVE',
                  TextField(
                    controller: _insightCtrl,
                    maxLines: 3,
                    style: AppTextStyles.inter(size: 13, color: AppColors.text),
                    decoration: const InputDecoration(
                      hintText:
                          '¿Qué te llevas? ¿Cómo aplicarás esto en la próxima sesión?',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton(onPressed: _save, child: const Text('Guardar')),
                    const SizedBox(width: 8),
                    OutlinedButton(onPressed: _clear, child: const Text('Limpiar')),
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
                Text('Historial de estudio',
                    style:
                        AppTextStyles.fraunces(size: 18, color: AppColors.text)),
                const SizedBox(height: 12),
                if (sorted.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Aún no has registrado estudio',
                          style: AppTextStyles.inter(
                              size: 13, color: AppColors.textDim)),
                    ),
                  )
                else
                  ...sorted.map((s) => StudyEntry(
                        study: s,
                        onDelete: () => _delete(s.id),
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateField() {
    return _labeledField(
      'FECHA',
      GestureDetector(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: _date,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
            builder: (ctx, child) => Theme(
              data: Theme.of(ctx).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: AppColors.accent,
                  onPrimary: AppColors.bg,
                  surface: AppColors.surface2,
                ),
              ),
              child: child!,
            ),
          );
          if (picked != null) setState(() => _date = picked);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.bg,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Text(
            DateFormat('dd/MM/yyyy').format(_date),
            style: AppTextStyles.inter(size: 13, color: AppColors.text),
          ),
        ),
      ),
    );
  }
}
