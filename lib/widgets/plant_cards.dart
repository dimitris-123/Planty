import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/planty_icon.dart';

Widget _photo(ImageProvider? image, Widget fallback) => image == null
    ? fallback
    : Image(
        image: image,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );

class VerticalPlantCard extends StatelessWidget {
  const VerticalPlantCard({
    super.key,
    required this.name,
    this.image,
    this.placeholder,
    this.onTap,
  });

  final String name;
  final ImageProvider? image;
  final Widget? placeholder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 364 / 3,
    height: 194,
    child: Material(
      color: const Color(0xFFECE6F0),
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _photo(
            image,
            placeholder ??
                Image.asset(
                  'assets/icons/plant_vertical_placeholder.png',
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  color: const Color(0xFFECE6F0),
                  colorBlendMode: BlendMode.color,
                ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0x80000000)],
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.inset),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 16,
                      height: 24 / 16,
                      letterSpacing: .15,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class GridPlantCard extends StatelessWidget {
  const GridPlantCard({
    super.key,
    required this.name,
    required this.roomOrSpecies,
    required this.wateringStatus,
    this.image,
    this.placeholder,
    this.onTap,
  });

  final String name;
  final String roomOrSpecies;
  final String wateringStatus;
  final ImageProvider? image;
  final Widget? placeholder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 184,
    height: 224,
    child: Card.outlined(
      shape: GardenCardTheme.shape,
      color: PlantyColors.cardSurface,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.inset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: SizedBox(
                  height: 110,
                  child: _photo(
                    image,
                    placeholder ??
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: PlantyColors.cardOutline),
                          ),
                          child: Image.asset(
                            'assets/icons/plant_grid_placeholder.png',
                            fit: BoxFit.fill,
                            excludeFromSemantics: true,
                          ),
                        ),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.gap),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GardenCardTheme.text.copyWith(
                  fontSize: 16,
                  height: 24 / 16,
                  letterSpacing: .15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                roomOrSpecies,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GardenCardTheme.text.copyWith(
                  fontSize: 14,
                  height: 20 / 14,
                  letterSpacing: .25,
                ),
              ),
              const SizedBox(height: AppTheme.gap),
              Row(
                children: [
                  PlantyIcon.waterDrop.build(
                    size: 16,
                    color: PlantyColors.mossGreen,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      wateringStatus,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GardenCardTheme.text.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        letterSpacing: .4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
