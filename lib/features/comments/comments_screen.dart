import '../../core/main_nav_bar.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../animals/animals_widgets.dart';
import '../auth/auth_repository.dart';
import '../catalog/catalog_repository.dart';
import 'comments_repository.dart';

class CommentsScreen extends ConsumerStatefulWidget {
  const CommentsScreen({super.key});

  @override
  ConsumerState<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends ConsumerState<CommentsScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final actor = currentActor(ref);
    if (actor == null || _text.text.trim().isEmpty) return;
    ref.read(commentsRepositoryProvider)?.add(_text.text, actor);
    _text.clear();
  }

  Future<void> _confirmDelete(Comment c) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        content: Text(c.text, maxLines: 4, overflow: TextOverflow.ellipsis),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true) ref.read(commentsRepositoryProvider)?.delete(c.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final comments = ref.watch(commentsProvider).value ?? const <Comment>[];
    final canEdit = ref.watch(canEditProvider);
    final myUid = ref.watch(authStateProvider).value?.uid;
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toString())
        .add_Hm();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.comments)),
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      body: Column(
        children: [
          Expanded(
            child: comments.isEmpty
                ? Center(child: Text(l10n.noCommentsYet))
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    itemCount: comments.length,
                    itemBuilder: (context, i) {
                      final c = comments[i];
                      final mine = c.byUid == myUid;
                      return _Bubble(
                        comment: c,
                        mine: mine,
                        time: fmt.format(c.createdAt),
                        onLongPress: (mine || canEdit)
                            ? () => _confirmDelete(c)
                            : null,
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: l10n.writeComment,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    icon: const Icon(Icons.send),
                    onPressed: _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.comment,
    required this.mine,
    required this.time,
    required this.onLongPress,
  });

  final Comment comment;
  final bool mine;
  final String time;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const big = Radius.circular(20);
    const small = Radius.circular(4);
    final textColor = mine ? scheme.onPrimary : scheme.onSurface;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Material(
            color: mine ? scheme.primary : scheme.surfaceContainerLowest,
            elevation: mine ? 0 : 1,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.only(
              topLeft: big,
              topRight: big,
              bottomLeft: mine ? big : small,
              bottomRight: mine ? small : big,
            ),
            child: InkWell(
              onLongPress: onLongPress,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!mine)
                      Text(
                        comment.byName,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: scheme.primary,
                        ),
                      ),
                    Text(
                      comment.text,
                      style: TextStyle(fontSize: 16, color: textColor),
                    ),
                    const SizedBox(height: 2),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        time,
                        style: TextStyle(
                          fontSize: 11,
                          color: textColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
