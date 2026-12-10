/// Where a trip is in its life. Stored on the server as its [name].
enum TripStatus {
  planned('Planned'),
  booked('Booked'),
  completed('Completed');

  const TripStatus(this.label);

  final String label;

  static TripStatus fromName(String value) => TripStatus.values.firstWhere(
    (status) => status.name == value,
    orElse: () => throw FormatException('field "status" unknown value $value'),
  );
}
