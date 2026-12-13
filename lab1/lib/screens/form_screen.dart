import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../utils/format.dart';
import '../widgets/confirm_dialog.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.initial});

  final Workout? initial;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final Workout _start;
  late final TextEditingController _title;
  late final TextEditingController _venue;
  late final TextEditingController _limit;
  late final TextEditingController _notes;
  final _dateText = TextEditingController();
  final _timeText = TextEditingController();

  final _titleFocus = FocusNode();
  final _venueFocus = FocusNode();
  final _limitFocus = FocusNode();
  final _notesFocus = FocusNode();

  late final WorkoutType? _initialType;
  late final DateTime? _initialDate;
  late final TimeOfDay? _initialTime;

  WorkoutType? _type;
  DateTime? _date;
  TimeOfDay? _time;
  late bool _online;
  bool _saving = false;

  bool get _isNew => widget.initial == null;

  @override
  void initState() {
    super.initState();
    _start = widget.initial ?? Workout.empty();
    _title = TextEditingController(text: _start.title);
    _venue = TextEditingController(text: _start.venue);
    _limit = TextEditingController(text: '${_start.maxParticipants}');
    _notes = TextEditingController(text: _start.notes ?? '');
    _online = _start.online;
    _initialType = _isNew ? null : _start.type;
    _initialDate = _isNew ? null : DateUtils.dateOnly(_start.startsAt);
    _initialTime = _isNew ? null : TimeOfDay.fromDateTime(_start.startsAt);
    _type = _initialType;
    _setDate(_initialDate);
    _setTime(_initialTime);
  }

  @override
  void dispose() {
    for (final controller in [
      _title,
      _venue,
      _limit,
      _notes,
      _dateText,
      _timeText,
    ]) {
      controller.dispose();
    }
    for (final node in [_titleFocus, _venueFocus, _limitFocus, _notesFocus]) {
      node.dispose();
    }
    super.dispose();
  }

  void _setDate(DateTime? date) {
    _date = date;
    _dateText.text = date == null ? '' : '${formatDay(date)} ${date.year}';
  }

  void _setTime(TimeOfDay? time) {
    _time = time;
    _timeText.text = time == null ? '' : formatClock(time.hour, time.minute);
  }

  DateTime? get _startsAt => switch ((_date, _time)) {
    (final d?, final t?) => DateTime(d.year, d.month, d.day, t.hour, t.minute),
    _ => null,
  };

  bool get _dirty =>
      _title.text != _start.title ||
      _venue.text != _start.venue ||
      _limit.text != '${_start.maxParticipants}' ||
      _notes.text != (_start.notes ?? '') ||
      _online != _start.online ||
      _type != _initialType ||
      _date != _initialDate ||
      _time != _initialTime;

  String? _validateTitle(String? value) {
    final title = (value ?? '').trim();
    if (title.length < 3) return 'At least 3 characters';
    if (title.length > 60) return 'At most 60 characters';
    return null;
  }

  String? _validateVenue(String? value) {
    final venue = (value ?? '').trim();
    if (venue.isEmpty) {
      return _online ? 'Link is required' : 'Venue is required';
    }
    if (_online && !venue.contains('://')) {
      return 'A link looks like https://…';
    }
    return null;
  }

  String? _validateLimit(String? value) {
    final limit = int.tryParse((value ?? '').trim());
    if (limit == null) return 'Enter a whole number';
    if (limit < 1 || limit > 500) return 'From 1 to 500';
    if (limit < _start.count) {
      return '${_start.count} already joined — cannot be lower';
    }
    return null;
  }

  String? _validateType(WorkoutType? value) =>
      value == null ? 'Choose a type' : null;

  String? _validateDate(String? _) => _date == null ? 'Pick a date' : null;

  String? _validateTime(String? _) {
    final startsAt = _startsAt;
    if (_time == null) return 'Pick a time';
    if (_isNew && startsAt != null && !startsAt.isAfter(DateTime.now())) {
      return 'Must be in the future';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final initial = _date ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(today) ? initial : today,
      lastDate: DateTime(today.year + 2),
    );
    if (picked == null || !mounted) return;
    setState(() => _setDate(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 18, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() => _setTime(picked));
  }

  Workout _result() {
    final notes = _notes.text.trim();
    return _start.copyWith(
      id: _isNew ? DateTime.now().microsecondsSinceEpoch.toString() : null,
      title: _title.text.trim(),
      type: _type,
      startsAt: _startsAt,
      venue: _venue.text.trim(),
      maxParticipants: int.parse(_limit.text.trim()),
      online: _online,
      notes: notes,
      clearNotes: notes.isEmpty,
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    Navigator.pop(context, _result());
  }

  Future<void> _onPopBlocked(bool didPop, Workout? result) async {
    if (didPop) return;
    final discard = await confirm(
      context,
      title: 'Discard changes?',
      message: 'Your edits to this workout will be lost.',
      action: 'Discard',
      cancel: 'Keep editing',
    );
    if (!discard || !mounted) return;
    Navigator.pop(context);
  }

  void _unfocus(PointerDownEvent _) =>
      FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    return PopScope<Workout>(
      canPop: _saving || !_dirty,
      onPopInvokedWithResult: _onPopBlocked,
      child: Scaffold(
        appBar: AppBar(title: Text(_isNew ? 'New workout' : 'Edit workout')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: () => setState(() {}),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  focusNode: _titleFocus,
                  validator: _validateTitle,
                  maxLength: 60,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  onFieldSubmitted: (_) => _venueFocus.requestFocus(),
                  onTapOutside: _unfocus,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<WorkoutType>(
                  initialValue: _type,
                  validator: _validateType,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final type in WorkoutType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            Icon(type.icon),
                            const SizedBox(width: 12),
                            Text(type.label),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _type = value),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dateText,
                        readOnly: true,
                        validator: _validateDate,
                        onTap: _pickDate,
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          suffixIcon: Icon(Icons.calendar_today),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _timeText,
                        readOnly: true,
                        validator: _validateTime,
                        onTap: _pickTime,
                        decoration: const InputDecoration(
                          labelText: 'Time',
                          suffixIcon: Icon(Icons.schedule),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Online workout'),
                  subtitle: const Text('The venue becomes a meeting link'),
                  value: _online,
                  onChanged: (value) => setState(() => _online = value),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _venue,
                  focusNode: _venueFocus,
                  validator: _validateVenue,
                  keyboardType: _online
                      ? TextInputType.url
                      : TextInputType.streetAddress,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _limitFocus.requestFocus(),
                  onTapOutside: _unfocus,
                  decoration: InputDecoration(
                    labelText: _online ? 'Meeting link' : 'Venue',
                    hintText: _online ? 'https://…' : 'Gym, park, address',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _limit,
                  focusNode: _limitFocus,
                  validator: _validateLimit,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _notesFocus.requestFocus(),
                  onTapOutside: _unfocus,
                  decoration: const InputDecoration(
                    labelText: 'Max participants',
                    helperText: '1 to 500',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notes,
                  focusNode: _notesFocus,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 3,
                  minLines: 1,
                  onTapOutside: _unfocus,
                  validator: (_) => null,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
