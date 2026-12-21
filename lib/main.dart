import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    for (final entry in const {
      'Mountains of Christmas': 'assets/fonts/MountainsOfChristmas-LICENSE.txt',
      'Berkshire Swash': 'assets/fonts/BerkshireSwash-OFL.txt',
      'Cinzel Decorative': 'assets/fonts/CinzelDecorative-OFL.txt',
    }.entries) {
      yield LicenseEntryWithLineBreaks([
        entry.key,
      ], await rootBundle.loadString(entry.value));
    }
  });
  runApp(const PhotoStripApp());
}
