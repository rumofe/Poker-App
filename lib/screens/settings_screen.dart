import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Ajustes'),
        backgroundColor: AppColors.bg,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _dataCard(context, ref),
            const SizedBox(height: 12),
            _aboutCard(),
          ],
        ),
      ),
    );
  }

  Widget _dataCard(BuildContext context, WidgetRef ref) {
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
          Text('Datos',
              style: AppTextStyles.fraunces(size: 18, color: AppColors.text)),
          const SizedBox(height: 8),
          Text(
            'Tus datos se guardan en tu dispositivo. Exporta periódicamente una copia de seguridad.',
            style: AppTextStyles.inter(size: 13, color: AppColors.textDim),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton(
                onPressed: () => _export(context, ref),
                child: const Text('Exportar JSON'),
              ),
              OutlinedButton(
                onPressed: () => _import(context, ref),
                child: const Text('Importar'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: AppColors.borderSoft),
          const SizedBox(height: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.border),
            ),
            onPressed: () => _wipe(context, ref),
            child: const Text('Borrar todo'),
          ),
        ],
      ),
    );
  }

  Widget _aboutCard() {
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
          Text('Sobre esta app',
              style: AppTextStyles.fraunces(size: 18, color: AppColors.text)),
          const SizedBox(height: 10),
          Text(
            'Complemento a PokerTracker 4. PT4 mide lo cuantitativo (ROI, winrate, stats postflop). Esta app mide lo cualitativo: tilt, calidad percibida, estudio, backlog, objetivos.',
            style: AppTextStyles.inter(size: 13, color: AppColors.textDim),
          ),
          const SizedBox(height: 10),
          Text('Principios:',
              style: AppTextStyles.inter(size: 13, color: AppColors.textDim)),
          const SizedBox(height: 4),
          Text('— Proceso > Resultados',
              style: AppTextStyles.inter(size: 13, color: AppColors.textDim)),
          Text('— Un frente a la vez',
              style: AppTextStyles.inter(size: 13, color: AppColors.textDim)),
          Text('— Registro obligatorio',
              style: AppTextStyles.inter(size: 13, color: AppColors.textDim)),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    try {
      final repo = ref.read(repositoryProvider);
      final data = repo.exportAll();
      final json = const JsonEncoder.withIndent('  ').convert(data);
      final dir = await getTemporaryDirectory();
      final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final file = File('${dir.path}/poker-progress-$dateStr.json');
      await file.writeAsString(json);
      await Share.shareXFiles([XFile(file.path)],
          text: 'Poker Progress export $dateStr');
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Exportado')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error al exportar: $e')));
      }
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result == null || result.files.isEmpty) return;
      final path = result.files.single.path;
      if (path == null) return;
      final content = await File(path).readAsString();
      final data = json.decode(content) as Map<String, dynamic>;

      if (!context.mounted) return;
      final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Importar datos'),
              content: const Text(
                  '¿Reemplazar todos los datos actuales por los del archivo?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text('Cancelar',
                      style: AppTextStyles.inter(
                          size: 13, color: AppColors.textDim)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text('Importar',
                      style: AppTextStyles.inter(
                          size: 13, color: AppColors.accent)),
                ),
              ],
            ),
          ) ??
          false;
      if (!ok) return;

      final repo = ref.read(repositoryProvider);
      await repo.importAll(data);

      ref.read(sessionsProvider.notifier).reload();
      ref.read(studiesProvider.notifier).reload();
      ref.read(backlogProvider.notifier).reload();
      ref.read(goalProvider.notifier).reload();

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Importado')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Archivo inválido')));
      }
    }
  }

  Future<void> _wipe(BuildContext context, WidgetRef ref) async {
    final ok1 = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Borrar todo'),
            content: const Text(
                '¿Borrar TODOS los datos? Esta acción no se puede deshacer.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text('Cancelar',
                      style: AppTextStyles.inter(
                          size: 13, color: AppColors.textDim))),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text('Continuar',
                      style: AppTextStyles.inter(
                          size: 13, color: AppColors.danger))),
            ],
          ),
        ) ??
        false;
    if (!ok1 || !context.mounted) return;

    final ok2 = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('¿Seguro?'),
            content: const Text('Última confirmación.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text('Cancelar',
                      style: AppTextStyles.inter(
                          size: 13, color: AppColors.textDim))),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text('Borrar todo',
                      style: AppTextStyles.inter(
                          size: 13, color: AppColors.danger))),
            ],
          ),
        ) ??
        false;
    if (!ok2) return;

    await ref.read(repositoryProvider).wipeAll();
    ref.read(sessionsProvider.notifier).reload();
    ref.read(studiesProvider.notifier).reload();
    ref.read(backlogProvider.notifier).reload();
    ref.read(goalProvider.notifier).reload();

    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Todo borrado')));
    }
  }
}
