import 'package:material_ui/material_ui.dart';

import '../models/classroom.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import 'create_classroom_page.dart';
import 'saved_charts_page.dart';
import 'seating_chart_page.dart';

/// Page 1 of 4: Home Page with ClassSeat branding, overview, and navigation.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.storageService});

  final StorageService storageService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Classroom> _classrooms = <Classroom>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final saved = await widget.storageService.loadClassrooms();
    if (!mounted) return;
    setState(() {
      _classrooms = saved;
      _isLoading = false;
    });
  }

  Future<void> _openCreatePage() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CreateClassroomPage(
          storageService: widget.storageService,
        ),
      ),
    );
    await _loadSummary();
  }

  Future<void> _openSavedChartsPage() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SavedChartsPage(
          storageService: widget.storageService,
        ),
      ),
    );
    await _loadSummary();
  }

  Future<void> _openClassroom(Classroom classroom) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SeatingChartPage(
          classroom: classroom,
          storageService: widget.storageService,
          isExisting: true,
        ),
      ),
    );
    await _loadSummary();
  }

  @override
  Widget build(BuildContext context) {
    final totalSeats = _classrooms.fold<int>(
      0,
      (sum, room) => sum + room.totalSeats,
    );
    final occupiedSeats = _classrooms.fold<int>(
      0,
      (sum, room) => sum + room.occupiedCount,
    );
    final recentClassroom = _classrooms.isNotEmpty ? _classrooms.first : null;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero branding card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E3A8A), Color(0xFF0F766E)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x261E3A8A),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.event_seat_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ClassSeat',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                'Classroom Seating Chart Manager',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Create structured classroom grids, assign or update student seats, and save every layout offline on your device.',
                      style: TextStyle(
                        fontSize: 14.5,
                        color: Color(0xFFF1F5F9),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.offline_pin_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Offline storage enabled',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Quick summary stats
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Saved Charts',
                      value: _isLoading ? '-' : '${_classrooms.length}',
                      icon: Icons.folder_copy_rounded,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Occupied',
                      value: _isLoading ? '-' : '$occupiedSeats',
                      icon: Icons.people_alt_rounded,
                      color: AppTheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Total Seats',
                      value: _isLoading ? '-' : '$totalSeats',
                      icon: Icons.grid_on_rounded,
                      color: const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              // Primary navigation buttons
              FilledButton.icon(
                onPressed: _openCreatePage,
                icon: const Icon(Icons.add_box_rounded),
                label: const Text('Create New Classroom'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _openSavedChartsPage,
                icon: const Icon(Icons.bookmarks_outlined),
                label: Text(
                  _classrooms.isEmpty
                      ? 'View Saved Charts'
                      : 'View Saved Charts (${_classrooms.length})',
                ),
              ),

              if (recentClassroom != null) ...[
                const SizedBox(height: 24),
                const Text(
                  'Recently Updated',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: InkWell(
                    onTap: () => _openClassroom(recentClassroom),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppTheme.occupiedBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.occupiedBorder,
                              ),
                            ),
                            child: const Icon(
                              Icons.class_rounded,
                              color: AppTheme.secondary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  recentClassroom.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${recentClassroom.rows}×${recentClassroom.columns} • ${recentClassroom.occupiedCount}/${recentClassroom.totalSeats} occupied',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Updated ${DateFormatter.formatShort(recentClassroom.updatedAt)}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: AppTheme.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Quick feature overview
              Card(
                color: const Color(0xFFF8FAFC),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'How ClassSeat Works',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _StepRow(
                        number: '1',
                        text: 'Enter a classroom name and pick rows & columns.',
                      ),
                      const SizedBox(height: 8),
                      _StepRow(
                        number: '2',
                        text: 'Tap any seat to assign, edit, or clear students.',
                      ),
                      const SizedBox(height: 8),
                      _StepRow(
                        number: '3',
                        text: 'Save arrangements offline and reopen anytime.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppTheme.primarySoft,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
