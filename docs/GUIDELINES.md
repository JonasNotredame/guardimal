# Guidelines

## Code
- Flutter stable, Dart null safety, Material 3.
- Structure by feature: `lib/features/<feature>/{data,domain,presentation}`, shared code in `lib/core`.
- State management: Riverpod.
- Data access only through repositories. UI never calls Firestore directly.
- Never `await` Firestore writes in UI code (they hang offline); fire and forget with error logging.
- Models are immutable. Count changes are always written as `CountEvent`s, never by overwriting a number.
- Lint with `flutter analyze`. Add tests for domain logic (count sums, feeding checks, breeding reminders).
- Comments only where the code needs clarification.

## Offline
- Enable Firestore persistence. Every write must work without a connection.
- Photos are resized and compressed on the device before saving. Reject more than 5 per entity.

## UI
- Text comes from localisation files (`lib/l10n`, `app_nl.arb` is the default, `app_en.arb`). No hard-coded strings.
- Owner UI: efficient and clear. Sitter UI: very simple, large buttons, one screen for "today", few words, no menus.
- Always show a hutch photo next to its name so it is recognisable.

## Security and privacy
- Firestore rules: only household members can read or write that household's data. Sitters can only read, comment, and write feeding checks, and only within their date range.
- No secrets in git: keystores, service-account keys, `.env`. Firebase client config (`google-services.json`, `firebase_options.dart`) is committed.

## Process
- Record new decisions in `docs/DECISIONS.md` and scope changes in `DESIGN.md`.

## Buttons
- Enabled buttons must never look disabled: the theme (`_buildTheme` in `lib/main.dart`) gives filled, tonal, icon and FAB buttons a solid primary fill; disabled ones are grey. Don't use pale container colors for tappable controls.

## Look and feel
- Warm cream background, white rounded cards, fresh green primary, sunny yellow accent. Calm: no loud circles around controls. Feeding ticks are plain checkboxes.
- Buttons are rounded rectangles of normal size; icon buttons stay plain. Theme lives in `lib/core/theme.dart`.
- Vandaag cards open the animal screen (`ItemDetailScreen`); tasks are ticked on Vandaag only.
- Detail screens are built from the shared `SectionCard` (icon + title), `RowTile` (rounded row, chevron when tappable) and `ActionBar`/`ActionTile` (visible actions) in `lib/core/widgets.dart`. Reuse them instead of styling per screen.
- Work in tiles: photo tiles for lists (`ItemTile`) and `StatTile`/`TileGrid` for summaries (`lib/core/widgets.dart`). Use `InfoButton` to explain terms that may be unclear.

## Data compatibility
- Apps in the field hold old data and an older APK may run next to a newer one. Never change the database in a way that breaks old data or old app versions.
- Only additive changes: new optional fields with a safe default when missing, new collections. Never rename or remove fields or collections, never change the type or meaning of existing fields, never require a migration.
- Firestore rules may only be loosened or extended, never tightened for existing data or paths.
- Test new code against documents that lack the new fields.
