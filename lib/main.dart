import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'data/app_database.dart';
import 'data/settings_repository.dart';
import 'screens/app_shell.dart';
import 'screens/login_screen.dart';
import 'services/session_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key, this.openDatabase = AppDatabase.open});

  final Future<Database> Function() openDatabase;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  Database? _database;
  SessionService? _session;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    if (_failed) setState(() => _failed = false);
    Database? database;
    try {
      database = await widget.openDatabase();
      if (!mounted) return;
      final session = await SessionService.load(SettingsRepository(database));
      if (!mounted) {
        session.dispose();
        return;
      }
      session.addListener(_refresh);
      setState(() {
        _database = database;
        _session = session;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (database != _database) await database?.close();
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _session?.dispose();
    unawaited(_database?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return MaterialApp(
      key: ValueKey(session?.settings.loggedIn),
      title: 'Planty',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: session == null
          ? Scaffold(
              body: Center(
                child: _failed
                    ? TextButton(onPressed: _open, child: const Text('Retry'))
                    : const CircularProgressIndicator(
                        semanticsLabel: 'Loading Planty',
                      ),
              ),
            )
          : session.settings.loggedIn
          ? AppShell(database: _database!, session: session)
          : LoginScreen(session: session),
    );
  }
}
