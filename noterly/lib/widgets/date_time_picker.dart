import 'package:flutter/material.dart';
import 'package:noterly/extensions/date_time_extensions.dart';
import 'package:noterly/l10n/localisations_util.dart';
import 'package:noterly/theme/app_theme.dart';
import 'package:noterly/widgets/expressive.dart';

Future<DateTime?> showDateTimePicker({
  required BuildContext context,
  required DateTime initialDateTime,
  required DateTime firstDate,
  required DateTime lastDate,
}) async {
  firstDate = DateUtils.dateOnly(firstDate);
  lastDate = DateUtils.dateOnly(lastDate);
  assert(
    !lastDate.isBefore(firstDate),
    'lastDate $lastDate must be on or after firstDate $firstDate.',
  );
  assert(
    !initialDateTime.isBefore(firstDate),
    'initialDateTime $initialDateTime must be on or after firstDate $firstDate.',
  );
  assert(
    !initialDateTime.isAfter(lastDate),
    'initialDateTime $initialDateTime must be on or before lastDate $lastDate.',
  );

  var dialog = DateTimePicker(
    initialDate: initialDateTime,
    firstDate: firstDate,
    lastDate: lastDate,
  );

  return showDialog<DateTime>(
    context: context,
    builder: (context) => dialog,
  );
}

class DateTimePicker extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  const DateTimePicker({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    super.key,
  });

  @override
  State<DateTimePicker> createState() => _DateTimePickerState();
}

class _DateTimePickerState extends State<DateTimePicker> {
  // The date and the time are kept apart, so changing one never changes the other
  late DateTime _date;
  late TimeOfDay _time;

  DateTime get _dateTime => DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);

  /// A time already passed today can be picked (and kept when the date changes), but not confirmed.
  bool get _isPast => _dateTime.isBefore(DateTime.now());

  @override
  void initState() {
    super.initState();

    _setDateTime(widget.initialDate);
  }

  void _setDateTime(DateTime dateTime) {
    _date = DateUtils.dateOnly(dateTime);
    _time = TimeOfDay.fromDateTime(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExpressiveDialogHeader(
            icon: Icons.event,
            title: Strings.of(context).dialog_picker_dateTime_title,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Text(Strings.of(context).dialog_picker_dateTime_header_date, style: _getSectionStyle()),
          ),
          _getDatePicker(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Text(Strings.of(context).dialog_picker_dateTime_header_time, style: _getSectionStyle()),
          ),
          _getTimePicker(),
          if (_isPast)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
              child: Text(
                Strings.of(context).dialog_picker_dateTime_pastTime,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ExpressiveDialogActions(
            children: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(Strings.of(context).general_cancel),
              ),
              FilledButton(
                onPressed: _isPast ? null : () => Navigator.of(context).pop(_dateTime),
                child: Text(Strings.of(context).general_ok),
              ),
            ],
          ),
        ],
      ),
    );
  }

  TextStyle _getSectionStyle() => Theme.of(context).textTheme.titleSmall!.copyWith(color: Theme.of(context).colorScheme.primary);

  /// The date or time between the step buttons, animated when it changes.
  Widget _getValue(String text) => Expanded(
        child: AnimatedSwitcher(
          duration: AppTheme.motionFast,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: Tween(begin: 0.9, end: 1.0).animate(animation), child: child),
          ),
          child: Text(
            text,
            key: ValueKey(text),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      );

  Widget _getDatePicker() => Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 16),
              IconButton.filledTonal(
                onPressed: () {
                  var newDate = DateUtils.addDaysToDate(_date, -1);
                  if (newDate.isBefore(widget.firstDate)) return;
                  setState(() => _date = newDate);
                },
                icon: const Icon(Icons.chevron_left),
              ),
              _getValue(_dateTime.toDateOnlyString()),
              IconButton.filledTonal(
                onPressed: () {
                  var newDate = DateUtils.addDaysToDate(_date, 1);
                  if (newDate.isAfter(widget.lastDate)) return;
                  setState(() => _date = newDate);
                },
                icon: const Icon(Icons.chevron_right),
              ),
              const SizedBox(width: 16),
            ],
          ),
          TextButton.icon(
            onPressed: () {
              showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
              ).then((value) {
                // The date picker returns midnight: keep the time that was already chosen
                if (value != null) setState(() => _date = DateUtils.dateOnly(value));
              });
            },
            icon: const Icon(Icons.calendar_month),
            label: Text(Strings.of(context).dialog_picker_dateTime_button_selectDate),
          ),
        ],
      );

  Widget _getTimePicker() => Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 16),
              IconButton.filledTonal(
                onPressed: () {
                  var newDateTime = _dateTime.subtract(const Duration(hours: 1));
                  if (!newDateTime.isAfter(widget.firstDate)) return;
                  if (newDateTime.isBefore(DateTime.now())) newDateTime = DateTime.now();
                  setState(() => _setDateTime(newDateTime));
                },
                icon: const Icon(Icons.remove),
              ),
              _getValue(_dateTime.toTimeOnlyString()),
              IconButton.filledTonal(
                onPressed: () {
                  var newDateTime = _dateTime.add(const Duration(hours: 1));
                  if (!newDateTime.isBefore(widget.lastDate)) return;
                  setState(() => _setDateTime(newDateTime));
                },
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: 16),
            ],
          ),
          TextButton.icon(
            onPressed: () {
              showTimePicker(
                context: context,
                initialTime: _time,
                initialEntryMode: TimePickerEntryMode.input, // Type the time with the number keypad
              ).then((value) {
                // Kept even if it has already passed today: the date may be changed next
                if (value != null) setState(() => _time = value);
              });
            },
            icon: const Icon(Icons.timer),
            label: Text(Strings.of(context).dialog_picker_dateTime_button_selectTime),
          ),
        ],
      );
}
