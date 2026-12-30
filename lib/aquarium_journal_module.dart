import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import 'models/aquarium_model.dart';
import 'l10n/app_localizations.dart';
import 'utils/localized_labels.dart';
import 'utils/recurrence_interval.dart';
import 'utils/recurrence_format.dart';
import 'utils/scan_image.dart';

import 'package:akwarium/utils/app_snackbar.dart';

const _ink = Color(0xFFF2F8F6);
const _surface = Color(0xFFFFFFFF);
const _textPrimary = Color(0xFF0F2D2A);
const _textSecondary = Color(0xFF4A5568);
const _cyan = Color(0xFF00897B);
const _green = Color(0xFF2E7D5B);
const _coral = Color(0xFFC62828);

class JournalTimelineView extends StatefulWidget {
  const JournalTimelineView({super.key});

  @override
  State<JournalTimelineView> createState() => _JournalTimelineViewState();
}

class _JournalTimelineViewState extends State<JournalTimelineView> {
  final _searchController = TextEditingController();
  JournalCategory? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AquariumProvider>();
    final query = _searchController.text.toLowerCase();
    final entries = provider.journalEntries.where((entry) {
      final matchesQuery =
          query.isEmpty ||
          '${entry.title} ${entry.description} ${entry.tags.join(' ')}'
              .toLowerCase()
              .contains(query);
      return matchesQuery && (_category == null || entry.category == _category);
    }).toList();

    return Scaffold(
      backgroundColor: _ink,
      appBar: AppBar(
        backgroundColor: _surface,
        foregroundColor: _textPrimary,
        title: Text(l10n.journalTitle),
        actions: [
          IconButton(
            tooltip: l10n.compareBeforeAfterTitle,
            onPressed: () => _openComparer(context, entries),
            icon: const Icon(Icons.compare_outlined),
          ),
          IconButton(
            tooltip: l10n.calendarTasksTitle,
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const AquariumCalendarView()),
            ),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          IconButton(
            tooltip: l10n.addEntryTooltip,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const AddJournalEntryModal(),
            ),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final content = _JournalContent(
              searchController: _searchController,
              category: _category,
              entries: entries,
              onSearch: () => setState(() {}),
              onCategory: (value) => setState(() => _category = value),
            );
            if (constraints.maxWidth < 760) return content;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: content),
                    const SizedBox(width: 18),
                    const Expanded(child: AquariumCalendarView(compact: true)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openComparer(BuildContext context, List<JournalEntry> entries) {
    final images = entries.expand((entry) => entry.imagePaths).toList();
    if (images.length < 2) {
      context.showAppSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.photoCompareMinimumCount),
        ),
      );
      return;
    }
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ImageGrowthComparer(before: images[0], after: images[1]),
      ),
    );
  }
}

class _JournalContent extends StatelessWidget {
  const _JournalContent({
    required this.searchController,
    required this.category,
    required this.entries,
    required this.onSearch,
    required this.onCategory,
  });

