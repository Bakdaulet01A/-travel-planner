import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/date_label.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/error_view.dart';
import 'trip.dart';
import 'trip_status.dart';
import 'trips_model.dart';
import 'widgets/rating_input.dart';

/// Create and edit in one screen. Pops with the saved [Trip] (R25).
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, required this.trip});

  /// A draft without id creates; a trip with id edits.
  final Trip trip;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _start = TextEditingController(
    text: widget.trip.startDate.dayMonthYear,
  );
  late final _end = TextEditingController(
    text: widget.trip.endDate.dayMonthYear,
  );
  late final _budget = TextEditingController(
    text: widget.trip.budget.toStringAsFixed(0),
  );
  late final _notes = TextEditingController(text: widget.trip.notes ?? '');
  late DateTime _startDate = widget.trip.startDate;
  late DateTime _endDate = widget.trip.endDate;
  late TripStatus _status = widget.trip.status;
  late int _rating = widget.trip.rating;
  bool _dirty = false;

  bool get _isNew => widget.trip.id == null;

  @override
  void dispose() {
    for (final c in [_start, _end, _budget, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDate({required bool start}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: start ? _startDate : _endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _startDate = picked;
        _start.text = picked.dayMonthYear;
      } else {
        _endDate = picked;
        _end.text = picked.dayMonthYear;
      }
      _dirty = true;
    });
    _formKey.currentState?.validate();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final trip = widget.trip.copyWith(
      startDate: _startDate,
      endDate: _endDate,
      budget: double.parse(_budget.text.trim()),
      rating: _rating,
      status: _status,
      notes: _notes.text.trim(),
    );
    try {
      final saved = await context.read<TripsModel>().save(trip);
      if (saved == null || !mounted) return;
      setState(() => _dirty = false);
      Navigator.pop(context, saved);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ErrorView.messageFor(error))));
    }
  }

  /// Only a dirty form asks; Save pops after clearing [_dirty].
  Future<void> _onPop(bool didPop, Object? result) async {
    if (didPop) return;
    final leave = await ConfirmDialog.show(
      context,
      title: 'Discard changes?',
      message: 'Your changes to this trip will be lost.',
      confirmLabel: 'Discard',
    );
    if (leave && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<TripsModel>().saving;
    return PopScope<Trip>(
      canPop: !_dirty,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        appBar: AppBar(title: Text(_isNew ? 'New trip' : 'Edit trip')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _countryCard(),
              const SizedBox(height: 16),
              _dateField(_start, 'Start date', start: true),
              const SizedBox(height: 12),
              _dateField(_end, 'End date', start: false),
              const SizedBox(height: 12),
              _budgetField(),
              const SizedBox(height: 12),
              _statusField(),
              const SizedBox(height: 4),
              RatingInput(
                value: _rating,
                onChanged: (value) => setState(() {
                  _rating = value;
                  _dirty = true;
                }),
              ),
              _notesField(),
              const SizedBox(height: 24),
              BusyButton(
                label: _isNew ? 'Create trip' : 'Save changes',
                busy: saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countryCard() => Card(
    child: ListTile(
      leading: Text(widget.trip.flag, style: const TextStyle(fontSize: 32)),
      title: Text(widget.trip.countryName),
      subtitle: Text(widget.trip.countryCode),
    ),
  );

  Widget _dateField(
    TextEditingController controller,
    String label, {
    required bool start,
  }) => TextFormField(
    controller: controller,
    readOnly: true,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.event_rounded),
    ),
    onTap: () => _pickDate(start: start),
    validator: (_) => !start && _endDate.isBefore(_startDate)
        ? 'The end date must not be before the start date'
        : null,
  );

  Widget _budgetField() => TextFormField(
    controller: _budget,
    decoration: const InputDecoration(
      labelText: 'Budget, USD',
      prefixIcon: Icon(Icons.payments_outlined),
    ),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    textInputAction: TextInputAction.next,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    validator: (value) {
      final budget = double.tryParse(value?.trim() ?? '');
      if (budget == null) return 'Enter a number';
      if (budget <= 0) return 'The budget must be more than 0';
      return null;
    },
  );

  Widget _statusField() => DropdownButtonFormField<TripStatus>(
    initialValue: _status,
    decoration: const InputDecoration(
      labelText: 'Status',
      prefixIcon: Icon(Icons.flag_outlined),
    ),
    items: [
      for (final status in TripStatus.values)
        DropdownMenuItem(value: status, child: Text(status.label)),
    ],
    onChanged: (value) {
      if (value != null) setState(() => _status = value);
    },
  );

  Widget _notesField() => TextFormField(
    controller: _notes,
    decoration: const InputDecoration(
      labelText: 'Notes',
      alignLabelWithHint: true,
      prefixIcon: Icon(Icons.notes_rounded),
    ),
    minLines: 3,
    maxLines: 5,
    maxLength: 300,
    textInputAction: TextInputAction.done,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
  );
}
