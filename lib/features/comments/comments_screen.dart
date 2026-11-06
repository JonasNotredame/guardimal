import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../animals/animals_widgets.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final comments = ref.watch(commentsProvider).value ?? const <Comment>[];
    final canEdit = ref.watch(canEditProvider);
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toString()).add_Hm();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.comments)),
      body: Column(
        children: [
          Expanded(
            child: comments.isEmpty
                ? Center(child: Text(l10n.noCommentsYet))
                : ListView(
                    children: [
                      for (final c in comments)
                        ListTile(
                          title: Text(c.text),
                          subtitle: Text('${c.byName} · ${fmt.format(c.createdAt)}'),
                          trailing: canEdit
                              ? IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () =>
                                      ref.read(commentsRepositoryProvider)?.delete(c.id),
                                )
                              : null,
                        ),
                    ],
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
                        hintText: l10n.writeComment,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(icon: const Icon(Icons.send), onPressed: _send),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
