import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/onboarding/presentation/widgets/role_option_card.dart';

import '../../../../helpers/contrast.dart';
import '../../../../helpers/pump_localized.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('unselected icon reads against its tile, dark=$dark', (
      tester,
    ) async {
      await tester.pumpLocalized(
        Scaffold(
          body: RoleOptionCard(
            icon: Icons.person,
            title: 'Rider',
            body: 'Book rides',
            selected: false,
            onTap: () {},
          ),
        ),
        dark: dark,
      );
      await tester.pumpAndSettle();

      final icon = tester.widget<Icon>(find.byIcon(Icons.person));
      final tile = tester.widget<Container>(
        find
            .ancestor(
              of: find.byIcon(Icons.person),
              matching: find.byType(Container),
            )
            .first,
      );
      final tileColor = (tile.decoration! as BoxDecoration).color!;

      expect(
        contrastRatio(icon.color!, tileColor),
        greaterThanOrEqualTo(3),
      );
    });
  }
}
