/// Form rules for a trip, kept out of the widget so each one has a test (R36).
abstract final class TripRules {
  /// `null` when [text] is a budget above 0, otherwise the message to show.
  static String? budgetError(String? text) {
    final budget = double.tryParse(text?.trim() ?? '');
    if (budget == null) return 'Enter a number';
    if (budget <= 0) return 'The budget must be more than 0';
    return null;
  }

  /// `null` when [end] is on or after [start]; a one-day trip is allowed.
  static String? datesError(DateTime start, DateTime end) => end.isBefore(start)
      ? 'The end date must not be before the start date'
      : null;
}
