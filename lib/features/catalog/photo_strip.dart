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
    final file = await ImagePicker()
        .pickImage(source: source, maxWidth: 1024, maxHeight: 1024, imageQuality: 70);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid != null) ref.read(catalogRepositoryProvider)?.addPhoto(ownerId, bytes, uid);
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
                      ref.read(catalogRepositoryProvider)?.deletePhoto(photo.id);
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

    if (photos.isEmpty && !canAdd) return const SizedBox.shrink();

    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final photo in photos)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => _open(context, ref, photo, canEdit),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(photo.bytes,
                      width: 110, height: 110, fit: BoxFit.cover, cacheWidth: 330),
                ),
              ),
            ),
          if (canAdd)
            InkWell(
              onTap: () => _add(context, ref),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).colorScheme.outline),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_a_photo_outlined),
                    const SizedBox(height: 4),
                    Text(l10n.photoCount(photos.length, maxPhotosPerItem),
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
