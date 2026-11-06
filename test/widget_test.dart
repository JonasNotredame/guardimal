import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardimal/features/auth/auth_repository.dart';
import 'package:guardimal/features/auth/login_screen.dart';
import 'package:guardimal/l10n/app_localizations.dart';

void main() {
  testWidgets('login screen shows Dutch texts by default', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authStateProvider.overrideWith((ref) => Stream.value(null))],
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
}
