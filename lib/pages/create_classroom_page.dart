import 'package:material_ui/material_ui.dart';

import '../models/classroom.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'seating_chart_page.dart';

/// Page 2 of 4: Create a classroom by entering its name, rows, and columns.
class CreateClassroomPage extends StatefulWidget {
  const CreateClassroomPage({super.key, required this.storageService});

  final StorageService storageService;

  @override
  State<CreateClassroomPage> createState() => _CreateClassroomPageState();
}

class _CreateClassroomPageState extends State<CreateClassroomPage> {
  static const int _minDimension = 1;
  static const int _maxDimension = 12;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  int _rows = 4;
  int _columns = 5;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _updateRows(int value) {
    setState(() {
      _rows = value.clamp(_minDimension, _maxDimension);
    });
  }

  void _updateColumns(int value) {
    setState(() {
      _columns = value.clamp(_minDimension, _maxDimension);
    });
  }

  void _generateSeatingChart() {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    final classroom = Classroom.generate(
      name: _nameController.text.trim(),
      rows: _rows,
      columns: _columns,
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SeatingChartPage(
          classroom: classroom,
          storageService: widget.storageService,
          isExisting: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSeats = _rows * _columns;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Classroom'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Classroom Details',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        maxLength: 60,
                        decoration: const InputDecoration(
                          labelText: 'Classroom Name',
                          hintText: 'e.g., Room 101 - Computer Science',
                          prefixIcon: Icon(Icons.meeting_room_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a classroom name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      // Rows selector card
                      _DimensionSelectorCard(
                        label: 'Rows',
                        subtitle: 'Number of horizontal seat lines',
                        icon: Icons.table_rows_rounded,
                        value: _rows,
                        min: _minDimension,
                        max: _maxDimension,
                        onChanged: _updateRows,
                      ),
                      const SizedBox(height: 12),

                      // Columns selector card
                      _DimensionSelectorCard(
                        label: 'Columns',
                        subtitle: 'Number of seats per row',
                        icon: Icons.view_column_rounded,
                        value: _columns,
                        min: _minDimension,
                        max: _maxDimension,
                        onChanged: _updateColumns,
                      ),
                      const SizedBox(height: 20),

                      // Live preview card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.preview_rounded,
                                    color: AppTheme.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Live Grid Preview',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primarySoft,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '$totalSeats seats',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE2E8F0),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'FRONT / TEACHER DESK',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Column(
                                  children: List.generate(_rows, (r) {
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        bottom: r == _rows - 1 ? 0 : 6,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: List.generate(_columns, (c) {
                                          final seatNum = r * _columns + c + 1;
                                          return Container(
                                            width: 30,
                                            height: 26,
                                            margin: EdgeInsets.only(
                                              right: c == _columns - 1 ? 0 : 6,
                                            ),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: AppTheme.surfaceBg,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: AppTheme.emptyBorder,
                                              ),
                                            ),
                                            child: Text(
                                              '$seatNum',
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppTheme.textSecondary,
                                              ),
                                            ),
                                          );
                                        }),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Sticky bottom action bar
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: const BoxDecoration(
                  color: AppTheme.cardBg,
                  border: Border(
                    top: BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '$_rows rows × $_columns columns = $totalSeats automatically numbered seats',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: _generateSeatingChart,
                      icon: const Icon(Icons.auto_awesome_mosaic_rounded),
                      label: const Text('Generate Seating Chart'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DimensionSelectorCard extends StatelessWidget {
  const _DimensionSelectorCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.primary, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.outlined(
                  onPressed: value > min ? () => onChanged(value - 1) : null,
                  tooltip: 'Decrease $label',
                  icon: const Icon(Icons.remove_rounded, size: 18),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(38, 38),
                    padding: EdgeInsets.zero,
                  ),
                ),
                SizedBox(
                  width: 38,
                  child: Text(
                    '$value',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                IconButton.outlined(
                  onPressed: value < max ? () => onChanged(value + 1) : null,
                  tooltip: 'Increase $label',
                  icon: const Icon(Icons.add_rounded, size: 18),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(38, 38),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              label: '$value',
              onChanged: (next) => onChanged(next.round()),
            ),
          ],
        ),
      ),
    );
  }
}
