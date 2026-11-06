import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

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
    final household = ref.watch(householdProvider).value;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(household?.name ?? l10n.household),
        actions: [
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.signedInAs(user?.displayName ?? user?.email ?? ''),
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          Chip(
            label: Text(membership?.isOwner == true ? l10n.roleOwner : l10n.roleSitter),
          ),
          if (membership?.isOwner == true) ...[
            const SizedBox(height: 16),
            const _OwnerInviteCard(),
            const SizedBox(height: 12),
            const _SitterInviteCard(),
          ],
        ],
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
        SelectableText(code,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(letterSpacing: 4, fontFeatures: const [])),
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
            Text(l10n.ownerInviteCode, style: Theme.of(context).textTheme.titleMedium),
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
  DateTime _until = DateUtils.dateOnly(DateTime.now().add(const Duration(days: 7)));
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
    final until = _until.add(const Duration(days: 1)).subtract(const Duration(seconds: 1));
    await ref.read(householdRepositoryProvider).createSitterInvite(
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
            Text(l10n.createSitterInvite, style: Theme.of(context).textTheme.titleMedium),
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
