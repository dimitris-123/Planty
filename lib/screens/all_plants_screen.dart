import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/garden_state.dart';
import '../models/plant.dart';
import '../theme/app_theme.dart';
import '../widgets/app_filters.dart';
import '../widgets/app_navigation.dart';
import '../widgets/plant_cards.dart';
import 'plant_details_screen.dart';

class AllPlantsScreen extends StatefulWidget {
  const AllPlantsScreen({super.key, required this.garden});

  final GardenState garden;

  @override
  State<AllPlantsScreen> createState() => _AllPlantsScreenState();
}

class _AllPlantsScreenState extends State<AllPlantsScreen> {
  String _query = '';
  final _rooms = <String>{};
  bool _ascending = true;
  bool _needsWater = false;

  Future<void> _openPlant(int id) async {
    final destination = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => PlantDetailsScreen(garden: widget.garden, plantId: id),
      ),
    );
    if (mounted && destination != null) Navigator.pop(context, destination);
  }

  List<Plant> _visiblePlants() {
    final plants = widget.garden.plants.where((plant) {
      return plant.name.toLowerCase().contains(_query) &&
          (!_needsWater || widget.garden.needsWater(plant)) &&
          (_rooms.isEmpty || _rooms.contains(plant.room.trim().toLowerCase()));
    }).toList();
    plants.sort((a, b) {
      final order = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      if (order == 0) return a.id!.compareTo(b.id!);
      return _ascending ? order : -order;
    });
    return plants;
  }

  Widget _controls(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontFamily: 'Google Sans Flex'),
        colorScheme: theme.colorScheme.copyWith(
          surfaceContainer: PlantyColors.cardSurface,
          onSurfaceVariant: PlantyColors.mossGreen,
          secondaryContainer: PlantyColors.azulPetroleo.withValues(alpha: .25),
          onSecondaryContainer: PlantyColors.mossGreen,
          outlineVariant: PlantyColors.cardOutline,
        ),
        searchBarTheme: const SearchBarThemeData(
          side: WidgetStatePropertyAll(
            BorderSide(color: PlantyColors.cardOutline),
          ),
        ),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSearchBar(
            hint: 'Search plants...',
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: AppTheme.gap,
            runSpacing: AppTheme.gap,
            children: [
              AppFilterChip(
                label: 'All',
                selected: _rooms.isEmpty && !_needsWater,
                onSelected: (_) => setState(() {
                  _rooms.clear();
                  _needsWater = false;
                }),
              ),
              for (final room in const ['Living Room', 'Bedroom'])
                AppFilterChip(
                  label: room,
                  selected: _rooms.contains(room.toLowerCase()),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _rooms.add(room.toLowerCase());
                    } else {
                      _rooms.remove(room.toLowerCase());
                    }
                  }),
                ),
              AppFilterChip(
                label: 'Needs Water',
                selected: _needsWater,
                onSelected: (value) => setState(() => _needsWater = value),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: SubpageTopBar(
      title: 'My Plants',
      onBack: () => Navigator.pop(context),
      sortTooltip: _ascending ? 'Sort by name Z to A' : 'Sort by name A to Z',
      onSort: () => setState(() => _ascending = !_ascending),
    ),
    body: SafeArea(
      top: false,
      bottom: false,
      child: ListenableBuilder(
        listenable: widget.garden,
        builder: (context, _) {
          final plants = _visiblePlants();
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.inset,
                  vertical: 12,
                ),
                sliver: SliverToBoxAdapter(child: _controls(context)),
              ),
              if (plants.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      widget.garden.plants.isEmpty
                          ? 'No plants yet'
                          : 'No matching plants',
                      style: GardenCardTheme.text.copyWith(fontSize: 16),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.inset,
                    0,
                    AppTheme.inset,
                    AppTheme.inset,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 224,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: plants.length,
                    itemBuilder: (context, index) {
                      final plant = plants[index];
                      final path = plant.photoPath;
                      return GridPlantCard(
                        key: ValueKey(plant.id!),
                        onTap: () => _openPlant(plant.id!),
                        name: plant.name,
                        roomOrSpecies: [
                          plant.room,
                          plant.species,
                        ].where((text) => text.isNotEmpty).join(' / '),
                        wateringStatus: widget.garden.needsWater(plant)
                            ? 'Needs water'
                            : 'Next: ${MaterialLocalizations.of(context).formatShortDate(widget.garden.wateringFor(plant).nextWatering.toLocal())}',
                        image: path == null || path.isEmpty
                            ? null
                            : FileImage(File(path)),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    ),
    bottomNavigationBar: PlantyBottomNavigationBar(
      selectedIndex: null,
      onDestinationSelected: (index) => Navigator.pop(context, index),
    ),
  );
}
