/// Represents an individual seat inside a classroom seating grid.
class Seat {
  const Seat({
    required this.seatNumber,
    required this.row,
    required this.column,
    this.studentName,
  });

  /// 1-based sequential seat number displayed inside the grid.
  final int seatNumber;

  /// 0-based row index inside the classroom grid.
  final int row;

  /// 0-based column index inside the classroom grid.
  final int column;

  /// Assigned student name, or `null` when the seat is empty.
  final String? studentName;

  /// Whether a student is currently assigned to this seat.
  bool get isOccupied => studentName != null && studentName!.trim().isNotEmpty;

  /// Short row-and-column label such as `R1C2`.
  String get gridCode => 'R${row + 1}C${column + 1}';

  /// Creates a copy of this seat with updated fields.
  Seat copyWith({
    int? seatNumber,
    int? row,
    int? column,
    String? studentName,
    bool clearStudent = false,
  }) {
    final normalizedName = clearStudent
        ? null
        : (studentName != null ? studentName.trim() : this.studentName);
    return Seat(
      seatNumber: seatNumber ?? this.seatNumber,
      row: row ?? this.row,
      column: column ?? this.column,
      studentName: (normalizedName == null || normalizedName.isEmpty)
          ? null
          : normalizedName,
    );
  }

  /// Serializes this seat to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'seatNumber': seatNumber,
      'row': row,
      'column': column,
      'studentName': isOccupied ? studentName!.trim() : null,
    };
  }

  /// Deserializes a seat from a JSON-compatible map.
  factory Seat.fromJson(Map<String, dynamic> json) {
    final rawName = json['studentName'] as String?;
    final trimmedName = rawName?.trim();
    return Seat(
      seatNumber: (json['seatNumber'] as num).toInt(),
      row: (json['row'] as num).toInt(),
      column: (json['column'] as num).toInt(),
      studentName: (trimmedName == null || trimmedName.isEmpty)
          ? null
          : trimmedName,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Seat &&
        other.seatNumber == seatNumber &&
        other.row == row &&
        other.column == column &&
        other.studentName == studentName;
  }

  @override
  int get hashCode => Object.hash(seatNumber, row, column, studentName);
}
