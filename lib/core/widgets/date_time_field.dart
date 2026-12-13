import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../time/amsterdam.dart';

/// What the admin typed: a full instant, nothing, or something incomplete.
class DateTimeInput {
  const DateTimeInput(this.value, {required this.isEmpty});

  const DateTimeInput.empty() : value = null, isEmpty = true;

  DateTimeInput.of(DateTime? v) : value = v, isEmpty = v == null;

  /// UTC instant, or null when empty/incomplete.
  final DateTime? value;
  final bool isEmpty;

  bool get isIncomplete => !isEmpty && value == null;
}

/// Date (picker) + time (typed HH:MM) in Amsterdam time.
///
/// Starts empty when [initial] is null: there is deliberately no suggested
/// value, so a forgotten clock-out must be filled in by hand.
class DateTimeField extends StatefulWidget {
  const DateTimeField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initial,
    this.pickerStartDate,
    this.chooseDateLabel = '—',
  });

  final String label;
  final DateTime? initial;

  /// Where the date picker opens when no date is set yet.
  final DateTime? pickerStartDate;
  final String chooseDateLabel;
  final ValueChanged<DateTimeInput> onChanged;

  static final _timePattern = RegExp(r'^([01]?\d|2[0-3]):?([0-5]\d)$');

  @override
  State<DateTimeField> createState() => _DateTimeFieldState();
}

class _DateTimeFieldState extends State<DateTimeField> {
  DateTime? _date; // local, date-only
  late final TextEditingController _time;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      final local = Amsterdam.toLocal(initial);
      _date = DateTime(local.year, local.month, local.day);
      _time = TextEditingController(
        text:
            '${local.hour.toString().padLeft(2, '0')}:'
            '${local.minute.toString().padLeft(2, '0')}',
      );
    } else {
      _time = TextEditingController();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  void _emit() {
    final text = _time.text.trim();
    final date = _date;
    if (date == null && text.isEmpty) {
      widget.onChanged(const DateTimeInput.empty());
      return;
    }
    final m = DateTimeField._timePattern.firstMatch(text);
    if (date == null || m == null) {
      widget.onChanged(const DateTimeInput(null, isEmpty: false));
      return;
    }
    widget.onChanged(
      DateTimeInput(
        Amsterdam.fromLocal(
          date.year,
          date.month,
          date.day,
          int.parse(m.group(1)!),
          int.parse(m.group(2)!),
        ),
        isEmpty: false,
      ),
    );
  }

  Future<void> _pickDate() async {
    final start = widget.pickerStartDate;
    final fallback = start == null ? DateTime.now() : Amsterdam.dayOf(start);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? fallback,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _date = picked);
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final date = _date;
    final locale = MaterialLocalizations.of(context);
    return Row(
      children: [
        SizedBox(width: 140, child: Text(widget.label)),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size(190, 56)),
          icon: const Icon(Icons.calendar_today, size: 20),
          label: Text(
            date == null
                ? widget.chooseDateLabel
                : locale.formatMediumDate(date),
          ),
          onPressed: _pickDate,
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 110,
          child: TextField(
            controller: _time,
            keyboardType: TextInputType.datetime,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9:]')),
              LengthLimitingTextInputFormatter(5),
            ],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20),
            decoration: const InputDecoration(
              hintText: 'HH:MM',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => _emit(),
          ),
        ),
      ],
    );
  }
}
