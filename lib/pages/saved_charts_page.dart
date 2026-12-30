import 'package:material_ui/material_ui.dart';

import '../models/classroom.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/classroom_card.dart';
import 'create_classroom_page.dart';
import 'seating_chart_page.dart';

/// Page 4 of 4: Saved classroom seating charts loaded from offline storage.
class SavedChartsPage extends StatefulWidget {
  const SavedChartsPage({super.key, required this.storageService});

  final StorageService storageService;

  @override
  State<SavedChartsPage> createState() => _SavedChartsPageState();
}

class _SavedChartsPageState extends State<SavedChartsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Classroom> _classrooms = <Classroom>[];
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClassrooms();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClassrooms() async {
    final loaded = await widget.storageService.loadClassrooms();
    if (!mounted) return;
    setState(() {
      _classrooms = loaded;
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
    await _loadClassrooms();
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
    await _loadClassrooms();
  }

  Future<void> _confirmDelete(Classroom classroom) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: AppTheme.danger),
            SizedBox(width: 8),
            Text('Delete Classroom?'),
          ],
        ),
        content: Text(
          'Are you sure you want to permanently delete "${classroom.name}" '
          'and all its assigned seats? This action cannot be undone.',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await widget.storageService.deleteClassroom(classroom.id);
    if (!mounted) return;
    await _loadClassrooms();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Deleted "${classroom.name}".')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _searchQuery.isEmpty
        ? _classrooms
        : _classrooms
            .where(
              (room) => room.name
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Charts'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      floatingActionButton: _classrooms.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _openCreatePage,
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Chart'),
            ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _classrooms.isEmpty
                ? _EmptySavedState(onCreate: _openCreatePage)
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            setState(() => _searchQuery = value.trim());
                          },
                          decoration: InputDecoration(
                            hintText: 'Search saved classrooms...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                    tooltip: 'Clear search',
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: filtered.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    'No classrooms match "$_searchQuery".',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 10, 16, 92),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final classroom = filtered[index];
                                  return ClassroomCard(
                                    classroom: classroom,
                                    onOpen: () => _openClassroom(classroom),
                                    onDelete: () => _confirmDelete(classroom),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _EmptySavedState extends StatelessWidget {
  const _EmptySavedState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: AppTheme.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_seat_outlined,
                size: 42,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No Saved Classrooms Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create your first classroom seating chart and save it offline to view or update it here anytime.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                color: AppTheme.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_box_rounded),
              label: const Text('Create Classroom'),
            ),
          ],
        ),
      ),
    );
  }
}
