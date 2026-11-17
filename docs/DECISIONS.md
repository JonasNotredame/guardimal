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

## Comments, breeding, reminders (blocks 5-6)
- Comments: everyone with read access (incl. sitters) can post; owners or the author can delete.
- Breeding plan per kind: window (day/month, may cross new year), recurring check interval, note.
- Reminders are LOCAL notifications on owner devices only (09:00, 180-day horizon, max 40, inexact). Rescheduled when the app runs and after boot.
- Limitation: Spark plan has no Cloud Functions, so no server push. Owners are not notified of sitter comments or ticks while the app is closed. Future work.
- compileSdk = 37 and core library desugaring are required by flutter_local_notifications 23.

## Naming and inline kinds
- UI names: "Plaats" -> "Locatie" and "Hok" -> "Specifieke locatie" (EN: Location / Specific location). Code keeps place/hutch.
- Adding animals: the kind dropdown has a "+ Diersoort toevoegen" option that creates the kind inline (name only) and then adds the animals.

## Logo
- App icon: cartoon chicken on a plain grass field (`assets/icon/logo.svg`, rendered to `logo.png`). Generated with `dart run flutter_launcher_icons` (config in `flutter_launcher_icons.yaml`).

## Settings, dark mode, chat bubbles, big photos
- Household screen became **Instellingen**: account, appearance (auto/light/dark), language (nl/en), owner/sitter invites. Stored locally with `shared_preferences` (free).
- Comments are chat bubbles: own right in primary colour, others left with sender name.
- Photos on detail screens (location, specific location, kind) are a full-width 4:3 swipeable hero with page dots; empty state is a large tap-to-add tile.

## Eggs, broods, tiles, onboarding (2026-11-06)
- **Eggs are one doc per day** (`eggLogs/{yyyy-MM-dd}`, `count` via `FieldValue.increment`) so offline edits merge and year comparisons are cheap. Sitters may log eggs too. Totals per week/month/year are computed on the device.
- **Broods are separate from the kind's yearly breeding window** (`broods`: kindId, optional hutchId, start, end, eggs, note). Days is derived from start and end, both inclusive; the editor keeps days and end date in sync. Owners write, everyone reads.
- **Navigation**: tabs Vandaag, Locaties, Dieren, Eieren, Broeden. Instellingen moved to an icon on Vandaag.
- **Tiles**: locations, specific locations and kinds are shown as photo tiles with the animal count; summaries use stat tiles. Counts stay per specific location and kind, totals are summed.
- **Household name is no longer asked**: onboarding is a choice between new and join; the name defaults to the user's name and is not shown.
- **Info icons** explain that a location is the physical place or address and a specific location is e.g. the coop.
- **Multiple households per user** (e.g. grandma has her own and sits for ours): `users/{uid}` keeps `householdIds` (all) plus `householdId` (active). Joining with a code adds it and makes it active; Instellingen > Huishoudens switches or leaves (admins cannot leave). Existing accounts without `householdIds` still work. Households are named "Huishouden van {creator}".

## Geen info-icoontjes bij locaties; vraag "meerdere locaties?"
Bij de eerste locatie vragen we of er meerdere locaties zijn (uitleg staat in de vraag). Nee: automatisch locatie "Thuis" en meteen specifieke locaties toevoegen. Reden: info-icoontjes werden niet opgemerkt; een vraag stuurt de gebruiker rechtstreeks.

Bij "Nee" op de vraag naar meerdere locaties wordt een verborgen locatie (`single: true`) aangemaakt. De Locaties-tab toont dan direct de specifieke locaties, gewoon "locaties" genoemd.

De Locaties-tab toont altijd de specifieke locaties van het gekozen adres. Bij meerdere adressen staat in de header een dropdown om van adres te wisselen; extra adres toevoegen/bewerken kan via de icoontjes rechtsboven. Vervangt de aparte "single place"-weergave.

## Database changes must stay backward compatible
De eigenaar verstuurt updates via APK; oude data moet blijven werken. Daarom alleen additieve wijzigingen (optionele velden met default, nieuwe collecties), geen hernoemen/verwijderen/hertypen. Zie docs/GUIDELINES.md.

