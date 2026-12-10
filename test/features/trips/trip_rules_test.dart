import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip_rules.dart';

void main() {
  group('budget', () {
    test('a positive number is accepted, with spaces or decimals', () {
      expect(TripRules.budgetError('2500'), isNull);
      expect(TripRules.budgetError(' 99.5 '), isNull);
    });

    test('zero and negative budgets are rejected', () {
      expect(TripRules.budgetError('0'), 'The budget must be more than 0');
      expect(TripRules.budgetError('-10'), 'The budget must be more than 0');
    });

    test('empty or non-numeric text asks for a number', () {
      expect(TripRules.budgetError(''), 'Enter a number');
      expect(TripRules.budgetError(null), 'Enter a number');
      expect(TripRules.budgetError('abc'), 'Enter a number');
    });
  });

  group('dates', () {
    final start = DateTime(2027, 4, 1);

    test('the end may not be before the start', () {
      expect(
        TripRules.datesError(start, DateTime(2027, 3, 31)),
        'The end date must not be before the start date',
      );
    });

    test('a one-day trip and a later end are accepted', () {
      expect(TripRules.datesError(start, start), isNull);
      expect(TripRules.datesError(start, DateTime(2027, 4, 10)), isNull);
    });
  });
}
