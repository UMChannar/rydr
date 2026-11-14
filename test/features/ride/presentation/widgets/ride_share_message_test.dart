import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_share_message.dart';
import 'package:rydr/l10n/app_localizations_en.dart';

import '../../../profile/profile_fixtures.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('names the driver, car, plate and both ends', () {
    expect(
      l10n.rideShareText(
        pickupName: 'Centaurus Mall',
        dropoffName: 'Faisal Mosque',
        driver: sampleDriverPublicProfile,
      ),
      "I'm on a Rydr trip with Bilal Raza in a Suzuki Cultus "
      '(ICT / AKD 305) from Centaurus Mall to Faisal Mosque.',
    );
  });

  test('without the driver card it names only the two ends', () {
    expect(
      l10n.rideShareText(
        pickupName: 'Centaurus Mall',
        dropoffName: 'Faisal Mosque',
      ),
      "I'm on a Rydr trip from Centaurus Mall to Faisal Mosque.",
    );
  });
}