  final TextEditingController searchController;
  final JournalCategory? category;
  final List<JournalEntry> entries;
  final VoidCallback onSearch;
  final ValueChanged<JournalCategory?> onCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: searchController,
            onChanged: (_) => onSearch(),
            style: const TextStyle(color: _textPrimary),
            decoration: InputDecoration(
              hintText: l10n.journalSearchHint,
              hintStyle: const TextStyle(color: _textSecondary),
              prefixIcon: const Icon(Icons.search, color: _cyan),
              filled: true,
              fillColor: _surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.filterAll),
                  selected: category == null,
                  onSelected: (_) => onCategory(null),
                ),
                ...JournalCategory.values.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(journalCategoryLabel(l10n, item)),
                      selected: category == item,
                      onSelected: (_) => onCategory(item),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (entries.isEmpty)
            const _DarkEmptyState()
          else
            ...entries.map((entry) => _TimelineEntry(entry: entry)),
        ],
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: _cyan,
                  shape: BoxShape.circle,
                ),
              ),
              Container(width: 2, height: 110, color: _cyan.withAlpha(70)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Card(
              color: _surface,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.type == 'waterTest'
                                ? AppLocalizations.of(context)!.waterTestTitle
                                : entry.title,
                            style: const TextStyle(
                              color: _textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          _date(entry.date),
                          style: const TextStyle(
                            color: _textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entry.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _textSecondary),
                    ),
                    if (entry.imagePaths.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 68,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: entry.imagePaths.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, index) =>
                              _JournalImage(source: entry.imagePaths[index]),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        _DarkTag(
                          label: journalCategoryLabel(
                            AppLocalizations.of(context)!,
                            entry.category,
                          ),
                        ),
                        ...entry.tags.map((tag) => _DarkTag(label: '#$tag')),
                        if (entry.attachedWaterParameters != null)
                          const _DarkTag(label: 'Pomiary wody'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AquariumCalendarView extends StatefulWidget {
  const AquariumCalendarView({super.key, this.compact = false});

  final bool compact;

  @override
  State<AquariumCalendarView> createState() => _AquariumCalendarViewState();
}

class _AquariumCalendarViewState extends State<AquariumCalendarView> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tasks = context.watch<AquariumProvider>().tasks;
    final dayTasks = _taskOccurrencesOnDay(tasks, _selectedDay);
    final upcoming =
        tasks.where((task) => !task.isCompletedForCurrentDay).toList()
          ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));

    return Scaffold(
      backgroundColor: _ink,
      appBar: widget.compact
          ? null
          : AppBar(
              backgroundColor: _surface,
              foregroundColor: _textPrimary,
              title: Text(l10n.calendarTasksTitle),
              actions: [
                IconButton(
                  tooltip: l10n.addTask,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const AddTaskModal(),
                  ),
                  icon: const Icon(Icons.add_task),
                ),
              ],
            ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.compact)
              FilledButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const AddTaskModal(),
                ),
                icon: const Icon(Icons.add),
                label: Text(l10n.addTask),
              ),
            if (!widget.compact) const SizedBox(height: 12),
            Card(
              color: _surface,
              child: TableCalendar<AquariumTask>(
                locale: Localizations.localeOf(context).languageCode,
                firstDay: DateTime.utc(2020),
                lastDay: DateTime.utc(2035),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
                onDaySelected: (selected, focused) => setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                }),
                eventLoader: (day) => _taskOccurrencesOnDay(tasks, day),
                calendarStyle: const CalendarStyle(
                  defaultTextStyle: TextStyle(color: _textPrimary),
                  weekendTextStyle: TextStyle(color: _cyan),
                  outsideTextStyle: TextStyle(color: Colors.black26),
                  selectedDecoration: BoxDecoration(
                    color: _cyan,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: Color(0xFFB2DFDB),
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: _green,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  titleTextStyle: TextStyle(
                    color: _textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                  formatButtonVisible: false,
                  leftChevronIcon: Icon(Icons.chevron_left, color: _cyan),
                  rightChevronIcon: Icon(Icons.chevron_right, color: _cyan),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              isSameDay(_selectedDay, DateTime.now())
                  ? l10n.forToday
                  : l10n.selectedDay,
              style: const TextStyle(
                color: _textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            if (dayTasks.isEmpty)
              Text(l10n.noTasksForDay, style: TextStyle(color: _textSecondary))
            else
              ...dayTasks.map(
                (task) => _TaskTile(
                  task: task,
                  canComplete: !_isFutureOccurrence(task.nextDueDate),
                ),
              ),
            if (upcoming.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                l10n.upcomingTasks,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ...upcoming
                  .take(5)
                  .map((task) => _TaskTile(task: task, canComplete: true)),
            ],
          ],
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, required this.canComplete});

  final AquariumTask task;
  final bool canComplete;

  @override
  Widget build(BuildContext context) {
    final overdue =
        task.nextDueDate.isBefore(DateTime.now()) &&
        !task.isCompletedForCurrentDay;
    return Card(
      color: _surface,
      child: ListTile(
        leading: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: IconButton(
            key: ValueKey(task.isCompletedForCurrentDay),
            tooltip: task.isCompletedForCurrentDay
                ? 'Odznacz jako zrobione'
                : 'Oznacz jako wykonane',
            icon: Icon(
              task.isCompletedForCurrentDay
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: task.isCompletedForCurrentDay
                  ? _green
                  : (overdue ? _coral : _cyan),
            ),
            onPressed: canComplete
                ? () async => _toggleTask(context, task)
                : null,
          ),
        ),
        title: Text(
          task.title,
          style: const TextStyle(
            color: _textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${task.description}\n${_date(task.nextDueDate)}',
          style: TextStyle(color: overdue ? _coral : _textSecondary),
        ),
        isThreeLine: true,
      ),
    );
  }

}

