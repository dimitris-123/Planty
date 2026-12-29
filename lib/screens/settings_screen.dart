import 'package:material_ui/material_ui.dart';

import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_navigation.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.session});
  final SessionService session;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _saving = false;

  Future<void> _save(Future<void> Function() action) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save your changes. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _heading(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Text(
      label,
      style: GardenCardTheme.text.copyWith(
        fontSize: 13,
        height: 16 / 13,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _preference(
    String title,
    String subtitle,
    bool value,
    Future<void> Function(bool) update,
  ) => SwitchListTile(
    title: Text(title),
    subtitle: Text(subtitle),
    value: value,
    onChanged: _saving ? null : (next) => _save(() => update(next)),
    activeTrackColor: PlantyColors.figLeaf,
    activeThumbColor: Colors.white,
    inactiveTrackColor: PlantyColors.cardSurface,
    inactiveThumbColor: PlantyColors.mossGreen,
    trackOutlineColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? PlantyColors.figLeaf
          : PlantyColors.cardOutline,
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      backgroundColor: Colors.white,
      appBar: SubpageTopBar(
        title: 'Settings',
        onBack: () => Navigator.maybePop(context),
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: widget.session,
          builder: (context, _) {
            final session = widget.session;
            final settings = session.settings;
            return ListTileTheme(
              data: ListTileThemeData(
                shape: const RoundedRectangleBorder(
                  side: BorderSide(color: PlantyColors.cardOutline),
                ),
                tileColor: PlantyColors.cardSurface,
                minTileHeight: 70,
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 15,
                  end: 11,
                ),
                titleTextStyle: GardenCardTheme.text.copyWith(
                  fontSize: 16,
                  height: 24 / 16,
                ),
                subtitleTextStyle: GardenCardTheme.text.copyWith(
                  fontSize: 14,
                  height: 20 / 14,
                ),
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 44, 16, 24),
                children: [
                  _heading('NOTIFICATIONS'),
                  _preference(
                    'Watering reminders',
                    'Notify me when plants need water',
                    settings.wateringReminders,
                    (v) => session.updatePreferences(wateringReminders: v),
                  ),
                  const SizedBox(height: 10),
                  _preference(
                    'Weather alerts',
                    'Updates for outdoor conditions',
                    settings.weatherAlerts,
                    (v) => session.updatePreferences(weatherAlerts: v),
                  ),
                  const SizedBox(height: 10),
                  _preference(
                    'Daily care summary',
                    'Show a daily care overview',
                    settings.dailyCareSummary,
                    (v) => session.updatePreferences(dailyCareSummary: v),
                  ),
                  const SizedBox(height: 36),
                  _heading('ACCOUNT'),
                  ListTile(
                    title: const Text('Log out'),
                    subtitle: const Text('Sign out of Planty'),
                    onTap: _saving ? null : () => _save(session.logout),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}
