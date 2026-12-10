import '../../core/api/json_read.dart';
import 'trip_status.dart';

/// One trip of the user, stored on MockAPI.
class Trip {
  const Trip({
    this.id,
    required this.countryCode,
    required this.countryName,
    required this.flag,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.rating,
    required this.status,
    this.notes,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: json.readOrNull<String>('id'),
    countryCode: json.read<String>('countryCode'),
    countryName: json.read<String>('countryName'),
    flag: json.readOrNull<String>('flag') ?? '',
    startDate: _date(json.read<String>('startDate'), 'startDate'),
    endDate: _date(json.read<String>('endDate'), 'endDate'),
    budget: json.read<num>('budget').toDouble(),
    rating: json.read<num>('rating').toInt(),
    status: TripStatus.fromName(json.read<String>('status')),
    notes: json.readOrNull<String>('notes'),
  );

  /// Null until the server assigns one on create.
  final String? id;
  final String countryCode;
  final String countryName;
  final String flag;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;

  /// 0 = not rated, 1..5 stars.
  final int rating;
  final TripStatus status;
  final String? notes;

  /// Number of calendar days, both ends included (R16).
  int get durationDays => _day(endDate).difference(_day(startDate)).inDays + 1;

  /// Days from [today] until the start; negative when it has started.
  int daysUntilStart(DateTime today) =>
      _day(startDate).difference(_day(today)).inDays;

  Map<String, dynamic> toJson() => {
    'id': ?id,
    'countryCode': countryCode,
    'countryName': countryName,
    'flag': flag,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'rating': rating,
    'status': status.name,
    'notes': ?notes,
  };

  Trip copyWith({
    String? id,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    int? rating,
    TripStatus? status,
    String? notes,
  }) => Trip(
    id: id ?? this.id,
    countryCode: countryCode,
    countryName: countryName,
    flag: flag,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: budget ?? this.budget,
    rating: rating ?? this.rating,
    status: status ?? this.status,
    notes: notes ?? this.notes,
  );

  static DateTime _date(String value, String field) =>
      DateTime.tryParse(value) ??
      (throw FormatException('field "$field" is not a date: $value'));

  static DateTime _day(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
