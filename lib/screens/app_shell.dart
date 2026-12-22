import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../data/garden_state.dart';
import '../data/plant_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_navigation.dart';
import 'all_plants_screen.dart';
import 'my_garden_screen.dart';
import 'plant_details_screen.dart';
import 'plant_form_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.openDatabase});

  final Future<Database> Function() openDatabase;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  Database? _database;
  GardenState? _garden;
  late Future<void> _startup = _loadGarden();

  Future<void> _loadGarden() async {
    final database = await widget.openDatabase();
    final garden = GardenState(PlantRepository(database));
    try {
      if (!mounted) return;
      await garden.load();
      if (mounted) {
        _database = database;
        _garden = garden;
      }
    } finally {
      // A failed load or a shell removed during startup owns no open handle.
      if (_garden != garden) {
        garden.dispose();
        await database.close();
      }
    }
  }

  @override
  void dispose() {
    _garden?.dispose();
    unawaited(_database?.close());
    super.dispose();
  }

  void _openAddPlant() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlantFormScreen(garden: _garden!),
      ),
    );
  }

  Future<void> _openGardenPage(Widget page) async {
    final destination = await Navigator.of(context)
        .push<int>(MaterialPageRoute(builder: (_) => page));
    if (mounted && destination != null) {
      setState(() => _selectedIndex = destination);
    }
  }

  Widget _buildHome(BuildContext context, AsyncSnapshot<void> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(
        child: CircularProgressIndicator(
          color: PlantyColors.figLeaf,
          semanticsLabel: 'Loading garden',
        ),
      );
    }
    if (snapshot.hasError) {
      final failedAttempt = _startup;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.inset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Could not load your garden.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.inset),
              PrimaryButton(
                text: 'Retry',
                onPressed: () {
                  if (_startup != failedAttempt) return;
                  final retry = _loadGarden();
                  setState(() {
                    _startup = retry;
                  });
                },
              ),
            ],
          ),
        ),
      );
    }
    return MyGardenScreen(
      garden: _garden!,
      onAddPlant: _openAddPlant,
      onSeeAll: () => _openGardenPage(AllPlantsScreen(garden: _garden!)),
      onOpenPlant: (id) =>
          _openGardenPage(PlantDetailsScreen(garden: _garden!, plantId: id)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: const PlantyAppBar(),
    body: SafeArea(
      top: false,
      bottom: false,
      child: IndexedStack(
        index: _selectedIndex,
        children: [
          FutureBuilder<void>(future: _startup, builder: _buildHome),
          const _Placeholder('Plant Lighting'),
          const _Placeholder('Smart Watering'),
        ],
      ),
    ),
    bottomNavigationBar: PlantyBottomNavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
    ),
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      '$title is not available yet.',
      textAlign: TextAlign.center,
      style: GardenCardTheme.text.copyWith(fontSize: 16, height: 24 / 16),
    ),
  );
}
