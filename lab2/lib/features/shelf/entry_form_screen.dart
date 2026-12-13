import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/error_view.dart';
import 'date_form_field.dart';
import 'entry_form_args.dart';
import 'entry_validators.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';

/// Create and edit, one screen. Returns the SAVED entry (the server's
/// copy) through pop; the caller checks null and mounted.
class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, required this.args});

  final EntryFormArgs args;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _form = GlobalKey<FormState>();
  final _pagesReadKey = GlobalKey<FormFieldState<String>>();
  late final ShelfEntry _initial = widget.args.entry;

  late final _title = TextEditingController(text: _initial.title);
  late final _author = TextEditingController(text: _initial.author ?? '');
  late final _total = TextEditingController(
    text: _initial.totalPages == 0 ? '' : '${_initial.totalPages}',
  );
  late final _read = TextEditingController(text: '${_initial.pagesRead}');
  late final _review = TextEditingController(text: _initial.review);
  late ReadingStatus _status = _initial.status;
  late int? _rating = _initial.rating;
  late DateTime _startedOn = _initial.startedOn;

  /// A clean form leaves without asking; a dirty one asks.
  bool _dirty = false;

  @override
  void dispose() {
    for (final c in [_title, _author, _total, _read, _review]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed() {
    if (!_dirty) setState(() => _dirty = true);
  }

  ShelfEntry _draft() {
    final author = _author.text.trim();
    return ShelfEntry(
      id: _initial.id,
      bookId: _initial.bookId,
      coverId: _initial.coverId,
      title: _title.text.trim(),
      author: author.isEmpty ? null : author,
      status: _status,
      totalPages: int.parse(_total.text.trim()),
      pagesRead: int.parse(_read.text.trim()),
      rating: _rating,
      review: _review.text.trim(),
      startedOn: _startedOn,
    );
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final shelf = context.read<ShelfModel>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await shelf.save(_draft());
      if (saved == null || !mounted) return;
      // Navigator.pop is not blocked by PopScope: Save never asks.
      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ErrorView.describe(e).text)),
      );
    }
  }

  Future<void> _maybeLeave(bool didPop, Object? result) async {
    if (didPop) return;
    final leave = await confirm(
      context,
      title: 'Discard your changes?',
      yes: 'Discard',
    );
    if (leave && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select<ShelfModel, bool>((m) => m.saving);
    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: _maybeLeave,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.args.isNew ? 'Add to shelf' : 'Edit entry'),
        ),
        body: Form(
          key: _form,
          onChanged: _changed,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ..._textFields(),
              const SizedBox(height: 12),
              _StatusField(value: _status, onChanged: (s) => _status = s),
              const SizedBox(height: 12),
              _RatingField(value: _rating, onChanged: (r) => _rating = r),
              const SizedBox(height: 12),
              DateFormField(
                label: 'Started on',
                value: _startedOn,
                validator: (d) => EntryValidators.startedOn(
                  d,
                  DateUtils.dateOnly(DateTime.now()),
                ),
                onChanged: (d) => setState(() {
                  _startedOn = d;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: 12),
              _field(_review, 'Review', EntryValidators.review, lines: 4),
              const SizedBox(height: 24),
              BusyButton(busy: saving, onPressed: _save, label: 'Save'),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _textFields() => [
    _field(_title, 'Title', EntryValidators.title),
    const SizedBox(height: 12),
    _field(_author, 'Author (optional)', null),
    const SizedBox(height: 12),
    _field(
      _total,
      'Total pages',
      EntryValidators.totalPages,
      number: true,
      // the other field's rule depends on this one
      onChanged: (_) => _pagesReadKey.currentState?.validate(),
    ),
    const SizedBox(height: 12),
    _field(
      _read,
      'Pages read',
      (v) => EntryValidators.pagesRead(v, _total.text),
      number: true,
      key: _pagesReadKey,
    ),
  ];

  Widget _field(
    TextEditingController c,
    String label,
    FormFieldValidator<String>? validator, {
    bool number = false,
    int lines = 1,
    Key? key,
    ValueChanged<String>? onChanged,
  }) => TextFormField(
    key: key,
    controller: c,
    validator: validator,
    onChanged: onChanged,
    maxLines: lines,
    keyboardType: number
        ? TextInputType.number
        : (lines > 1 ? TextInputType.multiline : TextInputType.text),
    textInputAction: lines > 1 ? TextInputAction.newline : TextInputAction.next,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
  );
}

class _StatusField extends StatelessWidget {
  const _StatusField({required this.value, required this.onChanged});

  final ReadingStatus value;
  final ValueChanged<ReadingStatus> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<ReadingStatus>(
    initialValue: value,
    decoration: const InputDecoration(
      labelText: 'Status',
      border: OutlineInputBorder(),
    ),
    items: [
      for (final s in ReadingStatus.values)
        DropdownMenuItem(value: s, child: Text(s.label)),
    ],
    onChanged: (s) {
      if (s != null) onChanged(s);
    },
  );
}

class _RatingField extends StatelessWidget {
  const _RatingField({required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<int?>(
    initialValue: value,
    decoration: const InputDecoration(
      labelText: 'Rating',
      border: OutlineInputBorder(),
    ),
    items: [
      const DropdownMenuItem(value: null, child: Text('Not rated')),
      for (var i = 1; i <= 5; i++)
        DropdownMenuItem(value: i, child: Text('★' * i)),
    ],
    onChanged: onChanged,
  );
}
