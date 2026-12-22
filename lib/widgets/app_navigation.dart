import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/planty_icon.dart';

const _toolbarHeight = 64.0;
const _headline = TextStyle(
  fontFamily: 'Google Sans Flex',
  fontSize: 22,
  height: 28 / 22,
  letterSpacing: 0,
  fontWeight: FontWeight.w400,
  color: PlantyColors.mossGreen,
);

AppBar _toolbar({
  required String title,
  required Widget leading,
  double leadingWidth = 56,
  List<Widget> actions = const [],
}) => AppBar(
  toolbarHeight: _toolbarHeight,
  backgroundColor: Colors.white,
  foregroundColor: PlantyColors.mossGreen,
  elevation: 0,
  scrolledUnderElevation: 0,
  automaticallyImplyLeading: false,
  automaticallyImplyActions: false,
  leadingWidth: leadingWidth,
  leading: Center(child: leading),
  titleSpacing: 0,
  centerTitle: false,
  title: Text(
    title,
    style: _headline,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  ),
  actionsPadding: const EdgeInsetsDirectional.only(end: 4),
  actions: actions,
);

Widget _action(String tooltip, Widget icon, VoidCallback? callback) =>
    SizedBox.square(
      dimension: 48,
      child: IconButton(tooltip: tooltip, icon: icon, onPressed: callback),
    );

Widget _back(BuildContext context, VoidCallback callback) => _action(
  MaterialLocalizations.of(context).backButtonTooltip,
  const Icon(Icons.arrow_back, size: 24),
  callback,
);

class PlantyAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PlantyAppBar({super.key, this.onNotifications, this.onMenu});

  final VoidCallback? onNotifications;
  final VoidCallback? onMenu;

  @override
  Size get preferredSize => const Size.fromHeight(_toolbarHeight);

  @override
  Widget build(BuildContext context) => _toolbar(
    title: 'Planty',
    leading: PlantyIcon.psychiatry.build(
      size: 24,
      color: PlantyColors.mossGreen,
    ),
    actions: [
      _action(
        'Notifications',
        PlantyIcon.notifications.build(size: 24),
        onNotifications,
      ),
      _action('Menu', PlantyIcon.moreVert.build(size: 24), onMenu),
    ],
  );
}

class SubpageTopBar extends StatelessWidget implements PreferredSizeWidget {
  const SubpageTopBar({
    super.key,
    required this.title,
    required this.onBack,
    this.onSort,
    this.sortTooltip = 'Sort',
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback? onSort;
  final String sortTooltip;

  @override
  Size get preferredSize => const Size.fromHeight(_toolbarHeight);

  @override
  Widget build(BuildContext context) => _toolbar(
    title: title,
    leading: _back(context, onBack),
    actions: [
      if (onSort case final sort?)
        _action(sortTooltip, const Icon(Icons.swap_vert), sort),
    ],
  );
}

class DetailsTopBar extends StatelessWidget implements PreferredSizeWidget {
  const DetailsTopBar({
    super.key,
    required this.onBack,
    this.title = 'Plant Details',
  });

  final String title;
  final VoidCallback onBack;

  @override
  Size get preferredSize => const Size.fromHeight(_toolbarHeight);

  @override
  Widget build(BuildContext context) => _toolbar(
    title: title,
    leadingWidth: 52,
    leading: Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: _back(context, onBack),
    ),
  );
}

class PlantyBottomNavigationBar extends StatelessWidget {
  const PlantyBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  }) : assert(
         selectedIndex == null || (selectedIndex >= 0 && selectedIndex < 3),
       );

  final int? selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _destinations = [
    ('Home', PlantyIcon.home),
    ('Light', PlantyIcon.wbIncandescent),
    ('Diary', PlantyIcon.calendarMonth),
  ];

  @override
  Widget build(BuildContext context) => Material(
    color: PlantyColors.cardSurface,
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 64,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, destination) in _destinations.indexed)
              Expanded(
                child: Semantics(
                  selected: selectedIndex == index,
                  button: true,
                  child: InkWell(
                    onTap: () => onDestinationSelected(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Ink(
                          width: 56,
                          height: 32,
                          decoration: ShapeDecoration(
                            shape: const StadiumBorder(),
                            color: selectedIndex == index
                                ? PlantyColors.azulPetroleo.withValues(
                                    alpha: .3,
                                  )
                                : Colors.transparent,
                          ),
                          child: Center(
                            child: destination.$2.build(
                              size: 24,
                              color: selectedIndex == index
                                  ? PlantyColors.darkPetroleo
                                  : PlantyColors.woodBark,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          destination.$1,
                          style: const TextStyle(
                            fontFamily: 'Google Sans Flex',
                            fontSize: 12,
                            height: 16 / 12,
                            letterSpacing: .5,
                            fontWeight: FontWeight.w500,
                            color: PlantyColors.mossGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
