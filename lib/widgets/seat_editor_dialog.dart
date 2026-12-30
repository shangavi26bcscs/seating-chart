import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';
import '../theme/app_theme.dart';

/// Result returned from the seat editor modal dialog.
class SeatEditResult {
  const SeatEditResult._({required this.cleared, this.studentName});

  const SeatEditResult.save(String name)
      : this._(cleared: false, studentName: name);

  const SeatEditResult.clear() : this._(cleared: true, studentName: null);

  final bool cleared;
  final String? studentName;
}

/// Opens an in-page dialog to assign, edit, or clear a student name for [seat].
Future<SeatEditResult?> showSeatEditorDialog(
  BuildContext context, {
  required Seat seat,
}) {
  return showDialog<SeatEditResult>(
    context: context,
    builder: (dialogContext) => _SeatEditorDialog(seat: seat),
  );
}

class _SeatEditorDialog extends StatefulWidget {
  const _SeatEditorDialog({required this.seat});

  final Seat seat;

  @override
  State<_SeatEditorDialog> createState() => _SeatEditorDialogState();
}

class _SeatEditorDialogState extends State<_SeatEditorDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.seat.studentName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSave() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _errorText = 'Please enter a student name or tap Clear.';
      });
      return;
    }
    Navigator.of(context).pop(SeatEditResult.save(trimmed));
  }

  void _handleClear() {
    Navigator.of(context).pop(const SeatEditResult.clear());
  }

  @override
  Widget build(BuildContext context) {
    final isOccupied = widget.seat.isOccupied;

    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isOccupied ? AppTheme.occupiedBg : AppTheme.primarySoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isOccupied ? AppTheme.occupiedBorder : AppTheme.primary,
                width: 1.2,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              '${widget.seat.seatNumber}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: isOccupied ? AppTheme.secondary : AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOccupied ? 'Edit Seat' : 'Assign Student',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  'Row ${widget.seat.row + 1}, Column ${widget.seat.column + 1}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            maxLength: 40,
            onChanged: (_) {
              if (_errorText != null) {
                setState(() => _errorText = null);
              }
            },
            onSubmitted: (_) => _handleSave(),
            decoration: InputDecoration(
              labelText: 'Student Name',
              hintText: 'e.g., Priya Sharma',
              prefixIcon: const Icon(Icons.person_outline_rounded),
              errorText: _errorText,
            ),
          ),
          if (isOccupied) ...[
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: _handleClear,
              icon: const Icon(
                Icons.person_remove_outlined,
                color: AppTheme.danger,
                size: 18,
              ),
              label: const Text(
                'Clear Student from Seat',
                style: TextStyle(color: AppTheme.danger),
              ),
              style: TextButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _handleSave,
          style: FilledButton.styleFrom(
            minimumSize: const Size(110, 44),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          child: Text(isOccupied ? 'Update' : 'Assign'),
        ),
      ],
    );
  }
}
