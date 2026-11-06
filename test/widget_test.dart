import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farm_animal_manager/main.dart';

void main() {
  testWidgets('shows Dutch welcome text by default', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FarmApp()));
    await tester.pumpAndSettle();
    expect(find.text('Dierenbeheer'), findsOneWidget);
    expect(find.text('Welkom op de boerderij'), findsOneWidget);
  });
}
