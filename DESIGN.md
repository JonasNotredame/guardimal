# Guardimal: Design (v0.1, beta)

## Goal
A shared household app for managing the animals on a family farm and garden. It shows what animals live where, how many there are, and how and when they are fed. It makes handing over care to a sitter (for example grandma) during a holiday easy.

## Users and roles
- **Household**: one shared space, created by the first owner (admin).
- **Owner** (mother, father, brother): full edit rights, all equal. The creator is the admin and can remove owners or delete the household.
- **Sitter** (for example grandma): read-only plus comments and the "Done ✓" check-off. Access is limited to a date range set by an owner. The UI is very simple, so a child could use it.
- Sign-in: Google first, plus email/password as an option. Because the data lives in the cloud, a new phone only needs a sign-in to restore everything.

## Platform and stack
- **Android only** for the beta, installed by sideloading the APK (developer mode). No web page and no app store for now.
- **Flutter** (Dart), Material 3.
- **Firebase**, free Spark plan, no cost:
  - Auth (Google and email/password)
  - Firestore, with offline persistence and sync
  - FCM for push notifications (owners only)
  - No Cloud Storage. Photos are compressed on the phone (about 150 KB) and stored in Firestore.
- The UI language is Dutch by default, with English possible (i18n from day one).
- Budget: €0.

## Offline
The app works fully offline: setup, counts, feeding check-offs, and photos. Changes sync when a connection returns.
- Count changes are stored as events (+/−) and summed, so nothing is lost when two people edit offline.
- Text fields use last-write-wins.

## Data model
Place → Hutch → (Kind + count)

- **Place**: for example "Garden" or "Farm". A household has several. It has a name, a description, and up to 5 photos.
- **Hutch** (location inside a place): a name, a description, and up to 5 photos.
- **Kind**: a species or type, created once (for example "Chicken"). It has a name and up to 5 photos. It also holds:
  - the default feeding plan
  - breeding info, set by the owner on creation or edit: a yearly window plus a check interval, with a reminder
- **HutchKind** (link): a kind in a hutch, with a count. Many-to-many: a hutch has several kinds, and a kind can live in several hutches. It holds the optional feeding plan that overrides the kind's default for this hutch.
- **Individual animal** (optional, for special animals such as a named horse): linked to a kind and a hutch, with a name, notes, and photos. Not in the first version.
- **Feeding plan**: food, amount, times or recurrence, optional drink with its own times (e.g. water in the evening), notes (medication, "no bread").
- **FeedingCheck**: one per HutchKind per day, with who ticked it and when.
- **CountEvent**: the history log. It records who changed a count, the delta, a reason (born, died, sold, bought, moved, other), and a timestamp.
- **Comment**: attached to a hutch or kind, by an owner or sitter.
- **EggLog**: one per day with a count (increments), for the whole household, plus an optional `byPlace` map with the part collected per address. Everyone who can read may change it.
- **Brood**: a real brooding period for a kind (optional address, optional egg count): a start date and an end date (days is derived, both ends inclusive). The yearly breeding window on a kind stays as a reminder schedule.
- **SitterAccess**: a sitter, a start date, and an end date.

## Features by version

### v1 (beta)
- Google and email/password sign-in, plus household invites for owners and sitters
- Create places, hutches, and kinds with up to 5 photos each, offline
- Add a kind with a count to a hutch, adjust it with +/−, and move animals between hutches
- Feeding plans (kind default, hutch override) and a daily "Done ✓" check-off with who did it
- Breeding window and interval per kind, with push reminders to owners
- History log for count changes
- Sitter role: a "today" screen by hutch, with the feeding list, a large Done ✓ button, and comments. Owners are notified of new comments.
- Today screen also shows tasks done, eggs today and the animals brooding now (day X of Y)
- Egg collecting: a daily counter, totals for week, month and year, the same day last year, and an overview by day, week, month or year (past days can be corrected)
- Brooding overview: all periods (now, planned, finished) with day X of Y, start/end date or number of days
- Totals of animals per location, specific location and kind; locations and kinds are shown as tiles
- Onboarding asks only "new household" or "join"; the household name is not asked
- A person can belong to several households (for example an owner of their own household who is also a sitter elsewhere) and switch between them in Settings
- Dutch and English

### Future
- A drawn layout of places (movable hutch boxes), and later a satellite map
- Individual animals, health and vet records, one-off breeding events with expected dates
- A printable holiday sheet (PDF)
- Push notifications for sitters
- iPhone support or a web page for sitters
- Different roles and permissions among owners

## Decisions deliberately left out
- GPS and map: not needed without a real map.
- Cloud Storage: avoided to keep the cost at zero.

## Open points
- None. The sitter signs in with Google or email/password, by owner invite. The repo is private: `guardimal`.

See `AGENTS.md` for how decisions are recorded, `docs/DECISIONS.md` for the reasons, and `docs/GUIDELINES.md` for conventions.

- v1: broedmachine-logboek (Broeden-tab) en Activiteit-overzicht (Vandaag).
