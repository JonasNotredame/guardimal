import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_repository.dart';
import 'catalog_repository.dart';

class PhotoStrip extends ConsumerWidget {
  const PhotoStrip({super.key, required this.ownerId});

  final String ownerId;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: Text(l10n.takePhoto),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.chooseFromGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 70,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid != null) {
      ref.read(catalogRepositoryProvider)?.addPhoto(ownerId, bytes, uid);
    }
  }

  void _open(BuildContext context, WidgetRef ref, Photo photo, bool canEdit) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InteractiveViewer(child: Image.memory(photo.bytes)),
            OverflowBar(
              children: [
                if (canEdit)
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l10n.delete),
                    onPressed: () {
                      ref
                          .read(catalogRepositoryProvider)
                          ?.deletePhoto(photo.id);
                      Navigator.pop(dialogContext);
                    },
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(l10n.close),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final photos = ref.watch(photosProvider(ownerId)).value ?? const <Photo>[];
    final canEdit = ref.watch(canEditProvider);
    final canAdd = canEdit && photos.length < maxPhotosPerItem;
    final scheme = Theme.of(context).colorScheme;

    if (photos.isEmpty && !canAdd) return const SizedBox.shrink();

    final addButton = FilledButton.tonalIcon(
      onPressed: () => _add(context, ref),
      icon: const Icon(Icons.add_a_photo_outlined),
      label: Text(l10n.photoCount(photos.length, maxPhotosPerItem)),
    );

    if (photos.isEmpty) {
      return InkWell(
        onTap: () => _add(context, ref),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 200,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_a_photo_outlined, size: 40, color: scheme.primary),
              const SizedBox(height: 8),
              Text(l10n.photoCount(0, maxPhotosPerItem)),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Hero(
          photos: photos,
          onTap: (photo) => _open(context, ref, photo, canEdit),
        ),
        if (canAdd)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: addButton,
            ),
          ),
      ],
    );
  }
}

class _Hero extends StatefulWidget {
  const _Hero({required this.photos, required this.onTap});

  final List<Photo> photos;
  final void Function(Photo) onTap;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              itemCount: photos.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => widget.onTap(photos[i]),
                child: Image.memory(
                  photos[i].bytes,
                  fit: BoxFit.cover,
                  cacheWidth: 1024,
                  gaplessPlayback: true,
                ),
              ),
            ),
            if (photos.length > 1)
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < photos.length; i++)
                      Container(
                        width: i == _page ? 18 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: i == _page ? 1 : .6,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
