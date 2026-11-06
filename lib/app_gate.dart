import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/auth/auth_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/household/home_screen.dart';
import 'features/household/household_repository.dart';
import 'features/household/onboarding_screen.dart';

class AppGate extends ConsumerWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    if (auth.isLoading) return const _Loading();
    if (auth.value == null) return const LoginScreen();

    final householdId = ref.watch(householdIdProvider);
    if (householdId.isLoading) return const _Loading();
    if (householdId.value == null) return const OnboardingScreen();

    final membership = ref.watch(membershipProvider);
    if (membership.isLoading) return const _Loading();
    return const HomeScreen();
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
