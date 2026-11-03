import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/widgets/empty_view.dart';
import 'package:rydr/core/widgets/location_pin.dart';
import 'package:rydr/core/widgets/location_pin_kind.dart';

import '../../helpers/pump_localized.dart';

void main() {
  testWidgets('EmptyView shows its title, message and action', (tester) async {
    await tester.pumpLocalized(
      Scaffold(
        body: EmptyView(
          icon: Icons.search_off,
          title: 'Nothing here',
          message: 'Try again later',
          action: TextButton(onPressed: () {}, child: const Text('Act')),
        ),
      ),
    );

    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.text('Try again later'), findsOneWidget);
    expect(find.text('Act'), findsOneWidget);
  });

  testWidgets('EmptyView has no overflow at 1.3 text scale', (tester) async {
    await tester.pumpLocalized(
      const Scaffold(
        body: EmptyView(
          icon: Icons.search_off,
          title: 'No places found for that search',
          message: 'Check the spelling or try a nearby landmark instead.',
        ),
      ),
      textScale: 1.3,
    );

    expect(tester.takeException(), isNull);
  });

  for (final kind in LocationPinKind.values) {
    testWidgets('LocationPin ${kind.name} renders in both themes', (
      tester,
    ) async {
      for (final dark in [false, true]) {
        await tester.pumpLocalized(
          Center(child: LocationPin(kind: kind)),
          dark: dark,
        );
        expect(find.byType(LocationPin), findsOneWidget);
        expect(
          tester.getSize(find.byType(LocationPin)),
          const Size(LocationPin.width, LocationPin.height),
        );
      }
    });
  }
}
