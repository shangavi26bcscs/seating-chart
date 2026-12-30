import 'package:class_seat/models/classroom.dart';
import 'package:class_seat/services/storage_service.dart';
import 'package:class_seat/utils/date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryBackend implements LocalStoreBackend {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String data) async {
    value = data;
  }
}

void main() {
  group('Classroom & Seat models', () {
    test('generate creates rows * columns numbered seats', () {
      final room = Classroom.generate(
        name: 'Room 101',
        rows: 3,
        columns: 4,
      );

      expect(room.name, 'Room 101');
      expect(room.totalSeats, 12);
      expect(room.occupiedCount, 0);
      expect(room.emptyCount, 12);
      expect(room.seats.first.seatNumber, 1);
      expect(room.seats.last.seatNumber, 12);
      expect(room.seatAt(1, 2).seatNumber, 7);
    });

    test('assign, edit, and clear student names update counts properly', () {
      var room = Classroom.generate(name: 'Lab A', rows: 2, columns: 2);

      room = room.withSeatStudent(1, 'Aarav Patel');
      room = room.withSeatStudent(3, 'Priya Nair');
      expect(room.occupiedCount, 2);
      expect(room.emptyCount, 2);
      expect(room.seats[0].studentName, 'Aarav Patel');

      room = room.withSeatStudent(1, 'Aarav P.');
      expect(room.seats[0].studentName, 'Aarav P.');
      expect(room.occupiedCount, 2);

      room = room.withClearedSeats({1, 3});
      expect(room.occupiedCount, 0);
      expect(room.emptyCount, 4);
    });

    test('JSON serialization round-trips cleanly', () {
      final room = Classroom.generate(
        name: 'Seminar Hall',
        rows: 2,
        columns: 3,
      ).withSeatStudent(2, 'Maya Lin');

      final restored = Classroom.fromJson(room.toJson());
      expect(restored.id, room.id);
      expect(restored.name, 'Seminar Hall');
      expect(restored.rows, 2);
      expect(restored.columns, 3);
      expect(restored.occupiedCount, 1);
      expect(restored.seatAt(0, 1).studentName, 'Maya Lin');
    });
  });

  group('StorageService', () {
    test('saves, updates, lists, and deletes classrooms offline', () async {
      final storage = StorageService(backend: _InMemoryBackend());

      final initial = await storage.loadClassrooms();
      expect(initial, isEmpty);

      final room = Classroom.generate(name: 'Math 201', rows: 2, columns: 2)
          .withSeatStudent(1, 'Rohan');
      final saved = await storage.saveClassroom(room);
      expect(await storage.exists(saved.id), isTrue);

      final loadedAfterSave = await storage.loadClassrooms();
      expect(loadedAfterSave.length, 1);
      expect(loadedAfterSave.first.occupiedCount, 1);

      final updatedRoom = saved.withSeatStudent(2, 'Ananya');
      await storage.saveClassroom(updatedRoom);
      final loadedAfterUpdate = await storage.loadClassrooms();
      expect(loadedAfterUpdate.length, 1);
      expect(loadedAfterUpdate.first.occupiedCount, 2);

      await storage.deleteClassroom(saved.id);
      expect(await storage.loadClassrooms(), isEmpty);
    });

    test('gracefully recovers from corrupted JSON data', () async {
      final backend = _InMemoryBackend()..value = '{not valid json';
      final storage = StorageService(backend: backend);

      expect(await storage.loadClassrooms(), isEmpty);
    });
  });

  group('DateFormatter', () {
    test('formats timestamp into readable short date', () {
      final dt = DateTime(2026, 12, 30, 14, 5);
      expect(DateFormatter.formatShort(dt), '30 Dec 2026, 2:05 PM');
    });
  });
}
