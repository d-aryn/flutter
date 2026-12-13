import 'package:flutter/material.dart';

/// A readOnly text field that opens showDatePicker — the keyboard never
/// appears, and the value is always a real date.
class DateFormField extends StatefulWidget {
  const DateFormField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String? Function(DateTime?)? validator;

  @override
  State<DateFormField> createState() => _DateFormFieldState();
}

class _DateFormFieldState extends State<DateFormField> {
  final _text = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _text.text = _format(widget.value);
  }

  @override
  void didUpdateWidget(DateFormField old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _text.text = _format(widget.value);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String _format(DateTime d) =>
      MaterialLocalizations.of(context).formatMediumDate(d);

  Future<void> _pick() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.value.isAfter(now) ? now : widget.value,
      firstDate: DateTime(1950),
      lastDate: now,
    );
    if (picked != null) widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: _text,
    readOnly: true,
    onTap: _pick,
    validator: (_) => widget.validator?.call(widget.value),
    decoration: InputDecoration(
      labelText: widget.label,
      border: const OutlineInputBorder(),
      suffixIcon: const Icon(Icons.calendar_today),
    ),
  );
}
