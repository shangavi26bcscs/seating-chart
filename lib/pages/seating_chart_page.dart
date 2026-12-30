import 'package:material_ui/material_ui.dart';

import '../models/classroom.dart';
import '../models/seat.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/seat_editor_dialog.dart';
import '../widgets/seat_tile.dart';

/// Page 3 of 4: Interactive seating chart grid for assigning, editing,
/// clearing, and saving student seating arrangements offline.
class SeatingChartPage extends StatefulWidget {
  const SeatingChartPage({
    super.key,
    required this.classroom,
    required this.storageService,
    required this.isExisting,
  });

  final Classroom classroom;
  final StorageService storageService;
  final bool isExisting;

  @override
  State<SeatingChartPage> createState() => _SeatingChartPageState();
}

class _SeatingChartPageState extends State<SeatingChartPage> {
  late Classroom _classroom;
  late bool _isSavedRecord;
  bool _hasUnsavedChanges = false;
  bool _isSaving = false;
  bool _selectionMode = false;
  final Set<int> _selectedSeatNumbers = <int>{};

  @override
  void initState() {
    super.initState();
    _classroom = widget.classroom;
    _isSavedRecord = widget.isExisting;
    // Mark a brand-new generated chart as unsaved so users are nudged to save.
    _hasUnsavedChanges = !widget.isExisting;
  }

  void _toggleSelectionMode() {
    setState(() {
      _selectionMode = !_selectionMode;
      _selectedSeatNumbers.clear();
    });
  }

  void _selectAllOccupied() {
    setState(() {
      _selectedSeatNumbers
        ..clear()
        ..addAll(
          _classroom.seats
              .where((seat) => seat.isOccupied)
              .map((seat) => seat.seatNumber),
        );
    });
  }

