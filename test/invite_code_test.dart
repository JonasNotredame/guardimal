import 'package:flutter_test/flutter_test.dart';
import 'package:guardimal/features/household/household_repository.dart';

void main() {
  test('invite code has requested length and no ambiguous characters', () {
    var i = 0;
    final code = generateInviteCode((max) => i++ % max, length: 40);
    expect(code.length, 40);
    expect(code, isNot(matches(RegExp('[01OI]'))));
  });
}
