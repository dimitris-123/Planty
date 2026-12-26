import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/garden_state.dart';
import '../models/plant.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../theme/planty_icon.dart';
import '../widgets/garden_cards.dart';
import '../widgets/plant_cards.dart';

class MyGardenScreen extends StatelessWidget {
  const MyGardenScreen({
    super.key,
    required this.garden,
    required this.onAddPlant,
    required this.onSeeAll,
    required this.onOpenPlant,
  });

  final GardenState garden;
  final VoidCallback onAddPlant;
  final VoidCallback onSeeAll;
  final ValueChanged<int> onOpenPlant;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: garden,
    builder: (context, _) {
      final plants = garden.plants;
      final progress = garden.progress;
      return SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.inset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _GardenSummary(
              count: plants.length,
              dueCount: plants.where(garden.needsWater).length,
              streak: progress.streak,
            ),
            const SizedBox(height: 37),
            SectionHeader(title: 'My Plants', onSeeAll: onSeeAll),
            const SizedBox(height: AppTheme.gap),
            SizedBox(
              height: 194,
              child: plants.isEmpty
                  ? const _EmptyGarden()
                  : _PlantCarousel(plants: plants, onOpenPlant: onOpenPlant),
            ),
            const SizedBox(height: AppTheme.inset),
            Center(
              child: OutlinedButton.icon(
                onPressed: onAddPlant,
                style: OutlinedButton.styleFrom(
                  foregroundColor: PlantyColors.mossGreen,
                  side: const BorderSide(color: PlantyColors.cardOutline),
                  minimumSize: const Size(364 / 3, 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.inset,
                  ),
                  textStyle: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontFamily: 'Google Sans Flex'),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add More'),
              ),
            ),
            const SizedBox(height: 33),
            _WeeklyGoal(progress: progress),
          ],
        ),
      );
    },
  );
}

class _GardenSummary extends StatelessWidget {
  const _GardenSummary({
    required this.count,
    required this.dueCount,
    required this.streak,
  });

  final int count;
  final int dueCount;
  final int streak;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _WaterToday(count: dueCount)),
        const SizedBox(width: 17.18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GardenStatCard(
                label: 'PLANTS',
                value: '$count',
                icon: PlantyIcon.spa.build(),
              ),
              const SizedBox(height: 21.22),
              GardenStatCard(
                label: 'DAY STREAK',
                value: '$streak',
                icon: PlantyIcon.localFireDepartment.build(),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _WaterToday extends StatelessWidget {
  const _WaterToday({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Card.outlined(
    color: PlantyColors.cardSurface,
    shape: GardenCardTheme.shape,
    child: Padding(
      padding: const EdgeInsets.all(13.515),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 41.682),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PlantyIcon.waterDrop.build(
                  size: 24,
                  color: PlantyColors.mossGreen,
                ),
                const SizedBox(width: 7.554),
                Flexible(
                  child: Text(
                    'WATER TODAY',
                    style: GardenCardTheme.text.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 25.009 / 14,
                      letterSpacing: .521,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7.294),
          const Divider(
            height: 1.042,
            thickness: 1.042,
            color: PlantyColors.cardOutline,
          ),
          Expanded(
            child: Center(
              child: Text(
                count == 1 ? '1 plant needs water' : '$count plants need water',
                textAlign: TextAlign.center,
                style: GardenCardTheme.text.copyWith(
                  fontSize: 14,
                  height: 20 / 14,
                  letterSpacing: .25,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PlantCarousel extends StatelessWidget {
  const _PlantCarousel({required this.plants, required this.onOpenPlant});

  final List<Plant> plants;
  final ValueChanged<int> onOpenPlant;

  @override
  Widget build(BuildContext context) => ListView.separated(
    // Show the newest plant even if the previous list was scrolled.
    key: ValueKey('plants-${plants.last.id}'),
    scrollDirection: Axis.horizontal,
    itemCount: plants.length,
    separatorBuilder: (_, _) => const SizedBox(width: AppTheme.gap),
    itemBuilder: (context, index) {
      final plant = plants[plants.length - 1 - index];
      final path = plant.photoPath;
      return VerticalPlantCard(
        key: ValueKey(plant.id!),
        onTap: () => onOpenPlant(plant.id!),
        name: plant.name,
        image: path == null || path.isEmpty ? null : FileImage(File(path)),
      );
    },
  );
}

class _EmptyGarden extends StatelessWidget {
  const _EmptyGarden();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlantyIcon.psychiatry.build(size: 48, color: PlantyColors.figLeaf),
        const SizedBox(height: AppTheme.gap),
        Text(
          'No plants yet',
          style: GardenCardTheme.text.copyWith(
            fontSize: 16,
            height: 24 / 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

class _WeeklyGoal extends StatelessWidget {
  const _WeeklyGoal({required this.progress});
  final CareProgress progress;

  @override
  Widget build(BuildContext context) => Card.outlined(
    color: PlantyColors.cardSurface,
    shape: GardenCardTheme.shape,
    child: Padding(
      padding: const EdgeInsets.all(AppTheme.inset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppTheme.gap,
            children: [
              Text(
                'Task Progress',
                style: GardenCardTheme.text.copyWith(
                  fontSize: 16,
                  height: 24 / 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .15,
                ),
              ),
              Text(
                '${progress.completed}/${progress.total} tasks',
                style: GardenCardTheme.text.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  letterSpacing: .4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            minHeight: 8,
            value: progress.fraction,
            color: PlantyColors.figLeaf,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: Color.alphaBlend(
              PlantyColors.azeitona.withValues(alpha: .25),
              Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}
