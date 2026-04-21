import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/session.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/tilt_slider.dart';
import '../widgets/grade_selector.dart';
import '../widgets/session_entry.dart';

class SessionsScreen extends ConsumerStatefulWidget {
  const SessionsScreen({super.key});

  @override
  ConsumerState<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends ConsumerState<SessionsScreen> {
  final _uuid = const Uuid();
  DateTime _date = DateTime.now();
  String _type = 'MTT';
  final _volumeCtrl = TextEditingController();
  final _resultCtrl = TextEditingController();
  int _tilt = 0;
  String? _grade;
  final _notesCtrl = TextEditingController();
  String _filter = 'all';

  @override
  void dispose() {
    _volumeCtrl.dispose();
    _resultCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _clear() {
    setState(() {
      _date = DateTime.now();
      _type = 'MTT';
      _volumeCtrl.clear();
      _resultCtrl.clear();
      _tilt = 0;
      _grade = null;
      _notesCtrl.clear();
    });
  }

  Future<void> _save() async {
    final session = Session(
      id: _uuid.v4(),
      date: _date,
      type: _type,
      volume: _volumeCtrl.text.trim().isEmpty ? null : _volumeCtrl.text.trim(),
      result: double.tryParse(_resultCtrl.text),
      tilt: _tilt,
      grade: _grade,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: DateTime.now(),
    );
    await ref.read(sessionsProvider.notifier).add(session);
    _clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesión guardada')),
      );
    }
  }

  Future<void> _delete(String id) async {
    final ok = await _confirm('¿Borrar esta sesión?');
    if (!ok) return;
    await ref.read(sessionsProvider.notifier).delete(id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Borrada')),
      );
    }
  }

  Future<void> _addToBacklog(Session s) async {
    if (s.notes == null || s.notes!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Esa sesión no tiene notas')));
      }
      return;
    }
    await addSessionNoteToBacklog(ref, s);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Añadido al backlog')));
    }
  }

  Future<bool> _confirm(String msg) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Confirmar'),
            content: Text(msg),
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
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(sessionsProvider);
    final filtered = sessions.reversed.where((s) {
      if (_filter == 'all') return true;
      return s.type == _filter;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildForm(),
          const SizedBox(height: 12),
          _buildList(filtered),
        ],
      ),
    );
  }

  Widget _buildForm() {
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
          Text('Nueva sesión',
              style: AppTextStyles.fraunces(size: 18, color: AppColors.text)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _dateField()),
              const SizedBox(width: 12),
              Expanded(child: _typeField()),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _labeledField(
                  'VOLUMEN',
                  TextField(
                    controller: _volumeCtrl,
                    style: AppTextStyles.inter(size: 13, color: AppColors.text),
                    decoration: const InputDecoration(hintText: 'ej. 8 MTTs'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _labeledField(
                  'RESULTADO (€)',
                  TextField(
                    controller: _resultCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        signed: true, decimal: true),
                    style: AppTextStyles.inter(size: 13, color: AppColors.text),
                    decoration: const InputDecoration(hintText: '+/−'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TiltSlider(
            value: _tilt,
            onChanged: (v) => setState(() => _tilt = v),
          ),
          const SizedBox(height: 14),
          _labeledField(
            'CALIDAD DE DECISIONES',
            GradeSelector(
              selected: _grade,
              onSelect: (g) => setState(() => _grade = g),
            ),
          ),
          const SizedBox(height: 14),
          _labeledField(
            'NOTAS / SPOTS A REVISAR',
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              style: AppTextStyles.inter(size: 13, color: AppColors.text),
              decoration: const InputDecoration(
                hintText:
                    'Spots marcados, detonantes de tilt, qué funcionó y qué no...',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ElevatedButton(onPressed: _save, child: const Text('Guardar sesión')),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: _clear, child: const Text('Limpiar')),
            ],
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

  Widget _typeField() {
    return _labeledField(
      'TIPO',
      DropdownButtonFormField<String>(
        value: _type,
        dropdownColor: AppColors.surface2,
        style: AppTextStyles.inter(size: 13, color: AppColors.text),
        decoration: const InputDecoration(),
        items: ['MTT', 'Cash', 'Spin'].map((t) {
          return DropdownMenuItem(value: t, child: Text(t));
        }).toList(),
        onChanged: (v) => setState(() => _type = v!),
      ),
    );
  }

  Widget _labeledField(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTextStyles.cardLabel()),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _buildList(List<Session> filtered) {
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
          Text('Historial',
              style: AppTextStyles.fraunces(size: 18, color: AppColors.text)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            children: [
              for (final f in ['all', 'MTT', 'Cash', 'Spin'])
                _filterChip(f, f == 'all' ? 'Todas' : f),
            ],
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Sin sesiones',
                  style:
                      AppTextStyles.inter(size: 13, color: AppColors.textDim),
                ),
              ),
            )
          else
            ...filtered.map((s) => SessionEntry(
                  session: s,
                  onDelete: () => _delete(s.id),
                  onAddToBacklog: () => _addToBacklog(s),
                )),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label) {
    final active = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.accent.withAlpha(13) : AppColors.surface,
          border: Border.all(
            color: active ? AppColors.accentDim : AppColors.borderSoft,
          ),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          label.toUpperCase(),
          style: AppTextStyles.jetbrainsMono(
            size: 10,
            color: active ? AppColors.accent : AppColors.textDim,
            letterSpacing: 0.08,
          ),
        ),
      ),
    );
  }
}
