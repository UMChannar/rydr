import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/l10n/app_localizations.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.light(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('shows the label and fires onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(AppButton(label: 'Go', onPressed: () => taps++)),
    );

    await tester.tap(find.text('Go'));

    expect(taps, 1);
  });

  testWidgets('loading shows a spinner and ignores taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(AppButton(label: 'Go', isLoading: true, onPressed: () => taps++)),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Go'), findsNothing);
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('null onPressed disables the button', (tester) async {
    await tester.pumpWidget(
      _host(const AppButton(label: 'Go', onPressed: null)),
    );

    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('shows the trailing icon', (tester) async {
    await tester.pumpWidget(
      _host(
        AppButton(
          label: 'Go',
          onPressed: () {},
          trailingIcon: Icons.arrow_forward,
        ),
      ),
    );

    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
  });

  test('spinner colour contrasts with the enabled button in both themes', () {
    double ratio(Color a, Color b) {
      final la = a.computeLuminance() + 0.05;
      final lb = b.computeLuminance() + 0.05;
      return la > lb ? la / lb : lb / la;
    }

    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final cs = theme.colorScheme;
      expect(ratio(cs.onPrimary, cs.primary), greaterThanOrEqualTo(3));
    }
  });
}
