import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/planty_icon.dart';

const _body = TextStyle(
  fontFamily: 'Google Sans Flex',
  color: PlantyColors.mossGreen,
  fontSize: 14,
  height: 20 / 14,
);
const _caption = TextStyle(
  fontFamily: 'Google Sans Flex',
  color: PlantyColors.mossGreen,
  fontSize: 12,
  height: 16 / 12,
);
const _roundedOutline = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(16)),
  side: BorderSide(color: PlantyColors.cardOutline),
);

class PlantMediaCarousel extends StatefulWidget {
  const PlantMediaCarousel({super.key, this.images = const []});

  final List<ImageProvider> images;

  @override
  State<PlantMediaCarousel> createState() => _PlantMediaCarouselState();
}

class _PlantMediaCarouselState extends State<PlantMediaCarousel> {
  int _page = 0;
  final _controller = PageController(keepPage: false);

  @override
  void didUpdateWidget(PlantMediaCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.images.isEmpty) _page = 0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    const placeholder = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image, size: 24, color: PlantyColors.mossGreen),
        SizedBox(height: AppTheme.gap),
        Text('Plant Image', style: _body),
      ],
    );
    return Column(
      children: [
        SizedBox(
          height: 180,
          width: double.infinity,
          child: Card.outlined(
            shape: _roundedOutline,
            color: PlantyColors.cardSurface,
            clipBehavior: Clip.antiAlias,
            child: images.isEmpty
                ? placeholder
                : PageView.builder(
                    controller: _controller,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemCount: images.length,
                    itemBuilder: (_, index) => Image(
                      image: images[index],
                      fit: BoxFit.cover,
                      semanticLabel:
                          'Plant photo ${index + 1} of ${images.length}',
                      errorBuilder: (_, _, _) => placeholder,
                    ),
                  ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: AppTheme.gap),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (var i = 0; i < images.length; i++)
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _page
                        ? PlantyColors.darkPetroleo
                        : PlantyColors.cardOutline,
                  ),
                  child: const SizedBox.square(dimension: 6),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class PlantHeaderRow extends StatelessWidget {
  const PlantHeaderRow({
    super.key,
    required this.name,
    required this.room,
    required this.species,
    this.onEdit,
  });

  final String name;
  final String room;
  final String species;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: _body.copyWith(
                fontSize: 24,
                height: 32 / 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              [room, species].where((value) => value.isNotEmpty).join(' • '),
              style: _caption,
            ),
          ],
        ),
      ),
      IconButton(
        tooltip: 'Edit plant',
        onPressed: onEdit,
        color: PlantyColors.mossGreen,
        icon: const Icon(Icons.edit),
      ),
    ],
  );
}

/// Presentation state supplied by the parent for the current watering action.
enum WateringState { pending, watered, loading }

class WateringStatusBanner extends StatelessWidget {
  const WateringStatusBanner({
    super.key,
    required this.state,
    required this.lastWatering,
    required this.frequency,
  });

  final WateringState state;
  final String lastWatering;
  final String frequency;

  @override
  Widget build(BuildContext context) => Card.outlined(
    color: PlantyColors.cardSurface,
    shape: GardenCardTheme.shape,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.inset,
          vertical: 12,
        ),
        child: Row(
          children: [
            switch (state) {
              WateringState.pending => PlantyIcon.waterDrop.build(
                size: 24,
                color: PlantyColors.mossGreen,
              ),
              WateringState.watered => const Icon(
                Icons.check_circle_outline,
                semanticLabel: 'Watered',
                size: 24,
                color: PlantyColors.mossGreen,
              ),
              WateringState.loading => const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: PlantyColors.figLeaf,
                  semanticsLabel: 'Updating watering status',
                ),
              ),
            },
            const SizedBox(width: AppTheme.gap),
            Expanded(flex: 2, child: Text(lastWatering, style: _body)),
            const SizedBox(width: AppTheme.gap),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  PlantyIcon.calendarMonth.build(
                    size: 18,
                    color: PlantyColors.mossGreen,
                  ),
                  const SizedBox(width: 6),
                  Flexible(child: Text(frequency, style: _caption)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class WaterActionButton extends StatelessWidget {
  const WaterActionButton({super.key, required this.state, this.onWater});

  final WateringState state;
  final VoidCallback? onWater;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: state == WateringState.pending ? onWater : null,
      style: FilledButton.styleFrom(
        enableFeedback: false,
        minimumSize: const Size(0, 48),
        backgroundColor: PlantyColors.figLeaf,
        foregroundColor: Colors.white,
        textStyle: _body.copyWith(fontWeight: FontWeight.w500),
      ),
      icon: switch (state) {
        WateringState.pending => PlantyIcon.waterDrop.build(size: 24),
        WateringState.watered => const Icon(Icons.check, size: 24),
        WateringState.loading => const SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: PlantyColors.figLeaf,
          ),
        ),
      },
      label: Text(switch (state) {
        WateringState.pending => 'I just watered',
        WateringState.watered => 'Watered',
        WateringState.loading => 'Watering…',
      }),
    ),
  );
}

class NotesCard extends StatelessWidget {
  const NotesCard({super.key, this.note, this.onAddNote});

  final String? note;
  final VoidCallback? onAddNote;

  @override
  Widget build(BuildContext context) {
    final text = note?.trim() ?? '';
    final heading = _body.copyWith(fontWeight: FontWeight.w500);
    return Card.outlined(
      shape: _roundedOutline,
      color: PlantyColors.cardSurface,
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
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.edit,
                      size: 24,
                      color: PlantyColors.mossGreen,
                    ),
                    const SizedBox(width: AppTheme.gap),
                    Text('Notes', style: heading),
                  ],
                ),
                TextButton(
                  onPressed: onAddNote,
                  style: TextButton.styleFrom(
                    textStyle: heading,
                    foregroundColor: PlantyColors.mossGreen,
                    minimumSize: const Size(0, 24),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('+ Add Note'),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.gap),
            Text(text.isEmpty ? 'No notes yet' : text, style: _body),
          ],
        ),
      ),
    );
  }
}
