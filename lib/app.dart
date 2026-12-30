import 'package:material_ui/material_ui.dart';

import 'pages/home_page.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

/// Root widget configuring the theme and initial Home page for ClassSeat.
class ClassSeatApp extends StatelessWidget {
  ClassSeatApp({super.key, StorageService? storageService})
      : storageService = storageService ?? StorageService();

  final StorageService storageService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClassSeat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: HomePage(storageService: storageService),
    );
  }
}
