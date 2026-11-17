import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_repository.dart';
import 'household_repository.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _code = TextEditingController();
  bool _busy = false;
  bool _joining = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    try {
      await action();
    } on InviteNotFound {
      if (mounted) setState(() => _error = l10n.invalidCode);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authStateProvider).value;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: user == null
            ? const SizedBox.shrink()
            : ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    l10n.onboardingTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  if (!_joining) ...[
                    _ChoiceTile(
                      icon: Icons.add_home_outlined,
                      title: l10n.createHouseholdTitle,
                      subtitle: l10n.createHouseholdSub,
                      onTap: _busy
                          ? null
                          : () => _run(
                              () => ref
                                  .read(householdRepositoryProvider)
                                  .createHousehold(
                                    user: user,
                                    householdName: _defaultName(user),
                                    ownerCode: generateInviteCode(
                                      Random.secure().nextInt,
                                    ),
                                  ),
                            ),
                    ),
                    const SizedBox(height: 12),
                    _ChoiceTile(
                      icon: Icons.group_add_outlined,
                      title: l10n.joinHouseholdTitle,
                      subtitle: l10n.joinHouseholdSub,
                      onTap: _busy
                          ? null
                          : () => setState(() => _joining = true),
                    ),
                  ] else ...[
                    Text(
                      l10n.joinHouseholdTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _code,
                      autofocus: true,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(labelText: l10n.inviteCode),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _busy
                          ? null
                          : () {
                              if (_code.text.trim().isEmpty) return;
                              _run(
                                () => ref
                                    .read(householdRepositoryProvider)
                                    .joinWithCode(user: user, code: _code.text),
                              );
                            },
                      child: Text(l10n.join),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _joining = false;
                              _error = null;
                            }),
                      child: Text(l10n.back),
                    ),
                  ],
                  if (_busy) ...[
                    const SizedBox(height: 16),
                    const Center(child: CircularProgressIndicator()),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

String _defaultName(User user) {
  final name = user.displayName;
  if (name != null && name.isNotEmpty) return name;
  return user.email ?? '';
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 40, color: theme.colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(subtitle, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