List<AquariumTask> _taskOccurrencesOnDay(
  Iterable<AquariumTask> tasks,
  DateTime day,
) {
  final occurrences = <AquariumTask>[];
  for (final task in tasks) {
    final date = task.recurrence == TaskRecurrence.once
        ? (isSameDay(task.nextDueDate, day) ? task.nextDueDate : null)
        : recurrenceOccurrenceOnDay(
            firstDueDate: task.nextDueDate,
            day: day,
            intervalCount: task.repeatCount,
            unit: task.intervalUnit,
          );
    if (date != null) occurrences.add(task.onOccurrence(date));
  }
  return occurrences..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
}

bool _isFutureOccurrence(DateTime date) {
  final now = DateTime.now();
  return DateTime(date.year, date.month, date.day).isAfter(
    DateTime(now.year, now.month, now.day),
  );
}

Future<void> _toggleTask(BuildContext context, AquariumTask task) async {
  final provider = context.read<AquariumProvider>();
  try {
    if (task.isCompletedForCurrentDay) {
      if (task.recurrence == TaskRecurrence.once) {
        await provider.reopenTask(task.id);
      }
    } else {
      await provider.completeTask(task.id);
    }
  } catch (error, stackTrace) {
    debugPrint('Aquarium task update failed: $error\n$stackTrace');
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.aquariumTaskUpdateFailed),
        ),
      );
    }
  }
}

class AddTaskModal extends StatefulWidget {
  const AddTaskModal({super.key});

  @override
  State<AddTaskModal> createState() => _AddTaskModalState();
}

