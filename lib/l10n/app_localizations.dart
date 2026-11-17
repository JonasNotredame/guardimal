import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_nl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('nl'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In nl, this message translates to:
  /// **'Guardimal'**
  String get appTitle;

  /// No description provided for @welcome.
  ///
  /// In nl, this message translates to:
  /// **'Welkom op de boerderij'**
  String get welcome;

  /// No description provided for @places.
  ///
  /// In nl, this message translates to:
  /// **'Locaties'**
  String get places;

  /// No description provided for @hutches.
  ///
  /// In nl, this message translates to:
  /// **'Specifieke locaties'**
  String get hutches;

  /// No description provided for @animalKinds.
  ///
  /// In nl, this message translates to:
  /// **'Dieren'**
  String get animalKinds;

  /// No description provided for @today.
  ///
  /// In nl, this message translates to:
  /// **'Vandaag'**
  String get today;

  /// No description provided for @signInTitle.
  ///
  /// In nl, this message translates to:
  /// **'Inloggen'**
  String get signInTitle;

  /// No description provided for @signInWithGoogle.
  ///
  /// In nl, this message translates to:
  /// **'Verder met Google'**
  String get signInWithGoogle;

  /// No description provided for @orWithEmail.
  ///
  /// In nl, this message translates to:
  /// **'of met e-mail'**
  String get orWithEmail;

  /// No description provided for @name.
  ///
  /// In nl, this message translates to:
  /// **'Naam'**
  String get name;

  /// No description provided for @email.
  ///
  /// In nl, this message translates to:
  /// **'E-mailadres'**
  String get email;

  /// No description provided for @password.
  ///
  /// In nl, this message translates to:
  /// **'Wachtwoord'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In nl, this message translates to:
  /// **'Inloggen'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In nl, this message translates to:
  /// **'Account maken'**
  String get createAccount;

  /// No description provided for @noAccountYet.
  ///
  /// In nl, this message translates to:
  /// **'Nog geen account? Maak er een'**
  String get noAccountYet;

  /// No description provided for @haveAccount.
  ///
  /// In nl, this message translates to:
  /// **'Al een account? Log in'**
  String get haveAccount;

  /// No description provided for @signOut.
  ///
  /// In nl, this message translates to:
  /// **'Uitloggen'**
  String get signOut;

  /// No description provided for @errorGeneric.
  ///
  /// In nl, this message translates to:
  /// **'Er ging iets mis. Probeer het opnieuw.'**
  String get errorGeneric;

  /// No description provided for @errorFieldRequired.
  ///
  /// In nl, this message translates to:
  /// **'Vul dit veld in'**
  String get errorFieldRequired;

  /// No description provided for @errorPasswordShort.
  ///
  /// In nl, this message translates to:
  /// **'Minimaal 6 tekens'**
  String get errorPasswordShort;

  /// No description provided for @onboardingTitle.
  ///
  /// In nl, this message translates to:
  /// **'Welkom! Wat wil je doen?'**
  String get onboardingTitle;

  /// No description provided for @createHouseholdTitle.
  ///
  /// In nl, this message translates to:
  /// **'Nieuw huishouden starten'**
  String get createHouseholdTitle;

  /// No description provided for @createHouseholdSub.
  ///
  /// In nl, this message translates to:
  /// **'Ik begin zelf met een nieuwe boerderij'**
  String get createHouseholdSub;

  /// No description provided for @joinHouseholdTitle.
  ///
  /// In nl, this message translates to:
  /// **'Deelnemen aan een bestaand huishouden'**
  String get joinHouseholdTitle;

  /// No description provided for @joinHouseholdSub.
  ///
  /// In nl, this message translates to:
  /// **'Ik heb een uitnodigingscode gekregen'**
  String get joinHouseholdSub;

  /// No description provided for @back.
  ///
  /// In nl, this message translates to:
  /// **'Terug'**
  String get back;

  /// No description provided for @infoTooltip.
  ///
  /// In nl, this message translates to:
  /// **'Uitleg'**
  String get infoTooltip;

  /// No description provided for @placeInfo.
  ///
  /// In nl, this message translates to:
  /// **'Een locatie is de fysieke plek of het adres, bijvoorbeeld de tuin, de boerderij of het huis van opa.'**
  String get placeInfo;

  /// No description provided for @hutchInfo.
  ///
  /// In nl, this message translates to:
  /// **'Een specifieke locatie is de plek binnen een locatie waar de dieren zitten, bijvoorbeeld het kippenhok, de stal of de weide.'**
  String get hutchInfo;

  /// No description provided for @totalAnimals.
  ///
  /// In nl, this message translates to:
  /// **'Totaal aantal dieren'**
  String get totalAnimals;

  /// No description provided for @eggs.
  ///
  /// In nl, this message translates to:
  /// **'Eieren'**
  String get eggs;

  /// No description provided for @eggsToday.
  ///
  /// In nl, this message translates to:
  /// **'Vandaag geraapt'**
  String get eggsToday;

  /// No description provided for @eggsThisWeek.
  ///
  /// In nl, this message translates to:
  /// **'Deze week'**
  String get eggsThisWeek;

  /// No description provided for @eggsThisMonth.
  ///
  /// In nl, this message translates to:
  /// **'Deze maand'**
  String get eggsThisMonth;

  /// No description provided for @eggsThisYear.
  ///
  /// In nl, this message translates to:
  /// **'Dit jaar'**
  String get eggsThisYear;

  /// No description provided for @eggsSameDayLastYear.
  ///
  /// In nl, this message translates to:
  /// **'Zelfde dag vorig jaar'**
  String get eggsSameDayLastYear;

  /// No description provided for @eggsSameWeekLastYear.
  ///
  /// In nl, this message translates to:
  /// **'Zelfde week vorig jaar'**
  String get eggsSameWeekLastYear;

  /// No description provided for @eggsSameMonthLastYear.
  ///
  /// In nl, this message translates to:
  /// **'Zelfde maand vorig jaar'**
  String get eggsSameMonthLastYear;

  /// No description provided for @eggsLastYear.
  ///
  /// In nl, this message translates to:
  /// **'Vorig jaar in totaal'**
  String get eggsLastYear;

  /// No description provided for @eggsOverview.
  ///
  /// In nl, this message translates to:
  /// **'Overzicht'**
  String get eggsOverview;

  /// No description provided for @periodDay.
  ///
  /// In nl, this message translates to:
  /// **'Dag'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In nl, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In nl, this message translates to:
  /// **'Maand'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In nl, this message translates to:
  /// **'Jaar'**
  String get periodYear;

  /// No description provided for @eggsCount.
  ///
  /// In nl, this message translates to:
  /// **'{count, plural, =1{1 ei} other{{count} eieren}}'**
  String eggsCount(int count);

  /// No description provided for @weekLabel.
  ///
  /// In nl, this message translates to:
  /// **'Week {week}'**
  String weekLabel(int week);

  /// No description provided for @noEggsYet.
  ///
  /// In nl, this message translates to:
  /// **'Nog geen eieren bijgehouden.'**
  String get noEggsYet;

  /// No description provided for @editEggs.
  ///
  /// In nl, this message translates to:
  /// **'Aantal eieren aanpassen'**
  String get editEggs;

  /// No description provided for @addEgg.
  ///
  /// In nl, this message translates to:
  /// **'Een ei erbij'**
  String get addEgg;

  /// No description provided for @removeEgg.
  ///
  /// In nl, this message translates to:
  /// **'Een ei eraf'**
  String get removeEgg;

  /// No description provided for @brooding.
  ///
  /// In nl, this message translates to:
  /// **'Broeden'**
  String get brooding;

  /// No description provided for @addBrood.
  ///
  /// In nl, this message translates to:
  /// **'Broedperiode toevoegen'**
  String get addBrood;

  /// No description provided for @editBrood.
  ///
  /// In nl, this message translates to:
  /// **'Broedperiode aanpassen'**
  String get editBrood;

  /// No description provided for @broodingNow.
  ///
  /// In nl, this message translates to:
  /// **'Nu aan het broeden'**
  String get broodingNow;

  /// No description provided for @broodingPlanned.
  ///
  /// In nl, this message translates to:
  /// **'Gepland'**
  String get broodingPlanned;

  /// No description provided for @broodingFinished.
  ///
  /// In nl, this message translates to:
  /// **'Afgelopen'**
  String get broodingFinished;

  /// No description provided for @noBroodsYet.
  ///
  /// In nl, this message translates to:
  /// **'Nog geen broedperiodes. Voeg er een toe om de dagen te volgen.'**
  String get noBroodsYet;

  /// No description provided for @nobodyBrooding.
  ///
  /// In nl, this message translates to:
  /// **'Niemand broedt nu'**
  String get nobodyBrooding;

  /// No description provided for @broodDayOf.
  ///
  /// In nl, this message translates to:
  /// **'Dag {day} van {total}'**
  String broodDayOf(int day, int total);

  /// No description provided for @broodDaysLeft.
  ///
  /// In nl, this message translates to:
  /// **'{count, plural, =0{laatste dag} =1{nog 1 dag} other{nog {count} dagen}}'**
  String broodDaysLeft(int count);

  /// No description provided for @broodStartsIn.
  ///
  /// In nl, this message translates to:
  /// **'{count, plural, =1{Start morgen} other{Start over {count} dagen}}'**
  String broodStartsIn(int count);

  /// No description provided for @broodPeriod.
  ///
  /// In nl, this message translates to:
  /// **'{start} – {end}'**
  String broodPeriod(String start, String end);

  /// No description provided for @broodDaysTotal.
  ///
  /// In nl, this message translates to:
  /// **'{count, plural, =1{1 dag} other{{count} dagen}}'**
  String broodDaysTotal(int count);

  /// No description provided for @broodStart.
  ///
  /// In nl, this message translates to:
  /// **'Startdatum'**
  String get broodStart;

  /// No description provided for @broodEnd.
  ///
  /// In nl, this message translates to:
  /// **'Einddatum'**
  String get broodEnd;

  /// No description provided for @broodDays.
  ///
  /// In nl, this message translates to:
  /// **'Aantal dagen'**
  String get broodDays;

  /// No description provided for @broodEggs.
  ///
  /// In nl, this message translates to:
  /// **'Aantal eieren'**
  String get broodEggs;

  /// No description provided for @broodWhere.
  ///
  /// In nl, this message translates to:
  /// **'Specifieke locatie (optioneel)'**
  String get broodWhere;

  /// No description provided for @broodNoLocation.
  ///
  /// In nl, this message translates to:
  /// **'Geen'**
  String get broodNoLocation;

  /// No description provided for @broodHint.
  ///
  /// In nl, this message translates to:
  /// **'Kies het aantal dagen of de einddatum. Het andere wordt automatisch aangepast.'**
  String get broodHint;

  /// No description provided for @createKindFirstShort.
  ///
  /// In nl, this message translates to:
  /// **'Maak eerst een dier aan.'**
  String get createKindFirstShort;

  /// No description provided for @todayTasks.
  ///
  /// In nl, this message translates to:
  /// **'Taken'**
  String get todayTasks;

  /// No description provided for @todayEggs.
  ///
  /// In nl, this message translates to:
  /// **'Eieren'**
  String get todayEggs;

  /// No description provided for @todayBrooding.
  ///
  /// In nl, this message translates to:
  /// **'Aan het broeden'**
  String get todayBrooding;

  /// No description provided for @tasksNone.
  ///
  /// In nl, this message translates to:
  /// **'Geen taken'**
  String get tasksNone;

  /// No description provided for @openSettings.
  ///
  /// In nl, this message translates to:
  /// **'Instellingen'**
  String get openSettings;

  /// No description provided for @householdsTitle.
  ///
  /// In nl, this message translates to:
  /// **'Huishoudens'**
  String get householdsTitle;

  /// No description provided for @householdOf.
  ///
  /// In nl, this message translates to:
  /// **'Huishouden van {name}'**
  String householdOf(String name);

  /// No description provided for @householdFallback.
  ///
  /// In nl, this message translates to:
  /// **'Huishouden'**
  String get householdFallback;

  /// No description provided for @activeHousehold.
  ///
  /// In nl, this message translates to:
  /// **'Actief'**
  String get activeHousehold;

  /// No description provided for @joinAnotherHousehold.
  ///
  /// In nl, this message translates to:
  /// **'Deelnemen aan een ander huishouden'**
  String get joinAnotherHousehold;

  /// No description provided for @leaveHousehold.
  ///
  /// In nl, this message translates to:
  /// **'Verlaten'**
  String get leaveHousehold;

  /// No description provided for @leaveHouseholdTitle.
  ///
  /// In nl, this message translates to:
  /// **'Dit huishouden verlaten?'**
  String get leaveHouseholdTitle;

  /// No description provided for @leaveHouseholdBody.
  ///
  /// In nl, this message translates to:
  /// **'Je ziet de dieren van dit huishouden niet meer. Met de code kan je later opnieuw deelnemen.'**
  String get leaveHouseholdBody;

  /// No description provided for @inviteCode.
  ///
  /// In nl, this message translates to:
  /// **'Uitnodigingscode'**
  String get inviteCode;

  /// No description provided for @join.
  ///
  /// In nl, this message translates to:
  /// **'Meedoen'**
  String get join;

  /// No description provided for @invalidCode.
  ///
  /// In nl, this message translates to:
  /// **'Deze code bestaat niet'**
  String get invalidCode;

  /// No description provided for @ownerInviteCode.
  ///
  /// In nl, this message translates to:
  /// **'Code voor eigenaars'**
  String get ownerInviteCode;

  /// No description provided for @ownerInviteHint.
  ///
  /// In nl, this message translates to:
  /// **'Deel deze code met familie die mee wil beheren.'**
  String get ownerInviteHint;

  /// No description provided for @createSitterInvite.
  ///
  /// In nl, this message translates to:
  /// **'Oppas uitnodigen'**
  String get createSitterInvite;

  /// No description provided for @sitterInviteHint.
  ///
  /// In nl, this message translates to:
  /// **'Kies de periode waarin de oppas toegang heeft.'**
  String get sitterInviteHint;

  /// No description provided for @from.
  ///
  /// In nl, this message translates to:
  /// **'Van'**
  String get from;

  /// No description provided for @until.
  ///
  /// In nl, this message translates to:
  /// **'Tot'**
  String get until;

  /// No description provided for @create.
  ///
  /// In nl, this message translates to:
  /// **'Maken'**
  String get create;

  /// No description provided for @cancel.
  ///
  /// In nl, this message translates to:
  /// **'Annuleren'**
  String get cancel;

  /// No description provided for @sitterCode.
  ///
  /// In nl, this message translates to:
  /// **'Code voor de oppas'**
  String get sitterCode;

  /// No description provided for @roleOwner.
  ///
  /// In nl, this message translates to:
  /// **'Eigenaar'**
  String get roleOwner;

  /// No description provided for @roleSitter.
  ///
  /// In nl, this message translates to:
  /// **'Oppas'**
  String get roleSitter;

  /// No description provided for @signedInAs.
  ///
  /// In nl, this message translates to:
  /// **'Ingelogd als {name}'**
  String signedInAs(String name);

  /// No description provided for @copied.
  ///
  /// In nl, this message translates to:
  /// **'Gekopieerd'**
  String get copied;

  /// No description provided for @copy.
  ///
  /// In nl, this message translates to:
  /// **'Kopiëren'**
  String get copy;

  /// No description provided for @settings.
  ///
  /// In nl, this message translates to:
  /// **'Instellingen'**
  String get settings;

  /// No description provided for @account.
  ///
  /// In nl, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @householdSection.
  ///
  /// In nl, this message translates to:
  /// **'Huishouden'**
  String get householdSection;

  /// No description provided for @appearance.
  ///
  /// In nl, this message translates to:
  /// **'Uiterlijk'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In nl, this message translates to:
  /// **'Auto'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In nl, this message translates to:
  /// **'Licht'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In nl, this message translates to:
  /// **'Donker'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In nl, this message translates to:
  /// **'Taal'**
  String get language;

  /// No description provided for @languageNl.
  ///
  /// In nl, this message translates to:
  /// **'Nederlands'**
  String get languageNl;

  /// No description provided for @languageEn.
  ///
  /// In nl, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @invites.
  ///
  /// In nl, this message translates to:
  /// **'Uitnodigingen'**
  String get invites;

  /// No description provided for @greetingMorning.
  ///
  /// In nl, this message translates to:
  /// **'Goedemorgen!'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In nl, this message translates to:
  /// **'Goedemiddag!'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In nl, this message translates to:
  /// **'Goedenavond!'**
  String get greetingEvening;

  /// No description provided for @progressDone.
  ///
  /// In nl, this message translates to:
  /// **'{done} van {total} gedaan'**
  String progressDone(int done, int total);

  /// No description provided for @allDone.
  ///
  /// In nl, this message translates to:
  /// **'Alles gedaan, top gedaan! 🎉'**
  String get allDone;

  /// No description provided for @whereLabel.
  ///
  /// In nl, this message translates to:
  /// **'Waar'**
  String get whereLabel;

  /// No description provided for @howManyLabel.
  ///
  /// In nl, this message translates to:
  /// **'Hoeveel dieren'**
  String get howManyLabel;

  /// No description provided for @whenLabel.
  ///
  /// In nl, this message translates to:
  /// **'Wanneer'**
  String get whenLabel;

  /// No description provided for @whatLabel.
  ///
  /// In nl, this message translates to:
  /// **'Wat en hoeveel voer'**
  String get whatLabel;

  /// No description provided for @markDone.
  ///
  /// In nl, this message translates to:
  /// **'Markeer als gedaan'**
  String get markDone;

  /// No description provided for @markUndone.
  ///
  /// In nl, this message translates to:
  /// **'Ongedaan maken'**
  String get markUndone;

  /// No description provided for @feedingToday.
  ///
  /// In nl, this message translates to:
  /// **'Voeren vandaag'**
  String get feedingToday;

  /// No description provided for @animalsCount.
  ///
  /// In nl, this message translates to:
  /// **'{count} dieren'**
  String animalsCount(int count);

  /// No description provided for @openKind.
  ///
  /// In nl, this message translates to:
  /// **'Alles over dit dier'**
  String get openKind;

  /// No description provided for @openLocation.
  ///
  /// In nl, this message translates to:
  /// **'Bekijk deze specifieke locatie'**
  String get openLocation;

  /// No description provided for @description.
  ///
  /// In nl, this message translates to:
  /// **'Omschrijving'**
  String get description;

  /// No description provided for @save.
  ///
  /// In nl, this message translates to:
  /// **'Opslaan'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In nl, this message translates to:
  /// **'Verwijderen'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In nl, this message translates to:
  /// **'Sluiten'**
  String get close;

  /// No description provided for @edit.
  ///
  /// In nl, this message translates to:
  /// **'Bewerken'**
  String get edit;

  /// No description provided for @takePhoto.
  ///
  /// In nl, this message translates to:
  /// **'Foto maken'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In nl, this message translates to:
  /// **'Kies uit galerij'**
  String get chooseFromGallery;

  /// No description provided for @photoCount.
  ///
  /// In nl, this message translates to:
  /// **'{count}/{max}'**
  String photoCount(int count, int max);

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In nl, this message translates to:
  /// **'\'{name}\' verwijderen?'**
  String deleteConfirmTitle(String name);

  /// No description provided for @deletePlaceWarning.
  ///
  /// In nl, this message translates to:
  /// **'De locatie, alle specifieke locaties en foto\'s worden verwijderd.'**
  String get deletePlaceWarning;

  /// No description provided for @deleteWarning.
  ///
  /// In nl, this message translates to:
  /// **'Dit kan niet ongedaan gemaakt worden.'**
  String get deleteWarning;

  /// No description provided for @addHutch.
  ///
  /// In nl, this message translates to:
  /// **'Specifieke locatie toevoegen'**
  String get addHutch;

  /// No description provided for @noHutchesYet.
  ///
  /// In nl, this message translates to:
  /// **'Nog geen specifieke locaties in deze locatie.'**
  String get noHutchesYet;

  /// No description provided for @addPlace.
  ///
  /// In nl, this message translates to:
  /// **'Locatie toevoegen'**
  String get addPlace;

  /// No description provided for @addKind.
  ///
  /// In nl, this message translates to:
  /// **'Dier toevoegen'**
  String get addKind;

  /// No description provided for @noPlacesYet.
  ///
  /// In nl, this message translates to:
  /// **'Nog geen locaties. Voeg bijvoorbeeld je tuin of boerderij toe.'**
  String get noPlacesYet;

  /// No description provided for @noKindsYet.
  ///
  /// In nl, this message translates to:
  /// **'Nog geen dieren. Voeg bijvoorbeeld kippen of geiten toe.'**
  String get noKindsYet;

  /// No description provided for @household.
  ///
  /// In nl, this message translates to:
  /// **'Huishouden'**
  String get household;

  /// No description provided for @animals.
  ///
  /// In nl, this message translates to:
  /// **'Dieren'**
  String get animals;

  /// No description provided for @history.
  ///
  /// In nl, this message translates to:
  /// **'Geschiedenis'**
  String get history;

  /// No description provided for @appliesTo.
  ///
  /// In nl, this message translates to:
  /// **'Geldt voor'**
  String get appliesTo;

  /// No description provided for @drinkAmountHint.
  ///
  /// In nl, this message translates to:
  /// **'bv. een volle bak'**
  String get drinkAmountHint;

  /// No description provided for @historyFeedDone.
  ///
  /// In nl, this message translates to:
  /// **'{what} gedaan'**
  String historyFeedDone(String what);

  /// No description provided for @historyCleaned.
  ///
  /// In nl, this message translates to:
  /// **'Schoongemaakt'**
  String get historyCleaned;

  /// No description provided for @actionCleaned.
  ///
  /// In nl, this message translates to:
  /// **'Schoongemaakt'**
  String get actionCleaned;

  /// No description provided for @actionCount.
  ///
  /// In nl, this message translates to:
  /// **'Aantal'**
  String get actionCount;

  /// No description provided for @pickAnimal.
  ///
  /// In nl, this message translates to:
  /// **'Welk dier?'**
  String get pickAnimal;

  /// No description provided for @allLocations.
  ///
  /// In nl, this message translates to:
  /// **'Alle locaties'**
  String get allLocations;

  /// No description provided for @lastCleaned.
  ///
  /// In nl, this message translates to:
  /// **'Laatst schoongemaakt'**
  String get lastCleaned;

  /// No description provided for @notCleanedYet.
  ///
  /// In nl, this message translates to:
  /// **'Nog niet bijgehouden'**
  String get notCleanedYet;

  /// No description provided for @cleanedNow.
  ///
  /// In nl, this message translates to:
  /// **'Net schoongemaakt'**
  String get cleanedNow;

  /// No description provided for @otherDate.
  ///
  /// In nl, this message translates to:
  /// **'Andere datum'**
  String get otherDate;

  /// No description provided for @changeAmount.
  ///
  /// In nl, this message translates to:
  /// **'Aantal wijzigen'**
  String get changeAmount;

  /// No description provided for @cleanedAgo.
  ///
  /// In nl, this message translates to:
  /// **'{count, plural, =0{Vandaag} =1{Gisteren} other{{count} dagen geleden}}'**
  String cleanedAgo(int count);

  /// No description provided for @noAnimalsYet.
  ///
  /// In nl, this message translates to:
  /// **'Nog geen dieren op deze specifieke locatie.'**
  String get noAnimalsYet;

  /// No description provided for @addAnimals.
  ///
  /// In nl, this message translates to:
  /// **'Dieren toevoegen'**
  String get addAnimals;

  /// No description provided for @animalKind.
  ///
  /// In nl, this message translates to:
  /// **'Dier'**
  String get animalKind;

  /// No description provided for @createKindFirst.
  ///
  /// In nl, this message translates to:
  /// **'Maak eerst een dier aan onder \'Dieren\'.'**
  String get createKindFirst;

  /// No description provided for @reasonInitial.
  ///
  /// In nl, this message translates to:
  /// **'Startaantal'**
  String get reasonInitial;

  /// No description provided for @reasonBorn.
  ///
  /// In nl, this message translates to:
  /// **'Geboren'**
  String get reasonBorn;

  /// No description provided for @reasonDied.
  ///
  /// In nl, this message translates to:
  /// **'Overleden'**
  String get reasonDied;

  /// No description provided for @reasonSold.
  ///
  /// In nl, this message translates to:
  /// **'Verkocht'**
  String get reasonSold;

  /// No description provided for @reasonBought.
  ///
  /// In nl, this message translates to:
  /// **'Gekocht'**
  String get reasonBought;

  /// No description provided for @reasonMoved.
  ///
  /// In nl, this message translates to:
  /// **'Verplaatst'**
  String get reasonMoved;

  /// No description provided for @reasonOther.
  ///
  /// In nl, this message translates to:
  /// **'Andere reden'**
  String get reasonOther;

  /// No description provided for @noOtherHutches.
  ///
  /// In nl, this message translates to:
  /// **'Er is geen andere specifieke locatie om naartoe te verplaatsen.'**
  String get noOtherHutches;

  /// No description provided for @moveTo.
  ///
  /// In nl, this message translates to:
  /// **'Verplaatsen naar'**
  String get moveTo;

  /// No description provided for @move.
  ///
  /// In nl, this message translates to:
  /// **'Verplaatsen'**
  String get move;

  /// No description provided for @removeFromHutch.
  ///
  /// In nl, this message translates to:
  /// **'Van deze locatie halen'**
  String get removeFromHutch;

  /// No description provided for @currentCount.
  ///
  /// In nl, this message translates to:
  /// **'Nu: {count}'**
  String currentCount(int count);

  /// No description provided for @newCount.
  ///
  /// In nl, this message translates to:
  /// **'Wordt: {count}'**
  String newCount(int count);

  /// No description provided for @whereAreThey.
  ///
  /// In nl, this message translates to:
  /// **'Waar zitten ze?'**
  String get whereAreThey;

  /// No description provided for @notInAnyHutch.
  ///
  /// In nl, this message translates to:
  /// **'Dit dier zit op geen enkele locatie.'**
  String get notInAnyHutch;

  /// No description provided for @noHistoryYet.
  ///
  /// In nl, this message translates to:
  /// **'Nog geen wijzigingen.'**
  String get noHistoryYet;

  /// No description provided for @feedingPlan.
  ///
  /// In nl, this message translates to:
  /// **'Voerschema'**
  String get feedingPlan;

  /// No description provided for @noFeedingPlan.
  ///
  /// In nl, this message translates to:
  /// **'Nog geen voerschema.'**
  String get noFeedingPlan;

  /// No description provided for @feedFood.
  ///
  /// In nl, this message translates to:
  /// **'Voer'**
  String get feedFood;

  /// No description provided for @feedAmount.
  ///
  /// In nl, this message translates to:
  /// **'Hoeveelheid'**
  String get feedAmount;

  /// No description provided for @feedAmountHint.
  ///
  /// In nl, this message translates to:
  /// **'bv. 2 scheppen'**
  String get feedAmountHint;

  /// No description provided for @feedTimes.
  ///
  /// In nl, this message translates to:
  /// **'Tijdstippen'**
  String get feedTimes;

  /// No description provided for @drinkLabel.
  ///
  /// In nl, this message translates to:
  /// **'Drinken'**
  String get drinkLabel;

  /// No description provided for @drinkHint.
  ///
  /// In nl, this message translates to:
  /// **'bv. vers water'**
  String get drinkHint;

  /// No description provided for @feedNotesTitle.
  ///
  /// In nl, this message translates to:
  /// **'Opmerkingen'**
  String get feedNotesTitle;

  /// No description provided for @followsDefaultPlan.
  ///
  /// In nl, this message translates to:
  /// **'Volgt het standaardschema'**
  String get followsDefaultPlan;

  /// No description provided for @eatLabel.
  ///
  /// In nl, this message translates to:
  /// **'Eten'**
  String get eatLabel;

  /// No description provided for @drinkWhat.
  ///
  /// In nl, this message translates to:
  /// **'Wat'**
  String get drinkWhat;

  /// No description provided for @addTime.
  ///
  /// In nl, this message translates to:
  /// **'Tijd toevoegen'**
  String get addTime;

  /// No description provided for @feedNotes.
  ///
  /// In nl, this message translates to:
  /// **'Water, medicatie, niet geven...'**
  String get feedNotes;

  /// No description provided for @feedingForThisHutch.
  ///
  /// In nl, this message translates to:
  /// **'Voerschema voor deze specifieke locatie'**
  String get feedingForThisHutch;

  /// No description provided for @nothingToFeed.
  ///
  /// In nl, this message translates to:
  /// **'Niets te voeren. Stel een voerschema met tijdstippen in bij een dier.'**
  String get nothingToFeed;

  /// No description provided for @doneBy.
  ///
  /// In nl, this message translates to:
  /// **'gedaan door {name}'**
  String doneBy(String name);

  /// No description provided for @comments.
  ///
  /// In nl, this message translates to:
  /// **'Opmerkingen'**
  String get comments;

  /// No description provided for @noCommentsYet.
  ///
  /// In nl, this message translates to:
  /// **'Nog geen opmerkingen.'**
  String get noCommentsYet;

  /// No description provided for @writeComment.
  ///
  /// In nl, this message translates to:
  /// **'Schrijf een opmerking...'**
  String get writeComment;

  /// No description provided for @breeding.
  ///
  /// In nl, this message translates to:
  /// **'Broedperiode'**
  String get breeding;

  /// No description provided for @noBreedingPlan.
  ///
  /// In nl, this message translates to:
  /// **'Geen broedperiode ingesteld.'**
  String get noBreedingPlan;

  /// No description provided for @breedingStart.
  ///
  /// In nl, this message translates to:
  /// **'Begin'**
  String get breedingStart;

  /// No description provided for @breedingEnd.
  ///
  /// In nl, this message translates to:
  /// **'Einde'**
  String get breedingEnd;

  /// No description provided for @pickDayMonth.
  ///
  /// In nl, this message translates to:
  /// **'Kies dag en maand'**
  String get pickDayMonth;

  /// No description provided for @checkEveryDays.
  ///
  /// In nl, this message translates to:
  /// **'Controleer elke {days} dagen'**
  String checkEveryDays(int days);

  /// No description provided for @breedingReminderBody.
  ///
  /// In nl, this message translates to:
  /// **'Tijd om te controleren: {kind}'**
  String breedingReminderBody(String kind);

  /// No description provided for @multiplePlacesQuestion.
  ///
  /// In nl, this message translates to:
  /// **'Waar zitten je dieren?'**
  String get multiplePlacesQuestion;

  /// No description provided for @onePlaceAnswer.
  ///
  /// In nl, this message translates to:
  /// **'Op 1 adres'**
  String get onePlaceAnswer;

  /// No description provided for @multiplePlacesAnswer.
  ///
  /// In nl, this message translates to:
  /// **'Op meerdere adressen'**
  String get multiplePlacesAnswer;

  /// No description provided for @yes.
  ///
  /// In nl, this message translates to:
  /// **'Ja'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In nl, this message translates to:
  /// **'Nee'**
  String get no;

  /// No description provided for @defaultPlaceName.
  ///
  /// In nl, this message translates to:
  /// **'Thuis'**
  String get defaultPlaceName;

  /// No description provided for @addOtherAddress.
  ///
  /// In nl, this message translates to:
  /// **'Nog een adres toevoegen'**
  String get addOtherAddress;

  /// No description provided for @checkEveryLabel.
  ///
  /// In nl, this message translates to:
  /// **'Controleren'**
  String get checkEveryLabel;

  /// No description provided for @everyDays.
  ///
  /// In nl, this message translates to:
  /// **'Elke {days} dagen'**
  String everyDays(int days);

  /// No description provided for @incubator.
  ///
  /// In nl, this message translates to:
  /// **'Broedmachine'**
  String get incubator;

  /// No description provided for @incubatorFilled.
  ///
  /// In nl, this message translates to:
  /// **'Toevoegen'**
  String get incubatorFilled;

  /// No description provided for @incubatorTurned.
  ///
  /// In nl, this message translates to:
  /// **'Gedraaid'**
  String get incubatorTurned;

  /// No description provided for @incubatorWater.
  ///
  /// In nl, this message translates to:
  /// **'Water bijgevuld'**
  String get incubatorWater;

  /// No description provided for @incubatorSettings.
  ///
  /// In nl, this message translates to:
  /// **'Temp. & vochtigheid'**
  String get incubatorSettings;

  /// No description provided for @incubatorHatched.
  ///
  /// In nl, this message translates to:
  /// **'Uithalen'**
  String get incubatorHatched;

  /// No description provided for @incubatorNever.
  ///
  /// In nl, this message translates to:
  /// **'Nog niet'**
  String get incubatorNever;

  /// No description provided for @incubatorWhen.
  ///
  /// In nl, this message translates to:
  /// **'Wanneer'**
  String get incubatorWhen;

  /// No description provided for @incubatorEggs.
  ///
  /// In nl, this message translates to:
  /// **'Aantal eieren'**
  String get incubatorEggs;

  /// No description provided for @incubatorTemperature.
  ///
  /// In nl, this message translates to:
  /// **'Temperatuur (°C)'**
  String get incubatorTemperature;

  /// No description provided for @incubatorHumidity.
  ///
  /// In nl, this message translates to:
  /// **'Vochtigheid (%)'**
  String get incubatorHumidity;

  /// No description provided for @logbook.
  ///
  /// In nl, this message translates to:
  /// **'Logboek'**
  String get logbook;

  /// No description provided for @activity.
  ///
  /// In nl, this message translates to:
  /// **'Activiteit'**
  String get activity;

  /// No description provided for @incubatorInside.
  ///
  /// In nl, this message translates to:
  /// **'{count} eieren erin'**
  String incubatorInside(int count);

  /// No description provided for @incubatorHatchedTotal.
  ///
  /// In nl, this message translates to:
  /// **'Totaal uitgekomen: {count}'**
  String incubatorHatchedTotal(int count);

  /// No description provided for @incubatorHatchedCount.
  ///
  /// In nl, this message translates to:
  /// **'{count} uitgekomen'**
  String incubatorHatchedCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'nl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'nl':
      return AppLocalizationsNl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
