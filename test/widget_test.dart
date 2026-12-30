import 'package:class_seat/app.dart';
import 'package:class_seat/services/storage_service.dart';
import 'package:class_seat/widgets/seat_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
  testWidgets(
    'Full 4-page flow: Home -> Create -> SeatingChart -> Save -> Saved -> Delete',
    (WidgetTester tester) async {
      final storage = StorageService(backend: _InMemoryBackend());

      await tester.pumpWidget(ClassSeatApp(storageService: storage));
      await tester.pumpAndSettle();

      // Page 1: Home Page
      expect(find.text('ClassSeat'), findsOneWidget);
      expect(find.text('Create New Classroom'), findsOneWidget);
      expect(find.text('View Saved Charts'), findsOneWidget);

      // Navigate to Page 2: Create Classroom Page
      await tester.tap(find.text('Create New Classroom'));
      await tester.pumpAndSettle();
      expect(find.text('Create Classroom'), findsOneWidget);

      // Enter classroom name & generate chart
      await tester.enterText(
        find.byType(TextFormField),
        'Room 101 - Physics',
      );
      await tester.tap(find.text('Generate Seating Chart'));
      await tester.pumpAndSettle();

      // Page 3: Seating Chart Page
      expect(find.text('Room 101 - Physics'), findsOneWidget);
      expect(find.text('Save Arrangement'), findsOneWidget);

      // Assign student to seat 1
      await tester.tap(
        find
            .descendant(
              of: find.byType(SeatTile),
              matching: find.text('Empty'),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Priya Sharma');
      await tester.tap(find.text('Assign'));
      await tester.pumpAndSettle();
      expect(find.text('Priya Sharma'), findsOneWidget);

      // Edit student name on seat 1
      await tester.tap(find.text('Priya Sharma'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Priya S.');
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(find.text('Priya S.'), findsOneWidget);

      // Save arrangement offline
      await tester.tap(find.text('Save Arrangement'));
      await tester.pumpAndSettle();
      expect(find.text('Saved offline'), findsOneWidget);
      expect(find.text('Update Chart'), findsOneWidget);

      // Clear student via seat editor
      await tester.tap(find.text('Priya S.'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear Student from Seat'));
      await tester.pumpAndSettle();
      expect(find.text('Priya S.'), findsNothing);

      // Re-assign and update arrangement
      await tester.tap(
        find
            .descendant(
              of: find.byType(SeatTile),
              matching: find.text('Empty'),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Aarav Patel');
      await tester.tap(find.text('Assign'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update Chart'));
      await tester.pumpAndSettle();

      // Back to Create -> Back to Home
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Home displays updated count
      expect(find.text('View Saved Charts (1)'), findsOneWidget);

      // Navigate to Page 4: Saved Charts Page
      await tester.tap(find.text('View Saved Charts (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Saved Charts'), findsOneWidget);
      expect(find.text('Room 101 - Physics'), findsOneWidget);

      // Open saved classroom
      await tester.tap(find.text('Open & Edit Chart'));
      await tester.pumpAndSettle();
      expect(find.text('Aarav Patel'), findsOneWidget);

      // Back to Saved Charts and delete with confirmation
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete classroom'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Classroom?'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('No Saved Classrooms Yet'), findsOneWidget);
    },
  );
}