class _AddTaskModalState extends State<AddTaskModal> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  TaskRecurrence _recurrence = TaskRecurrence.weekly;
  int _interval = 1;
  RecurrenceUnit _intervalUnit = RecurrenceUnit.weeks;
  TimeOfDay _reminder = const TimeOfDay(hour: 9, minute: 0);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.newTask),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _title,
                decoration: InputDecoration(labelText: l10n.taskTitleLabel),
              ),
              TextField(
                controller: _description,
                decoration: InputDecoration(labelText: l10n.descriptionLabel),
              ),
              DropdownButtonFormField<TaskRecurrence>(
                initialValue: _recurrence,
                decoration: InputDecoration(labelText: l10n.repeatLabel),
                items: [
                  DropdownMenuItem(
                    value: TaskRecurrence.once,
                    child: Text(l10n.oneTime),
                  ),
                  DropdownMenuItem(
                    value: TaskRecurrence.daily,
                    child: Text(l10n.dailyRecurrence),
                  ),
                  DropdownMenuItem(
                    value: TaskRecurrence.everyXDays,
                    child: Text(l10n.everyXDays),
                  ),
                  DropdownMenuItem(
                    value: TaskRecurrence.weekly,
                    child: Text(l10n.weeklyRecurrence),
                  ),
                  DropdownMenuItem(
                    value: TaskRecurrence.monthly,
                    child: Text(l10n.monthlyRecurrence),
                  ),
                ],
                onChanged: (value) => setState(() => _recurrence = value!),
              ),
              if (_recurrence == TaskRecurrence.everyXDays)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: '$_interval',
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.repeatEveryLabel,
                        ),
                        onChanged: (value) =>
                            _interval = int.tryParse(value) ?? 0,
                        validator: (value) {
                          final count = int.tryParse(value?.trim() ?? '');
                          return count == null || count < 1
                              ? l10n.enterPositiveDays
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<RecurrenceUnit>(
                        initialValue: _intervalUnit,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.intervalUnitLabel,
                        ),
                        items: RecurrenceUnit.values
                            .map(
                              (unit) => DropdownMenuItem(
                                value: unit,
                                child: Text(
                                  formatRecurrenceUnit(l10n, 2, unit),
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _intervalUnit = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.reminderTimeLabel),
                subtitle: Text(_reminder.format(context)),
                trailing: const Icon(Icons.notifications_outlined),
                onTap: () async {
                  final value = await showTimePicker(
                    context: context,
                    initialTime: _reminder,
                  );
                  if (value != null) setState(() => _reminder = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<AquariumProvider>();
    final aquariumId = provider.resolveAquariumId();
    if (aquariumId.isEmpty) {
      context.showAppSnackBar(SnackBar(content: Text(l10n.addAquariumToStart)));
      return;
    }

    final now = DateTime.now();
    var firstDue = DateTime(
      now.year,
      now.month,
      now.day,
      _reminder.hour,
      _reminder.minute,
    );
    if (firstDue.isBefore(now)) {
      firstDue = firstDue.add(const Duration(days: 1));
    }
    final task = AquariumTask(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      aquariumId: aquariumId,
      title: _title.text.trim(),
      description: _description.text.trim(),
      recurrence: _recurrence,
      intervalDays: _recurrence == TaskRecurrence.everyXDays
          ? recurrenceIntervalDays(_interval, _intervalUnit)
          : 1,
      intervalCount: _recurrence == TaskRecurrence.everyXDays ? _interval : 1,
      intervalUnit: _intervalUnit,
      nextDueDate: firstDue,
      reminderMinutes: _reminder.hour * 60 + _reminder.minute,
    );
    try {
      await provider.addTask(task);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (error, stackTrace) {
      debugPrint('Aquarium task save failed: $error\n$stackTrace');
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.aquariumTaskSaveFailed),
        ),
      );
    }
  }
}

class AddJournalEntryModal extends StatefulWidget {
  const AddJournalEntryModal({super.key});

  @override
  State<AddJournalEntryModal> createState() => _AddJournalEntryModalState();
}

class _AddJournalEntryModalState extends State<AddJournalEntryModal> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _tags = TextEditingController();
  final _picker = ImagePicker();
  JournalCategory _category = JournalCategory.observation;
  bool _attachWater = false;
  final List<String> _images = [];

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _tags.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.newJournalEntry),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              decoration: InputDecoration(labelText: l10n.taskTitleLabel),
            ),
            TextField(
              controller: _notes,
              maxLines: 4,
              decoration: InputDecoration(labelText: l10n.noteLabel),
            ),
            DropdownButtonFormField<JournalCategory>(
              initialValue: _category,
              decoration: InputDecoration(labelText: l10n.category),
              items: JournalCategory.values
                  .map(
                    (item) => DropdownMenuItem(
                      value: item,
                      child: Text(journalCategoryLabel(l10n, item)),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
            TextField(
              controller: _tags,
              decoration: InputDecoration(labelText: l10n.tagsCommaSeparated),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _attachWater,
              onChanged: (value) =>
                  setState(() => _attachWater = value ?? false),
              title: Text(l10n.attachLatestWaterMeasurement),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _pickImages(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l10n.galleryAction),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _pickImages(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(l10n.cameraAction),
                  ),
                ],
              ),
            ),
            if (_images.isNotEmpty)
              Text(l10n.photosReadyToSave(_images.length)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }

  Future<void> _pickImages(ImageSource source) async {
    final cameraImage = source == ImageSource.camera
        ? await _picker.pickImage(
            source: source,
            imageQuality: scanImageQuality,
            maxWidth: scanImageMaxDimension,
            maxHeight: scanImageMaxDimension,
          )
        : null;
    final selected = source == ImageSource.camera
        ? (cameraImage == null ? <XFile>[] : [cameraImage])
        : await _picker.pickMultiImage(
            imageQuality: scanImageQuality,
            maxWidth: scanImageMaxDimension,
            maxHeight: scanImageMaxDimension,
          );
    for (final file in selected) {
      final bytes = await file.readAsBytes();
      _images.add(
        'data:image/${file.name.split('.').last};base64,${base64Encode(bytes)}',
      );
    }
    if (mounted) setState(() {});
  }

  void _save() {
    if (_title.text.trim().isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<AquariumProvider>();
    final aquariumId = provider.resolveAquariumId();
    if (aquariumId.isEmpty) {
      context.showAppSnackBar(SnackBar(content: Text(l10n.addAquariumToStart)));
      return;
    }

    final tests = provider.waterTests;
    final latest = tests.isEmpty ? null : tests.first;
    final attached = _attachWater && latest != null
        ? {
            'pH': ?latest.ph,
            'NO3': ?latest.no3,
            'PO4': ?latest.po4,
            'Fe': ?latest.fe,
          }
        : null;
    provider.addJournalEntry(
      JournalEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        aquariumId: aquariumId,
        date: DateTime.now(),
        title: _title.text.trim(),
        description: _notes.text.trim(),
        type: 'journal',
        imagePaths: List.unmodifiable(_images),
        category: _category,
        tags: _tags.text
            .split(',')
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty)
            .toList(),
        attachedWaterParameters: attached,
      ),
    );
    Navigator.pop(context);
  }
}