  Future<void> _onSeatTap(Seat seat) async {
    if (_selectionMode) {
      setState(() {
        if (_selectedSeatNumbers.contains(seat.seatNumber)) {
          _selectedSeatNumbers.remove(seat.seatNumber);
        } else {
          _selectedSeatNumbers.add(seat.seatNumber);
        }
      });
      return;
    }

    final result = await showSeatEditorDialog(context, seat: seat);
    if (result == null || !mounted) return;

    setState(() {
      _classroom = _classroom.withSeatStudent(
        seat.seatNumber,
        result.cleared ? null : result.studentName,
      );
      _hasUnsavedChanges = true;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.cleared
                ? 'Cleared Seat ${seat.seatNumber}.'
                : 'Seat ${seat.seatNumber} assigned to ${result.studentName}.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _onSeatLongPress(Seat seat) {
    if (!_selectionMode) {
      setState(() {
        _selectionMode = true;
        _selectedSeatNumbers.add(seat.seatNumber);
      });
    }
  }

  Future<void> _clearSelectedSeats() async {
    if (_selectedSeatNumbers.isEmpty) return;

    final occupiedSelected = _classroom.seats
        .where(
          (seat) =>
              _selectedSeatNumbers.contains(seat.seatNumber) && seat.isOccupied,
        )
        .length;

    if (occupiedSelected == 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Selected seats are already empty.'),
          ),
        );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear Selected Seats?'),
        content: Text(
          'Remove student names from $occupiedSelected selected '
          '${occupiedSelected == 1 ? 'seat' : 'seats'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.danger,
              minimumSize: const Size(100, 44),
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _classroom = _classroom.withClearedSeats(_selectedSeatNumbers);
      _selectedSeatNumbers.clear();
      _selectionMode = false;
      _hasUnsavedChanges = true;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Cleared $occupiedSelected '
            '${occupiedSelected == 1 ? 'seat' : 'seats'}.',
          ),
        ),
      );
  }

  Future<bool> _saveArrangement() async {
    setState(() => _isSaving = true);
    try {
      final wasExisting = _isSavedRecord;
      final saved = await widget.storageService.saveClassroom(_classroom);
      if (!mounted) return false;
      setState(() {
        _classroom = saved;
        _isSavedRecord = true;
        _hasUnsavedChanges = false;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              wasExisting
                  ? 'Updated "${saved.name}" offline.'
                  : 'Saved "${saved.name}" offline.',
            ),
          ),
        );
      return true;
    } catch (_) {
      if (!mounted) return false;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not save arrangement. Please try again.'),
          ),
        );
      return false;
    }
  }

  Future<void> _handleBackAttempt() async {
    if (!_hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }

    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Unsaved Changes'),
        content: Text(
          _isSavedRecord
              ? 'Save your updates to "${_classroom.name}" before leaving?'
              : 'Save "${_classroom.name}" offline before leaving?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('discard'),
            child: const Text(
              'Discard',
              style: TextStyle(color: AppTheme.danger),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('cancel'),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop('save'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(110, 44),
            ),
            child: const Text('Save & Exit'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (choice == 'discard') {
      Navigator.of(context).pop();
    } else if (choice == 'save') {
      final ok = await _saveArrangement();
      if (ok && mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final occupied = _classroom.occupiedCount;
    final empty = _classroom.emptyCount;
    final total = _classroom.totalSeats;

    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackAttempt();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
            onPressed: _handleBackAttempt,
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _classroom.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_classroom.rows} rows × ${_classroom.columns} columns',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: _toggleSelectionMode,
              tooltip: _selectionMode
                  ? 'Exit seat selection'
                  : 'Select seats to clear',
              icon: Icon(
                _selectionMode
                    ? Icons.close_rounded
                    : Icons.checklist_rounded,
                color: _selectionMode
                    ? AppTheme.selectedAccent
                    : AppTheme.textPrimary,
              ),
            ),
            IconButton(
              onPressed: _isSaving ? null : _saveArrangement,
              tooltip: _isSavedRecord ? 'Update arrangement' : 'Save arrangement',
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.save_rounded),
                  if (_hasUnsavedChanges)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppTheme.selectedAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Summary & legend header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                color: AppTheme.cardBg,
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      _MetricChip(
                        label: 'Occupied',
                        value: occupied,
                        color: AppTheme.secondary,
                        bgColor: AppTheme.occupiedBg,
                      ),
                      const SizedBox(width: 8),
                      _MetricChip(
                        label: 'Empty',
                        value: empty,
                        color: AppTheme.textSecondary,
                        bgColor: AppTheme.surfaceBg,
                      ),
                      const SizedBox(width: 8),
                      _MetricChip(
                        label: 'Total',
                        value: total,
                        color: AppTheme.primary,
                        bgColor: AppTheme.primarySoft,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const _LegendDot(
                        label: 'Occupied',
                        bgColor: AppTheme.occupiedBg,
                        borderColor: AppTheme.occupiedBorder,
                      ),
                      const SizedBox(width: 14),
                      const _LegendDot(
                        label: 'Empty',
                        bgColor: AppTheme.emptyBg,
                        borderColor: AppTheme.emptyBorder,
                      ),
                      const Spacer(),
                      Text(
                        _selectionMode
                            ? 'Tap seats to select'
                            : 'Tap a seat to edit',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Scrollable 2D seating grid
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Teacher desk indicator aligned with columns
                      Padding(
                        padding: const EdgeInsets.only(left: 34, bottom: 14),
                        child: Container(
                          width: (_classroom.columns * 108) +
                              ((_classroom.columns - 1) * 10),
                          constraints: const BoxConstraints(minWidth: 160),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.school_rounded,
                                size: 17,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'TEACHER\'S DESK  •  FRONT OF CLASS',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Column labels
                      Padding(
                        padding: const EdgeInsets.only(left: 34, bottom: 8),
                        child: Row(
                          children: List.generate(_classroom.columns, (c) {
                            return Container(
                              width: 108,
                              margin: EdgeInsets.only(
                                right: c == _classroom.columns - 1 ? 0 : 10,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'COL ${c + 1}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textMuted,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),

                      // Seat rows
                      ...List.generate(_classroom.rows, (r) {
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: r == _classroom.rows - 1 ? 4 : 10,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 26,
                                child: Text(
                                  'R${r + 1}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ...List.generate(_classroom.columns, (c) {
                                final seat = _classroom.seatAt(r, c);
                                final isSelected = _selectedSeatNumbers
                                    .contains(seat.seatNumber);
                                return Padding(
                                  padding: EdgeInsets.only(
                                    right: c == _classroom.columns - 1 ? 0 : 10,
                                  ),
                                  child: SeatTile(
                                    seat: seat,
                                    isSelected: isSelected,
                                    selectionMode: _selectionMode,
                                    onTap: () => _onSeatTap(seat),
                                    onLongPress: () => _onSeatLongPress(seat),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(
            color: AppTheme.cardBg,
            border: Border(
              top: BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: _selectionMode
                ? Row(
                    children: [
                      TextButton(
                        onPressed: occupied > 0 ? _selectAllOccupied : null,
                        child: const Text('Select Occupied'),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _selectedSeatNumbers.isNotEmpty
                            ? _clearSelectedSeats
                            : null,
                        icon: const Icon(Icons.cleaning_services_rounded),
                        label: Text(
                          'Clear (${_selectedSeatNumbers.length})',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.danger,
                          minimumSize: const Size(136, 48),
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _hasUnsavedChanges
                                  ? 'Unsaved changes'
                                  : 'Saved offline',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _hasUnsavedChanges
                                    ? AppTheme.selectedAccent
                                    : AppTheme.secondary,
                              ),
                            ),
                            Text(
                              '$occupied of $total seats assigned',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: _isSaving ? null : _saveArrangement,
                        icon: Icon(
                          _isSaving
                              ? Icons.hourglass_top_rounded
                              : Icons.save_rounded,
                        ),
                        label: Text(
                          _isSavedRecord
                              ? 'Update Chart'
                              : 'Save Arrangement',
                        ),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(168, 50),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final int value;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.label,
    required this.bgColor,
    required this.borderColor,
  });

  final String label;
  final Color bgColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: 1.5),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
