import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/planty_icon.dart';

class GardenStatCard extends StatelessWidget {
  const GardenStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.onTap,
  });

  final String label;
  final String value;
  final Widget icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 181.41,
    height: 130.89,
    child: Card.outlined(
      color: PlantyColors.cardSurface,
      shape: GardenCardTheme.shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 40,
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: 24,
                      child: IconTheme(
                        data: const IconThemeData(
                          size: 24,
                          color: PlantyColors.mossGreen,
                        ),
                        child: icon,
                      ),
                    ),
                    const SizedBox(width: AppTheme.gap),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GardenCardTheme.text.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          height: 20 / 14,
                          letterSpacing: .1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              const Divider(
                height: 1,
                thickness: 1,
                color: PlantyColors.cardOutline,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GardenCardTheme.text.copyWith(
                  fontSize: 32,
                  height: 40 / 32,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class WaterTodayRow extends StatelessWidget {
  const WaterTodayRow({super.key, required this.name, this.onTap});

  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 46.488,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13.781),
          child: Row(
            children: [
              PlantyIcon.spa.build(size: 17.226, color: PlantyColors.mossGreen),
              const SizedBox(width: 10.335),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GardenCardTheme.text.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    letterSpacing: .25,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
    this.seeAllLabel = 'See all',
  });

  final String title;
  final VoidCallback? onSeeAll;
  final String seeAllLabel;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48.934),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GardenCardTheme.text.copyWith(
                fontSize: 22.727,
                height: 28.926 / 22.727,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
        if (onSeeAll != null)
          Flexible(
            fit: FlexFit.loose,
            child: TextButton.icon(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                foregroundColor: PlantyColors.mossGreen,
              ),
              icon: const Icon(Icons.chevron_right, size: 18),
              label: Text(
                seeAllLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
    ),
  );
}
