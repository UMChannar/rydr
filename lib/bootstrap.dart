import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:rydr/app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  LicenseRegistry.addLicense(() async* {
    final manropeLicense = await rootBundle.loadString(
      'assets/fonts/manrope/OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['Manrope'], manropeLicense);
  });

  runApp(const RydrApp());
}
