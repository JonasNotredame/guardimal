import '../../core/main_nav_bar.dart';

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/navigation.dart';
import '../../core/settings.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_repository.dart';
import 'household_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authStateProvider).value;
    final membership = ref.watch(membershipProvider).value;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);
    final isOwner = membership?.isOwner == true;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _Section(
            title: l10n.account,
            icon: Icons.person_outline,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.displayName ?? user?.email ?? '',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(isOwner ? l10n.roleOwner : l10n.roleSitter),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.logout),
                  label: Text(l10n.signOut),
                  onPressed: () => ref.read(authRepositoryProvider).signOut(),
                ),
              ],
            ),
          ),
          const _HouseholdsSection(),
          _Section(
            title: l10n.appearance,
            icon: Icons.palette_outlined,
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: const Icon(Icons.brightness_auto),
                    label: Text(l10n.themeSystem),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode),
                    label: Text(l10n.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode),
                    label: Text(l10n.themeDark),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (s) => notifier.setThemeMode(s.first),
              ),
            ),
          ),
          _Section(
            title: l10n.language,
            icon: Icons.language,
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'nl', label: Text(l10n.languageNl)),
                  ButtonSegment(value: 'en', label: Text(l10n.languageEn)),
                ],
                selected: {settings.language},
                onSelectionChanged: (s) => notifier.setLanguage(s.first),
              ),
            ),
          ),
          if (isOwner) ...[
            const _OwnerInviteCard(),
            const SizedBox(height: 12),
            const _SitterInviteCard(),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(title, style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 12),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CodeTile extends StatelessWidget {
  const _CodeTile({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        SelectableText(
          code,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(letterSpacing: 4, fontFeatures: const []),
        ),
        IconButton(
          tooltip: l10n.copy,
          icon: const Icon(Icons.copy),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: code));
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.copied)));
          },
        ),
      ],
    );
  }
}

class _OwnerInviteCard extends ConsumerWidget {
  const _OwnerInviteCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final code = ref.watch(ownerInviteCodeProvider).value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.ownerInviteCode,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.ownerInviteHint),
            const SizedBox(height: 8),
            if (code != null) _CodeTile(code: code),
          ],
        ),
      ),
    );
  }
}

class _SitterInviteCard extends ConsumerStatefulWidget {
  const _SitterInviteCard();

  @override
  ConsumerState<_SitterInviteCard> createState() => _SitterInviteCardState();
}

class _SitterInviteCardState extends ConsumerState<_SitterInviteCard> {
  DateTime _from = DateUtils.dateOnly(DateTime.now());
  DateTime _until = DateUtils.dateOnly(
    DateTime.now().add(const Duration(days: 7)),
  );
  String? _code;
  bool _busy = false;

  Future<void> _pick(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _from : _until,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
        if (_until.isBefore(_from)) _until = _from;
      } else {
        _until = picked.isBefore(_from) ? _from : picked;
      }
      _code = null;
    });
  }

  Future<void> _create() async {
    final user = ref.read(authStateProvider).value;
    final householdId = ref.read(householdIdProvider).value;
    if (user == null || householdId == null) return;
    setState(() => _busy = true);
    final code = generateInviteCode(Random.secure().nextInt);
    // The sitter may use the app until the end of the chosen day.
    final until = _until
        .add(const Duration(days: 1))
        .subtract(const Duration(seconds: 1));
    await ref
        .read(householdRepositoryProvider)
        .createSitterInvite(
          householdId: householdId,
          createdBy: user.uid,
          code: code,
          from: _from,
          until: until,
        );
    if (mounted) {
      setState(() {
        _code = code;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.createSitterInvite,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.sitterInviteHint),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => _pick(true),
                  child: Text('${l10n.from}: ${fmt.format(_from)}'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _pick(false),
                  child: Text('${l10n.until}: ${fmt.format(_until)}'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: _busy ? null : _create,
              child: Text(l10n.create),
            ),
            if (_code != null) ...[
              const SizedBox(height: 12),
              Text(l10n.sitterCode),
              _CodeTile(code: _code!),
            ],
          ],
        ),
      ),
    );
  }
}

class _HouseholdsSection extends ConsumerWidget {
  const _HouseholdsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ids = ref.watch(householdIdsProvider).value ?? const <String>[];
    final activeId = ref.watch(householdIdProvider).value;

    return _Section(
      title: l10n.householdsTitle,
      icon: Icons.home_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final id in ids)
            _HouseholdRow(id: id, active: id == activeId, allIds: ids),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.group_add_outlined),
            label: Text(l10n.joinAnotherHousehold),
            onPressed: () => _joinAnother(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _joinAnother(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    final code = TextEditingController();
    String? error;
    var busy = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          scrollable: true,
          title: Text(l10n.joinAnotherHousehold),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: code,
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l10n.inviteCode,
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (code.text.trim().isEmpty) return;
                      setState(() {
                        busy = true;
                        error = null;
                      });
                      try {
                        await ref
                            .read(householdRepositoryProvider)
                            .joinWithCode(user: user, code: code.text);
                        ref.read(tabIndexProvider.notifier).select(tabToday);
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      } on InviteNotFound {
                        setState(() {
                          busy = false;
                          error = l10n.invalidCode;
                        });
                      } catch (e) {
                        debugPrint('Join failed: $e');
                        setState(() {
                          busy = false;
                          error = l10n.errorGeneric;
                        });
                      }
                    },
              child: Text(l10n.join),
            ),
          ],
        ),
      ),
    );
  }
}

class _HouseholdRow extends ConsumerWidget {
  const _HouseholdRow({
    required this.id,
    required this.active,
    required this.allIds,
  });

  final String id;
  final bool active;
  final List<String> allIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authStateProvider).value;
    final household = ref.watch(householdByIdProvider(id)).value;
    final membership = ref.watch(membershipByIdProvider(id)).value;
    final name = household == null || household.name.isEmpty
        ? l10n.householdFallback
        : l10n.householdOf(household.name);
    final role = membership == null
        ? null
        : membership.isOwner
        ? l10n.roleOwner
        : l10n.roleSitter;
    final repo = ref.read(householdRepositoryProvider);
    final isAdmin = household != null && household.adminUid == user?.uid;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        active ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(name),
      subtitle: Text([?role, if (active) l10n.activeHousehold].join(' · ')),
      trailing: active || isAdmin || user == null
          ? null
          : IconButton(
              tooltip: l10n.leaveHousehold,
              icon: const Icon(Icons.logout),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    scrollable: true,
                    title: Text(l10n.leaveHouseholdTitle),
                    content: Text(l10n.leaveHouseholdBody),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: Text(l10n.cancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: Text(l10n.leaveHousehold),
                      ),
                    ],
                  ),
                );
                if (ok != true) return;
                final active = ref.read(householdIdProvider).value;
                await repo.leaveHousehold(
                  uid: user.uid,
                  householdId: id,
                  fallbackId: active,
                );
              },
            ),
      onTap: active || user == null
          ? null
          : () {
              repo.setActiveHousehold(user.uid, id);
              ref.read(tabIndexProvider.notifier).select(tabToday);
            },
    );
  }
}
