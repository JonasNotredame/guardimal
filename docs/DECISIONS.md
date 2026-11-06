# Decisions

Format: date, decision, reason. Newest at the bottom.

- 2026-11-06 **Flutter, Android only (sideload)**: the family uses Android. No store accounts or fees are needed in the beta.
- 2026-11-06 **Firebase Spark, no Cloud Storage**: cost must be €0. Cloud Storage needs a billing account, so photos are compressed (~150 KB) and stored in Firestore, max 5 per place, hutch, or kind.
- 2026-11-06 **Offline-first with Firestore persistence**: poor coverage on the farm.
- 2026-11-06 **Count changes as events**: two people editing offline never lose updates. Text fields use last-write-wins.
- 2026-11-06 **No map or GPS in v1**: words and photos are enough. A drawn layout and satellite map are future work.
- 2026-11-06 **Sitter is a role in the app, not a web link**: the beta sitter (family) installs the app. This keeps offline working. Sign-in by Google or email/password, by owner invite, limited to a date range.
- 2026-11-06 **All owners have equal rights**: the household creator is admin (remove owners, delete household).
- 2026-11-06 **Feeding plan per kind with per-hutch override**: a sitter walks hutch by hutch.
- 2026-11-06 **Dutch default, English supported**.
- 2026-11-06 **Project name is Guardimal**: renamed from farm-animal-manager. Android package is `nl.notredame.guardimal`.
- 2026-11-06 **Firebase project `guardimal-70ff8`**: Auth (Google + email\/password) enabled, Firestore `(default)` in eur3. Deny-all rules until the data model lands. Debug SHA-1 registered. Firebase client config is committed.
- 2026-11-06 **Households via invite codes**: `users/{uid}.householdId`, `households/{h}/members/{uid}` with role, `invites/{code}` for owner (reusable) and sitter (date range) codes. The owner code is stored in `households/{h}/ownerOnly/invite` so sitters can never read it. Membership is enforced by Firestore rules.
- 2026-11-06 **In-app title is "Guardimal"** in both languages.
- 2026-11-06 **Catalog data**: `households/{h}/{places,hutches,kinds}` (hutches carry `parentId` = place) and `households/{h}/photos` (`ownerId`, JPEG `Blob` ≤ 500 KB, resized to 1024 px at quality 70 by image_picker, max 5 per item enforced in the app). Owners write; sitters read only inside their date range (enforced in rules).
- 2026-11-06 **Writes are not awaited in the UI**: offline Firestore writes only complete after server acknowledgement, so awaiting would hang. Repositories fire and forget with error logging. Only onboarding (create/join household) requires a connection.
- 2026-11-06 **Deleting a place cascades** to its hutches and photos. When hutch-kind links exist they must be cascaded too.

## Counts via increments plus events
Counts live in `hutchKinds/{hutchId_kindId}` and change only through `FieldValue.increment`, so concurrent offline edits merge. Each change also writes an immutable `countEvents` doc (delta, reason, who, hutch/kind name snapshots) used for the history screen. Events survive deletes of hutches and kinds; links are removed in cascade.

## Feeding plans and daily check-offs
Plans live in `feedingPlans`: doc id = kind id (default) or `hutchId_kindId` (hutch override; wins when non-empty). A plan has food, amount, times (HH:mm) and notes. Each time is one tick per day in `feedingChecks/{date}_{linkId}_{slot}` with who ticked. Owners edit plans; every member who can read (sitters included) can tick and untick. The "Vandaag" tab is the first tab.
