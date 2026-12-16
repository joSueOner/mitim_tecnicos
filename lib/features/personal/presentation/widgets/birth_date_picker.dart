import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';

/// Selector de fecha de nacimiento (mismo layout que MitimDatePicker V2).
class BirthDatePicker extends StatefulWidget {
  const BirthDatePicker({
    super.key,
    required this.enabled,
    required this.onChanged,
    this.initialDate,
    this.minimumDate,
  });

  final bool enabled;
  final DateTime? initialDate;
  final DateTime? minimumDate;
  final ValueChanged<DateTime> onChanged;

  @override
  State<BirthDatePicker> createState() => _BirthDatePickerState();
}

class _BirthDatePickerState extends State<BirthDatePicker> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate ?? DateTime(2000, 1, 1);
  }

  @override
  void didUpdateWidget(covariant BirthDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != null &&
        widget.initialDate != oldWidget.initialDate) {
      _selected = widget.initialDate!;
    }
  }

  Future<void> _openPicker() async {
    if (!widget.enabled) return;

    var temp = _selected;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (context) {
        return Container(
          height: 216,
          padding: const EdgeInsets.only(top: 6),
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          color: CupertinoColors.systemBackground.resolveFrom(context),
          child: SafeArea(
            top: false,
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.date,
              initialDateTime: temp,
              minimumDate: widget.minimumDate ?? DateTime(1900, 1, 1),
              maximumDate: DateTime.now(),
              use24hFormat: false,
              onDateTimeChanged: (value) {
                temp = value;
                setState(() => _selected = value);
                widget.onChanged(value);
              },
            ),
          ),
        );
      },
    );
  }

  String get _monthLabel {
    try {
      return DateFormat('MMMM', 'es').format(_selected).toUpperCase();
    } catch (_) {
      return DateFormat('MMMM').format(_selected).toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _openPicker,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Icon(
              Icons.access_time,
              size: 18,
              color: widget.enabled ? AppColors.primary : AppColors.textMuted,
            ),
            Text(
              _monthLabel,
              style: TextStyle(
                fontFamily: 'DMSans',
                fontSize: 13,
                color: widget.enabled
                    ? AppColors.textDark
                    : AppColors.textMuted,
              ),
            ),
            Container(
              height: 42,
              width: 1,
              color: const Color(0xFFBDBDBD),
            ),
            Text(
              '${_selected.day}',
              style: TextStyle(
                fontFamily: 'DMSans',
                fontSize: 13,
                color: widget.enabled
                    ? AppColors.textDark
                    : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