## Broeden simpel houden, "Dieren" i.p.v. "Diersoorten"
Broeden vraagt enkel een dier, een startdatum en een aantal dagen (einddatum wordt berekend). Locatie, aantal eieren en notitie staan niet meer in de editor (bestaande data blijft behouden). De UI noemt een soort gewoon "dier". Invoervelden in popups gebruiken `PickerField` en `StepperField` met het label in de rand.

## Vandaag en broeden vereenvoudigd
Vandaag toont twee tiles (eieren, broeden) en daaronder één sectie Taken met voortgang. Broeden heeft één plek: de Broeden-tab (Vandaag linkt ernaar). De oude broeiperiode-editor op het dier-detail is verwijderd; bestaande data en herinneringen blijven werken.

## Broedmachine-logboek en Activiteit
Nieuwe collectie `incubatorLogs` (alleen toevoegen/verwijderen door eigenaars, lezen door alle leden): volgestoken, gedraaid, water, temp/vochtigheid, uitgekomen, met datum en wie. Staat bovenaan de Broeden-tab. Het scherm Activiteit (icoon op Vandaag) toont dieren-wijzigingen en broedmachine-logs samen. Enkel additief, bestaande data blijft ongewijzigd.

## Eieren en broeden per adres, schoonmaken per locatie
Eieren houden naast het dagtotaal (`count`) een optionele map `byPlace` (adres-id) bij; eieren zonder adres (oudere data) tellen mee voor het eerste adres. Broed krijgt een optioneel `placeId` (oudere broedsels: adres van hun locatie, anders het eerste adres). Vandaag, Eieren en Broeden delen één adresdropdown bovenaan (verborgen bij één adres). Een locatie heeft een optioneel `lastCleaned`. Een locatie-specifiek voerschema staat ook bij het dier, naast het algemene; voerschema en "waar zitten ze" staan in kaarten. Alles additief. Swipen links/rechts wisselt van tab.

Dieren-tab, dierdetail (voerschema, waar zitten ze) en Vandaag volgen dezelfde adresdropdown; locaties tonen dan enkel hun naam. Verhuizen kan nog steeds naar elke locatie, ook op een ander adres (daar staat "adres › locatie"). De naam-logica zit op één plek: hutchDisplayName in hutch_picker.dart.

## Drinken apart van eten in het voerschema
Een voerschema heeft naast `food`/`amount`/`times` nu optioneel `drink` (tekst, bv. "vers water") en `drinkTimes` (eigen momenten). Elk drinkmoment heeft een eigen vinkje; de check-slot is `100 + index` zodat ze niet botsen met eten-slots (`0..n`). Enkel additief: oude plannen zonder deze velden werken ongewijzigd. Vandaag toont eten en drinken (💧) samen, gesorteerd op tijd.

## Voerschema: bereik kiezen in de editor
De voerschema-editor heeft een "Geldt voor"-keuze: "Alle locaties" (standaardplan van het dier) of één/meerdere locaties (een override per locatie, zelfde datamodel als voorheen). Een override die gelijk is aan het standaardplan wordt niet bewaard. Geen datamigratie nodig.

## Geschiedenis als icoon in de kop, overal
Elk overzichtsscherm heeft een history-icoon in de AppBar in plaats van een lijst of knop onderaan: Dieren en Locaties (tellingswijzigingen, gefilterd op het gekozen adres), Broeden (afgelopen broedperiodes), Eieren (totalen per dag/week/maand/jaar, met bewerken) en de Broedmachine (logboek). Dier- en locatiedetail deden dit al.

## Geschiedenis toont alle acties
De geschiedenis heet overal gewoon "Geschiedenis". Schoonmaken van een locatie wordt nu gelogd in de nieuwe collectie `cleanings` (additief, `lastCleaned` blijft bestaan) en verschijnt samen met aantalwijzigingen en afgevinkte voedermomenten in de geschiedenis van locaties en dier-/locatie-overzichten. Firestore-regels uitgebreid met `cleanings` (lezen: lid, schrijven: eigenaar).
