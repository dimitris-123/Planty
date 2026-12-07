import 'package:material_ui/material_ui.dart';

/// The icons in Planty's Figma Atoms collection.
enum PlantyIcon {
  calendarMonth.asset('assets/icons/calendar_month.png'),
  psychiatry.asset('assets/icons/psychiatry.png'),
  home.asset('assets/icons/home.png'),
  lightMode.asset('assets/icons/light_mode.png'),
  brightness5.asset('assets/icons/brightness_5.png'),
  lightGroup.asset('assets/icons/light_group.png'),
  priority.asset('assets/icons/priority.png'),
  notifications.asset('assets/icons/notifications.png'),
  rocketLaunch.asset('assets/icons/rocket_launch.png'),
  waterDrop.asset('assets/icons/water_drop.png'),
  spa.asset('assets/icons/spa.png'),
  rainy.asset('assets/icons/rainy.png'),
  sunny.asset('assets/icons/sunny.png'),
  air.asset('assets/icons/air.png'),
  darkMode.asset('assets/icons/dark_mode.png'),
  wbIncandescent.asset('assets/icons/wb_incandescent.png'),
  partlyCloudyDay.asset('assets/icons/partly_cloudy_day.png'),
  deviceThermostat.material(Icons.device_thermostat),
  acUnit.material(Icons.ac_unit_rounded),
  person.asset('assets/icons/person.png'),
  photoCamera.asset('assets/icons/photo_camera.png'),
  openInFull.asset('assets/icons/open_in_full.png'),
  energySavingsLeaf.asset('assets/icons/energy_savings_leaf.png'),
  imagesmode.asset('assets/icons/imagesmode.png'),
  addAPhoto.asset('assets/icons/add_a_photo.png'),
  exposurePlus1.asset('assets/icons/exposure_plus_1.png'),
  moreVert.asset('assets/icons/more_vert.png'),
  arrowRightAlt.asset('assets/icons/arrow_right_alt.png'),
  localFireDepartment.asset('assets/icons/local_fire_department.png'),
  edit.asset('assets/icons/edit.png');

  const PlantyIcon.asset(String path) : assetPath = path, glyph = null;
  const PlantyIcon.material(IconData icon) : glyph = icon, assetPath = null;

  final String? assetPath;
  final IconData? glyph;

  Widget build({double? size, Color? color, String? semanticLabel}) {
    if (glyph case final icon?) {
      return Icon(icon, size: size, color: color, semanticLabel: semanticLabel);
    }
    return ImageIcon(
      AssetImage(assetPath!),
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
