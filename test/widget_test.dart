import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardimal/features/auth/auth_repository.dart';
import 'package:guardimal/features/auth/login_screen.dart';
import 'package:guardimal/features/incubator/incubator_repository.dart';
import 'package:guardimal/features/incubator/incubator_widgets.dart';
import 'package:guardimal/l10n/app_localizations.dart';

void main() {
  testWidgets('login screen shows Dutch texts by default', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: MaterialApp(
          locale: const Locale('nl'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Verder met Google'), findsOneWidget);
    expect(find.text('Inloggen'), findsOneWidget);
  });

  test('incubator fills add up until it is empty', () {
    IncubatorLog log(IncubatorAction a, int day, int eggs) => IncubatorLog(
      id: '$a$day',
      action: a,
      at: DateTime(2026, 1, day),
      byName: 'x',
      eggs: eggs,
    );
    final logs = [
      log(IncubatorAction.filled, 1, 3),
      log(IncubatorAction.filled, 2, 4),
      log(IncubatorAction.hatched, 3, 2),
    ];
    expect(incubatorTotals(logs), (inside: 5, hatched: 2));
    logs.add(log(IncubatorAction.hatched, 4, 5));
    logs.add(log(IncubatorAction.filled, 5, 6));
    expect(incubatorTotals(logs), (inside: 6, hatched: 0));
  });
}
