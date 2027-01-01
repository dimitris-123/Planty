import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../data/garden_state.dart';
import '../data/light_repository.dart';
import '../data/plant_repository.dart';
import '../services/notification_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_navigation.dart';
import 'all_plants_screen.dart';
import 'my_garden_screen.dart';
import 'plant_details_screen.dart';
import 'plant_form_screen.dart';
import 'plant_light_screen.dart';
import 'settings_screen.dart';
import 'smart_watering_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.database, required this.session});

  final Database database;
  final SessionService session;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  GardenState? _garden;
  late Future<void> _startup = _loadGarden();

  Future<void> _loadGarden() async {
    final database = widget.database;
    final garden = GardenState(
      PlantRepository(database),
      syncNotifications: ({requestPermission = false}) => NotificationService
          .instance
          .sync(database, requestPermission: requestPermission),
    );
    try {
      if (!mounted) return;
      await garden.load();
      if (mounted) {
        _garden = garden;
      }
    } finally {
      if (_garden != garden) {
        garden.dispose();
      }
    }
  }

  @override
  void dispose() {
    _garden?.dispose();
    super.dispose();
  }

  Future<void> _openMenu() async {
    final openSettings = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => SafeArea(
        child: ListTile(
          title: const Text('Settings'),
          onTap: () => Navigator.pop(context, true),
        ),
      ),
    );
    if (openSettings != true || !mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(session: widget.session),
      ),
    );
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

  Widget _gardenTab(
    AsyncSnapshot<void> snapshot,
    Widget Function(GardenState) content,
  ) {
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
    return content(_garden!);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: PlantyAppBar(onMenu: _openMenu),
    body: SafeArea(
      top: false,
      bottom: false,
      child: FutureBuilder<void>(
        future: _startup,
        builder: (context, snapshot) => IndexedStack(
          index: _selectedIndex,
          children: [
            _gardenTab(
              snapshot,
              (garden) => MyGardenScreen(
                garden: garden,
                onAddPlant: _openAddPlant,
                onSeeAll: () =>
                    _openGardenPage(AllPlantsScreen(garden: garden)),
                onOpenPlant: (id) => _openGardenPage(
                  PlantDetailsScreen(garden: garden, plantId: id),
                ),
              ),
            ),
            _gardenTab(
              snapshot,
              (garden) => PlantLightScreen(
                garden: garden,
                repository: LightRepository(widget.database),
                active:
                    _selectedIndex == 1 &&
                    (ModalRoute.isCurrentOf(context) ?? true),
              ),
            ),
            _gardenTab(
              snapshot,
              (garden) => SmartWateringScreen(
                garden: garden,
                active: _selectedIndex == 2,
              ),
            ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: PlantyBottomNavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
    ),
  );
}