class ImageGrowthComparer extends StatefulWidget {
  const ImageGrowthComparer({
    required this.before,
    required this.after,
    super.key,
  });

  final String before;
  final String after;

  @override
  State<ImageGrowthComparer> createState() => _ImageGrowthComparerState();
}

class _ImageGrowthComparerState extends State<ImageGrowthComparer> {
  double _split = .5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ink,
      appBar: AppBar(
        backgroundColor: _surface,
        foregroundColor: _textPrimary,
        title: Text(AppLocalizations.of(context)!.compareBeforeAfterTitle),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => Stack(
                    fit: StackFit.expand,
                    children: [
                      _ImageSource(source: widget.after),
                      ClipRect(
                        clipper: _RightClipper(_split),
                        child: _ImageSource(source: widget.before),
                      ),
                      Align(
                        alignment: Alignment(_split * 2 - 1, 0),
                        child: Container(width: 3, color: _cyan),
                      ),
                    ],
                  ),
                ),
              ),
              Slider(
                value: _split,
                onChanged: (value) => setState(() => _split = value),
                activeColor: _cyan,
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('PRZED', style: TextStyle(color: _textSecondary)),
                  Text('PO', style: TextStyle(color: _textSecondary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RightClipper extends CustomClipper<Rect> {
  const _RightClipper(this.split);
  final double split;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * split, size.height);

  @override
  bool shouldReclip(_RightClipper oldClipper) => oldClipper.split != split;
}

class _ImageSource extends StatelessWidget {
  const _ImageSource({required this.source});
  final String source;

  @override
  Widget build(BuildContext context) {
    if (source.startsWith('data:')) {
      return Image.memory(
        base64Decode(source.split(',').last),
        fit: BoxFit.contain,
      );
    }
    return Image.network(
      source,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Icon(
        Icons.image_not_supported,
        color: _textSecondary,
        size: 48,
      ),
    );
  }
}

class _JournalImage extends StatelessWidget {
  const _JournalImage({required this.source});
  final String source;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: SizedBox(width: 68, child: _ImageSource(source: source)),
  );
}

class _DarkTag extends StatelessWidget {
  const _DarkTag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(
      label,
      style: const TextStyle(fontSize: 11, color: _textPrimary),
    ),
    backgroundColor: const Color(0xFFE0F2F1),
    side: BorderSide.none,
    visualDensity: VisualDensity.compact,
  );
}

class _DarkEmptyState extends StatelessWidget {
  const _DarkEmptyState();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Center(
      child: Text(
        AppLocalizations.of(context)!.noJournalEntries,
        style: const TextStyle(color: _textSecondary),
      ),
    ),
  );
}

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
