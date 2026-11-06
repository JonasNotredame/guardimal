# AGENTS.md

Instructions for AI agents (Copilot and others) and contributors working on this repo.

## Project
Guardimal: a shared-household Android app (Flutter + Firebase) to manage animals, hutches, feeding, and holiday handover. Read `DESIGN.md` first. It is the source of truth for scope.

## How to keep knowledge up to date
When the owner tells you something new, save it in the right place in the same change:
- Product scope, data model, or feature decisions → `DESIGN.md`. Move items between "v1" and "Future" as needed.
- A decision with its reason (why X over Y) → add an entry to `docs/DECISIONS.md`.
- Coding conventions or workflow rules → `docs/GUIDELINES.md`.
- Wording and UI text rules → `docs/GUIDELINES.md` (UI section).
- Unanswered questions → "Open points" in `DESIGN.md`. Remove them when answered.

Never leave a decision only in chat.

## Hard constraints
- Android only for the beta (sideloaded APK).
- Cost must stay €0: Firebase Spark plan only, no Cloud Storage, no paid services.
- Offline-first: every v1 feature must work offline and sync later.
- Dutch is the default UI language. English is also supported. No hard-coded UI strings.
- The sitter UI must be very simple (a child could use it).

## Workflow
- Small, focused commits. Do not commit secrets. keystores, service-account keys, and `.env` files stay out of git. `google-services.json` and `firebase_options.dart` hold public client identifiers and are committed (the repo is private; security comes from Firestore rules).
- Run `flutter analyze` and `flutter test` before committing.
- Ask the owner before changing scope or adding dependencies with a cost.

- Database changes must be backward compatible with existing data (additive only), see `docs/GUIDELINES.md` "Data compatibility".
