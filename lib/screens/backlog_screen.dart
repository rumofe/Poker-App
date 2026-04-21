import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/backlog_item.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/backlog_tile.dart';

class BacklogScreen extends ConsumerStatefulWidget {
  const BacklogScreen({super.key});

  @override
  ConsumerState<BacklogScreen> createState() => _BacklogScreenState();
}

class _BacklogScreenState extends ConsumerState<BacklogScreen> {
  final _uuid = const Uuid();
  final _textCtrl = TextEditingController();
  String _area = 'Postflop';
  String _priority = 'med';
  String _filter = 'pending';

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_textCtrl.text.trim().isEmpty) return;
    final item = BacklogItem(
      id: _uuid.v4(),
      text: _textCtrl.text.trim(),
      area: _area,
      priority: _priority,
      done: false,
      createdAt: DateTime.now(),
    );
    await ref.read(backlogProvider.notifier).add(item);
    _textCtrl.clear();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Añadido')));
    }
  }

  Future<void> _delete(String id) async {
    final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Confirmar'),
            content: const Text('¿Borrar este elemento?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Cancelar',
                    style: AppTextStyles.inter(
                        size: 13, color: AppColors.textDim)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Borrar',
                    style: AppTextStyles.inter(
                        size: 13, color: AppColors.danger)),
              ),
            ],
          ),
        ) ??
        false;
    if (!ok) return;
    await ref.read(backlogProvider.notifier).delete(id);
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
    final backlog = ref.watch(backlogProvider);

    List<BacklogItem> filtered = backlog;
    if (_filter == 'pending') filtered = backlog.where((b) => !b.done).toList();
    if (_filter == 'done') filtered = backlog.where((b) => b.done).toList();

    final priorityOrder = {'high': 0, 'med': 1, 'low': 2};
    filtered.sort((a, b) {
      if (a.done != b.done) return a.done ? 1 : -1;
      return (priorityOrder[a.priority] ?? 1)
          .compareTo(priorityOrder[b.priority] ?? 1);
    });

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
                Text('Añadir al backlog',
                    style:
                        AppTextStyles.fraunces(size: 18, color: AppColors.text)),
                const SizedBox(height: 14),
                _labeledField(
                  'QUÉ HAY QUE ESTUDIAR',
                  TextField(
                    controller: _textCtrl,
                    maxLines: 3,
                    style: AppTextStyles.inter(size: 13, color: AppColors.text),
                    decoration: const InputDecoration(
                      hintText:
                          'ej. Revisar línea en SB vs BB 3bet pots en turn Jxx',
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
                        'PRIORIDAD',
                        DropdownButtonFormField<String>(
                          value: _priority,
                          dropdownColor: AppColors.surface2,
                          style: AppTextStyles.inter(
                              size: 13, color: AppColors.text),
                          decoration: const InputDecoration(),
                          items: [
                            DropdownMenuItem(value: 'high', child: const Text('Alta')),
                            DropdownMenuItem(value: 'med', child: const Text('Media')),
                            DropdownMenuItem(value: 'low', child: const Text('Baja')),
                          ],
                          onChanged: (v) => setState(() => _priority = v!),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _add, child: const Text('Añadir')),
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
                Text('Pendientes',
                    style:
                        AppTextStyles.fraunces(size: 18, color: AppColors.text)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children: [
                    _filterChip('pending', 'Pendientes'),
                    _filterChip('done', 'Hechos'),
                    _filterChip('all', 'Todos'),
                  ],
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        backlog.isEmpty
                            ? 'Backlog vacío'
                            : 'Sin elementos con este filtro',
                        style: AppTextStyles.inter(
                            size: 13, color: AppColors.textDim),
                      ),
                    ),
                  )
                else
                  ...filtered.map((b) => BacklogTile(
                        item: b,
                        onToggle: () =>
                            ref.read(backlogProvider.notifier).toggle(b.id),
                        onDelete: () => _delete(b.id),
                      )),
              ],
            ),
          ),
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
