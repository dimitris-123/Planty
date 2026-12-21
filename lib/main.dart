import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'data/app_database.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.openDatabase = AppDatabase.open});

  final Future<Database> Function() openDatabase;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Planty',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AppShell(openDatabase: openDatabase),
    );
  }
}
