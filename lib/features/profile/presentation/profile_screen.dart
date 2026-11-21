import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/backup_service.dart';
import '../data/profile_providers.dart';
import '../data/profile_repository.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _busy = false;

  void _message(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      _message(
        error is BackupValidationException ? error.message : error.toString(),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editMeasurement(
    ProfileSettings settings, [
    BodyMeasurement? measurement,
  ]) async {
    final result = await showDialog<_MeasurementDraft>(
      context: context,
      builder: (_) =>
          _MeasurementDialog(settings: settings, measurement: measurement),
    );
    if (result == null) return;
    await ref
        .read(profileRepositoryProvider)
        .saveMeasurement(
          id: measurement?.id,
          recordedAt: result.recordedAt,
          bodyweightKg: result.bodyweightKg,
          chestCm: result.chestCm,
          waistCm: result.waistCm,
          hipsCm: result.hipsCm,
          armCm: result.armCm,
          thighCm: result.thighCm,
        );
  }

  Future<void> _addPhoto() => _run(() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1800,
    );
    if (image == null) return;
    final bytes = await image.readAsBytes();
    if (bytes.isEmpty) throw StateError('The selected image is empty.');
    if (!mounted) return;
    final notesController = TextEditingController();
    final notes = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add progress photo'),
        content: TextField(
          controller: notesController,
          maxLength: 240,
          decoration: const InputDecoration(labelText: 'Notes (optional)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, notesController.text.trim()),
            child: const Text('Save photo'),
          ),
        ],
      ),
    );
    notesController.dispose();
    if (notes == null) return;
    await ref
        .read(profileRepositoryProvider)
        .addPhoto(
          recordedAt: DateTime.now(),
          fileName: image.name,
          bytes: Uint8List.fromList(bytes),
          mimeType: image.mimeType ?? _mimeType(image.name),
          notes: notes,
        );
  });

  Future<void> _exportBackup() => _run(() async {
    final bytes = await ref.read(backupServiceProvider).exportBackup();
    final now = DateTime.now();
    final stamp =
        '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
    final saved = await FilePicker.saveFile(
      fileName: 'forge-backup-$stamp.forgebackup',
      bytes: bytes,
      mimeType: 'application/json',
      dialogTitle: 'Save FORGE backup',
    );
    if (saved != null) _message('Backup exported successfully.');
  });

  Future<void> _importBackup() => _run(() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Choose a FORGE backup',
      type: FileType.custom,
      allowedExtensions: const ['forgebackup', 'json'],
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final service = ref.read(backupServiceProvider);
    final summary = await service.validate(bytes);
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace local FORGE data?'),
        content: Text(
          'Validated ${summary.rowCount} records from ${_date(summary.exportedAt.toLocal())}. '
          'This replaces the current local database. Export a backup first if you need it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Replace data'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await service.restore(bytes);
    _message('Backup restored successfully.');
  });

  @override
  Widget build(BuildContext context) {
    final settings =
        ref.watch(profileSettingsProvider).asData?.value ??
        const ProfileSettings();
    final measurements = ref.watch(bodyMeasurementsProvider);
    final photos = ref.watch(progressPhotosProvider);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      children: [
        Text(
          'PROFILE / LOCAL & PRIVATE',
          style: TextStyle(
            color: theme.colorScheme.primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Your training data, under your control.',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 24),
        _Section(
          title: 'Body measurements',
          action: FilledButton.tonalIcon(
            onPressed: _busy ? null : () => _editMeasurement(settings),
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
          child: measurements.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => const Text('Measurements could not be loaded.'),
            data: (items) => items.isEmpty
                ? const Text('No measurements recorded yet.')
                : Column(
                    children: [
                      for (final item in items)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(_measurementSummary(item, settings)),
                          subtitle: Text(_date(item.recordedAt)),
                          onTap: () => _editMeasurement(settings, item),
                          trailing: IconButton(
                            tooltip: 'Delete measurement',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => ref
                                .read(profileRepositoryProvider)
                                .deleteMeasurement(item.id),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'Progress photos',
          action: FilledButton.tonalIcon(
            onPressed: _busy ? null : _addPhoto,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('Add'),
          ),
          child: photos.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => const Text('Progress photos could not be loaded.'),
            data: (items) => items.isEmpty
                ? const Text('No progress photos stored.')
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisExtent: 220,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: items.length,
                    itemBuilder: (context, index) => _PhotoCard(
                      photo: items[index],
                      onDelete: () => ref
                          .read(profileRepositoryProvider)
                          .deletePhoto(items[index].id),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        _SettingsSection(settings: settings, disabled: _busy),
        const SizedBox(height: 16),
        _Section(
          title: 'Backup & restore',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : _exportBackup,
                icon: const Icon(Icons.download_rounded),
                label: const Text('Export backup'),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _importBackup,
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Restore backup'),
              ),
            ],
          ),
        ),
        if (_busy) ...[
          const SizedBox(height: 16),
          const LinearProgressIndicator(),
        ],
      ],
    );
  }
}

class _SettingsSection extends ConsumerWidget {
  const _SettingsSection({required this.settings, required this.disabled});
  final ProfileSettings settings;
  final bool disabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(profileRepositoryProvider);
    return _Section(
      title: 'Settings',
      child: Column(
        children: [
          DropdownButtonFormField<WeightUnit>(
            initialValue: settings.weightUnit,
            decoration: const InputDecoration(labelText: 'Weight unit'),
            items: const [
              DropdownMenuItem(
                value: WeightUnit.kilograms,
                child: Text('Kilograms (kg)'),
              ),
              DropdownMenuItem(
                value: WeightUnit.pounds,
                child: Text('Pounds (lb)'),
              ),
            ],
            onChanged: disabled
                ? null
                : (value) => repo.saveSetting(
                    'weightUnit',
                    value == WeightUnit.pounds ? 'lb' : 'kg',
                  ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ForgeThemePreference>(
            initialValue: settings.theme,
            decoration: const InputDecoration(labelText: 'Theme'),
            items: const [
              DropdownMenuItem(
                value: ForgeThemePreference.light,
                child: Text('FORGE light'),
              ),
              DropdownMenuItem(
                value: ForgeThemePreference.dark,
                child: Text('FORGE dark'),
              ),
              DropdownMenuItem(
                value: ForgeThemePreference.black,
                child: Text('OLED black'),
              ),
            ],
            onChanged: disabled
                ? null
                : (value) => repo.saveSetting(
                    'theme',
                    switch (value) {
                      ForgeThemePreference.light => 'light',
                      ForgeThemePreference.black => 'black',
                      _ => 'dark',
                    },
                  ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: settings.defaultBarKg.toString(),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Default bar weight (kg)',
            ),
            onFieldSubmitted: disabled
                ? null
                : (value) {
                    final parsed = double.tryParse(value.replaceAll(',', '.'));
                    if (parsed != null && parsed >= 0) {
                      repo.saveSetting('defaultBarKg', parsed.toString());
                    }
                  },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Confirm before finishing workouts'),
            value: settings.confirmWorkoutFinish,
            onChanged: disabled
                ? null
                : (value) => repo.saveSetting('confirmWorkoutFinish', '$value'),
          ),
        ],
      ),
    );
  }
}

class _MeasurementDialog extends StatefulWidget {
  const _MeasurementDialog({required this.settings, this.measurement});
  final ProfileSettings settings;
  final BodyMeasurement? measurement;

  @override
  State<_MeasurementDialog> createState() => _MeasurementDialogState();
}

class _MeasurementDialogState extends State<_MeasurementDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    final item = widget.measurement;
    final weight = item?.bodyweightKg == null
        ? null
        : widget.settings.weightUnit == WeightUnit.pounds
        ? item!.bodyweightKg! * 2.2046226218
        : item!.bodyweightKg;
    _controllers =
        [
              weight,
              item?.chestCm,
              item?.waistCm,
              item?.hipsCm,
              item?.armCm,
              item?.thighCm,
            ]
            .map(
              (value) =>
                  TextEditingController(text: value?.toStringAsFixed(1) ?? ''),
            )
            .toList();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _value(int index) {
    final text = _controllers[index].text.trim().replaceAll(',', '.');
    return text.isEmpty ? null : double.tryParse(text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.measurement == null ? 'Add measurements' : 'Edit measurements',
    ),
    content: SizedBox(
      width: 440,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (final entry in [
                'Bodyweight (${widget.settings.weightUnit == WeightUnit.pounds ? 'lb' : 'kg'})',
                'Chest (cm)',
                'Waist (cm)',
                'Hips (cm)',
                'Arm (cm)',
                'Thigh (cm)',
              ].indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    controller: _controllers[entry.$1],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: entry.$2),
                    validator: (value) {
                      final text = value?.trim().replaceAll(',', '.') ?? '';
                      if (text.isEmpty) return null;
                      final parsed = double.tryParse(text);
                      return parsed == null || parsed <= 0
                          ? 'Enter a positive number'
                          : null;
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          final values = [for (var i = 0; i < 6; i++) _value(i)];
          if (values.every((value) => value == null)) return;
          final weightKg = values[0] == null
              ? null
              : widget.settings.weightUnit == WeightUnit.pounds
              ? values[0]! / 2.2046226218
              : values[0];
          Navigator.pop(
            context,
            _MeasurementDraft(
              recordedAt: widget.measurement?.recordedAt ?? DateTime.now(),
              bodyweightKg: weightKg,
              chestCm: values[1],
              waistCm: values[2],
              hipsCm: values[3],
              armCm: values[4],
              thighCm: values[5],
            ),
          );
        },
        child: const Text('Save'),
      ),
    ],
  );
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.photo, required this.onDelete});
  final ProgressPhoto photo;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (photo.imageData case final bytes?)
          Image.memory(bytes, fit: BoxFit.cover)
        else
          const EmptyState(
            icon: Icons.broken_image_outlined,
            title: 'Photo unavailable',
            message: 'The original file is no longer accessible.',
          ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            color: Colors.black87,
            padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
            child: Row(
              children: [
                Expanded(child: Text(_date(photo.recordedAt))),
                IconButton(
                  tooltip: 'Delete photo',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.action});
  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ?action,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  );
}

class _MeasurementDraft {
  const _MeasurementDraft({
    required this.recordedAt,
    this.bodyweightKg,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.armCm,
    this.thighCm,
  });

  final DateTime recordedAt;
  final double? bodyweightKg;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? armCm;
  final double? thighCm;
}

String _measurementSummary(BodyMeasurement item, ProfileSettings settings) {
  final values = <String>[];
  if (item.bodyweightKg case final kg?) {
    final value = settings.weightUnit == WeightUnit.pounds
        ? kg * 2.2046226218
        : kg;
    final unit = settings.weightUnit == WeightUnit.pounds ? 'lb' : 'kg';
    values.add('${value.toStringAsFixed(1)} $unit');
  }
  if (item.waistCm case final waist?) {
    values.add('Waist ${waist.toStringAsFixed(1)} cm');
  }
  return values.isEmpty ? 'Body measurements' : values.join(' · ');
}

String _date(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

String _mimeType(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}
