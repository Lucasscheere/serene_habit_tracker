import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../app/theme/theme.dart';
import '../domain/habit.dart';
import '../habits_providers.dart';
import 'widgets/habit_formatters.dart';

class NewHabitScreen extends ConsumerStatefulWidget {
  const NewHabitScreen({super.key, this.habit});

  /// Quando informado, a tela entra em modo de edição.
  final Habit? habit;

  @override
  ConsumerState<NewHabitScreen> createState() => _NewHabitScreenState();
}

class _NewHabitScreenState extends ConsumerState<NewHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  final Set<int> _selectedWeekdays = {
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
    DateTime.sunday,
  };

  bool _reminderEnabled = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 0);
  bool _saving = false;
  PermissionStatus? _notificationStatus;
  late final AppLifecycleListener _lifecycleListener;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.habit;
    if (existing != null) {
      _nameController.text = existing.name;
      _selectedWeekdays
        ..clear()
        ..addAll(existing.weekdays);
      final time = existing.reminderTime;
      if (time != null && time.contains(':')) {
        final parts = time.split(':');
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour != null && minute != null) {
          _reminderEnabled = true;
          _reminderTime = TimeOfDay(hour: hour, minute: minute);
        }
      } else {
        _reminderEnabled = false;
      }
    }
    _lifecycleListener = AppLifecycleListener(
      onResume: _checkNotificationPermission,
    );
    _checkNotificationPermission();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _checkNotificationPermission() async {
    final status = await Permission.notification.status;
    if (!mounted) return;
    setState(() => _notificationStatus = status);
  }

  Future<void> _handleReminderToggle(bool value) async {
    setState(() => _reminderEnabled = value);
    if (!value) return;

    final status = await Permission.notification.status;
    if (!mounted) return;
    if (status.isGranted) {
      setState(() => _notificationStatus = status);
      return;
    }

    if (status.isDenied) {
      final requested = await Permission.notification.request();
      if (!mounted) return;
      setState(() => _notificationStatus = requested);
    } else {
      setState(() => _notificationStatus = status);
    }
  }

  Future<void> _resolveNotificationPermission() async {
    final status = _notificationStatus;
    if (status != null && status.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }

    final requested = await Permission.notification.request();
    if (!mounted) return;
    setState(() => _notificationStatus = requested);
    if (requested.isPermanentlyDenied) {
      await openAppSettings();
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _toggleWeekday(int weekday) {
    setState(() {
      if (_selectedWeekdays.contains(weekday)) {
        if (_selectedWeekdays.length > 1) {
          _selectedWeekdays.remove(weekday);
        }
      } else {
        _selectedWeekdays.add(weekday);
      }
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedWeekdays.isEmpty) return;

    final repository = ref.read(habitRepositoryProvider);
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Faça login novamente para criar hábitos.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final name = _nameController.text.trim();
    final weekdays = Set.of(_selectedWeekdays);
    final reminderTime = _reminderEnabled ? _formatTime(_reminderTime) : null;
    final notifications = ref.read(habitNotificationServiceProvider);
    final existing = widget.habit;

    try {
      if (existing != null) {
        await repository.update(
          habitId: existing.id,
          name: name,
          weekdays: weekdays,
          reminderTime: reminderTime,
        );
        if (reminderTime != null) {
          await notifications.scheduleForHabit(
            habitId: existing.id,
            name: name,
            weekdays: weekdays,
            reminderTime: reminderTime,
          );
        } else {
          await notifications.cancelForHabit(existing.id);
        }
      } else {
        await repository.create(
          name: name,
          weekdays: weekdays,
          reminderTime: reminderTime,
        );
      }
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar o hábito. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar Hábito' : 'Novo Hábito',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colors.onSurface,
          ),
        ),
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.lg,
              AppSpacing.screenMargin,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Editar hábito' : 'Criar novo hábito',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 28,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Pequenas repetições diárias constroem transformações duradouras.',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 14,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text.rich(
                  TextSpan(
                    text: 'Qual hábito você quer cultivar? ',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                    children: [
                      TextSpan(
                        text: '*',
                        style: TextStyle(color: colors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: 'Ex: Tomar remédio, ler 10 páginas, caminhar...',
                    filled: true,
                    fillColor: colors.surfaceContainerLowest,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md + 2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.card,
                      borderSide: BorderSide(color: colors.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.card,
                      borderSide: BorderSide(color: colors.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadius.card,
                      borderSide: BorderSide(color: colors.primary, width: 1.5),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o nome do hábito.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Repetir',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final day in orderedWeekdays)
                      _WeekdayChip(
                        label: day.initial,
                        selected: _selectedWeekdays.contains(day.weekday),
                        onTap: () => _toggleWeekday(day.weekday),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                Text(
                  formatWeekdays(_selectedWeekdays),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLowest,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer.withValues(
                                alpha: 0.6,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.alarm,
                              size: 20,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Definir horário',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: colors.onSurface,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Lembrete calmo e pontual',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        fontSize: 13,
                                        color: colors.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _reminderEnabled,
                            onChanged: _handleReminderToggle,
                          ),
                        ],
                      ),
                      if (_reminderEnabled) ...[
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Horário do aviso',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontSize: 14,
                                color: colors.onSurface,
                              ),
                            ),
                            InkWell(
                              onTap: _pickTime,
                              borderRadius: AppRadius.button,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.secondaryContainer,
                                  borderRadius: AppRadius.button,
                                  border: Border.all(
                                    color: colors.outlineVariant,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _formatTime(_reminderTime),
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: colors.primary,
                                          ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Icon(
                                      Icons.schedule,
                                      size: 18,
                                      color: colors.onSurface,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_notificationStatus != null &&
                            !_notificationStatus!.isGranted) ...[
                          const SizedBox(height: AppSpacing.md),
                          _NotificationPermissionBanner(
                            onTap: _resolveNotificationPermission,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.spa_outlined,
                        size: 20,
                        color: colors.onSurface,
                      ),
                      const SizedBox(width: AppSpacing.sm + 4),
                      Expanded(
                        child: Text(
                          'Comece simples. Focar em apenas 2 minutos do novo '
                          'hábito elimina a resistência inicial.',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: 13,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _saving
                          ? 'Salvando...'
                          : _isEditing
                          ? 'Salvar alterações'
                          : 'Salvar hábito',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: TextButton(
                    onPressed: _saving ? null : () => context.pop(),
                    child: Text(
                      'Cancelar',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekdayChip extends StatelessWidget {
  const _WeekdayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.card,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceContainerLowest,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: selected ? colors.onPrimary : colors.onSurface,
          ),
        ),
      ),
    );
  }
}

class _NotificationPermissionBanner extends StatelessWidget {
  const _NotificationPermissionBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.errorContainer,
      borderRadius: AppRadius.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, size: 20, color: colors.error),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Text(
                  'Notificações desativadas. Ative a permissão nas '
                  'configurações do celular para agendar lembretes.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
