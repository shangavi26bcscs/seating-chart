import 'seat.dart';

/// Represents a classroom seating chart arrangement.
class Classroom {
  const Classroom({
    required this.id,
    required this.name,
    required this.rows,
    required this.columns,
    required this.seats,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Unique identifier for local storage lookup and updates.
  final String id;

  /// Display name of the classroom (e.g., `Room 204 - Physics`).
  final String name;

  /// Number of seat rows in the classroom.
  final int rows;

  /// Number of seat columns in the classroom.
  final int columns;

  /// Ordered list of seats generated row-by-row from seat 1 to `rows * columns`.
  final List<Seat> seats;

  /// Timestamp when the classroom was first created.
  final DateTime createdAt;

  /// Timestamp when the arrangement was last saved or updated.
  final DateTime updatedAt;

  static int _idCounter = 0;

  /// Generates a lightweight unique ID without requiring external packages.
  static String generateId() {
    _idCounter += 1;
    return '${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  /// Creates a new classroom and automatically generates all seats.
  factory Classroom.generate({
    required String name,
    required int rows,
    required int columns,
    String? id,
  }) {
    final now = DateTime.now();
    final generatedSeats = <Seat>[];
    var seatNumber = 1;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        generatedSeats.add(
          Seat(seatNumber: seatNumber, row: r, column: c),
        );
        seatNumber += 1;
      }
    }
    return Classroom(
      id: id ?? generateId(),
      name: name.trim(),
      rows: rows,
      columns: columns,
      seats: generatedSeats,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Total number of seats in the classroom.
  int get totalSeats => seats.length;

  /// Number of seats currently assigned to a student.
  int get occupiedCount => seats.where((s) => s.isOccupied).length;

  /// Number of seats currently empty.
  int get emptyCount => totalSeats - occupiedCount;

  /// Occupancy ratio between `0.0` and `1.0`.
  double get occupancyRate => totalSeats == 0 ? 0.0 : occupiedCount / totalSeats;

  /// Returns a new [Classroom] with updated fields.
  Classroom copyWith({
    String? id,
    String? name,
    int? rows,
    int? columns,
    List<Seat>? seats,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Classroom(
      id: id ?? this.id,
      name: name ?? this.name,
      rows: rows ?? this.rows,
      columns: columns ?? this.columns,
      seats: seats ?? List<Seat>.from(this.seats),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Returns a copy of this classroom with the specified seat's student updated.
  Classroom withSeatStudent(int seatNumber, String? studentName) {
    final updatedSeats = seats.map((seat) {
      if (seat.seatNumber != seatNumber) return seat;
      final trimmed = studentName?.trim();
      if (trimmed == null || trimmed.isEmpty) {
        return seat.copyWith(clearStudent: true);
      }
      return seat.copyWith(studentName: trimmed);
    }).toList();
    return copyWith(seats: updatedSeats);
  }

  /// Returns a copy of this classroom with all given seat numbers cleared.
  Classroom withClearedSeats(Set<int> seatNumbers) {
    final updatedSeats = seats.map((seat) {
      if (!seatNumbers.contains(seat.seatNumber)) return seat;
      return seat.copyWith(clearStudent: true);
    }).toList();
    return copyWith(seats: updatedSeats);
  }

  /// Finds a seat by its 0-based row and column coordinates.
  Seat seatAt(int row, int column) {
    final index = row * columns + column;
    return seats[index];
  }

  /// Serializes this classroom arrangement to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rows': rows,
      'columns': columns,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'seats': seats.map((seat) => seat.toJson()).toList(),
    };
  }

  /// Deserializes a classroom arrangement from a JSON-compatible map.
  factory Classroom.fromJson(Map<String, dynamic> json) {
    final rows = (json['rows'] as num).toInt();
    final columns = (json['columns'] as num).toInt();
    final rawSeats = (json['seats'] as List<dynamic>? ?? <dynamic>[]);
    final seats = rawSeats
        .map((item) => Seat.fromJson(item as Map<String, dynamic>))
        .toList();

    return Classroom(
      id: json['id'] as String,
      name: (json['name'] as String).trim(),
      rows: rows,
      columns: columns,
      seats: seats,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
