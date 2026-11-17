// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Guardimal';

  @override
  String get welcome => 'Welkom op de boerderij';

  @override
  String get places => 'Locaties';

  @override
  String get hutches => 'Specifieke locaties';

  @override
  String get animalKinds => 'Dieren';

  @override
  String get today => 'Vandaag';

  @override
  String get signInTitle => 'Inloggen';

  @override
  String get signInWithGoogle => 'Verder met Google';

  @override
  String get orWithEmail => 'of met e-mail';

  @override
  String get name => 'Naam';

  @override
  String get email => 'E-mailadres';

  @override
  String get password => 'Wachtwoord';

  @override
  String get signIn => 'Inloggen';

  @override
  String get createAccount => 'Account maken';

  @override
  String get noAccountYet => 'Nog geen account? Maak er een';

  @override
  String get haveAccount => 'Al een account? Log in';

  @override
  String get signOut => 'Uitloggen';

  @override
  String get errorGeneric => 'Er ging iets mis. Probeer het opnieuw.';

  @override
  String get errorFieldRequired => 'Vul dit veld in';

  @override
  String get errorPasswordShort => 'Minimaal 6 tekens';

  @override
  String get onboardingTitle => 'Welkom! Wat wil je doen?';

  @override
  String get createHouseholdTitle => 'Nieuw huishouden starten';

  @override
  String get createHouseholdSub => 'Ik begin zelf met een nieuwe boerderij';

  @override
  String get joinHouseholdTitle => 'Deelnemen aan een bestaand huishouden';

  @override
  String get joinHouseholdSub => 'Ik heb een uitnodigingscode gekregen';

  @override
  String get back => 'Terug';

  @override
  String get infoTooltip => 'Uitleg';

  @override
  String get placeInfo =>
      'Een locatie is de fysieke plek of het adres, bijvoorbeeld de tuin, de boerderij of het huis van opa.';

  @override
  String get hutchInfo =>
      'Een specifieke locatie is de plek binnen een locatie waar de dieren zitten, bijvoorbeeld het kippenhok, de stal of de weide.';

  @override
  String get totalAnimals => 'Totaal aantal dieren';

  @override
  String get eggs => 'Eieren';

  @override
  String get eggsToday => 'Vandaag geraapt';

  @override
  String get eggsThisWeek => 'Deze week';

  @override
  String get eggsThisMonth => 'Deze maand';

  @override
  String get eggsThisYear => 'Dit jaar';

  @override
  String get eggsSameDayLastYear => 'Zelfde dag vorig jaar';

  @override
  String get eggsSameWeekLastYear => 'Zelfde week vorig jaar';

  @override
  String get eggsSameMonthLastYear => 'Zelfde maand vorig jaar';

  @override
  String get eggsLastYear => 'Vorig jaar in totaal';

  @override
  String get eggsOverview => 'Overzicht';

  @override
  String get periodDay => 'Dag';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Maand';

  @override
  String get periodYear => 'Jaar';

  @override
  String eggsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eieren',
      one: '1 ei',
    );
    return '$_temp0';
  }

  @override
  String weekLabel(int week) {
    return 'Week $week';
  }

  @override
  String get noEggsYet => 'Nog geen eieren bijgehouden.';

  @override
  String get editEggs => 'Aantal eieren aanpassen';

  @override
  String get addEgg => 'Een ei erbij';

  @override
  String get removeEgg => 'Een ei eraf';

  @override
  String get brooding => 'Broeden';

  @override
  String get addBrood => 'Broedperiode toevoegen';

  @override
  String get editBrood => 'Broedperiode aanpassen';

  @override
  String get broodingNow => 'Nu aan het broeden';

  @override
  String get broodingPlanned => 'Gepland';

  @override
  String get broodingFinished => 'Afgelopen';

  @override
  String get noBroodsYet =>
      'Nog geen broedperiodes. Voeg er een toe om de dagen te volgen.';

  @override
  String get nobodyBrooding => 'Niemand broedt nu';

  @override
  String broodDayOf(int day, int total) {
    return 'Dag $day van $total';
  }

  @override
  String broodDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nog $count dagen',
      one: 'nog 1 dag',
      zero: 'laatste dag',
    );
    return '$_temp0';
  }

  @override
  String broodStartsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Start over $count dagen',
      one: 'Start morgen',
    );
    return '$_temp0';
  }

  @override
  String broodPeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String broodDaysTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get broodStart => 'Startdatum';

  @override
  String get broodEnd => 'Einddatum';

  @override
  String get broodDays => 'Aantal dagen';

  @override
  String get broodEggs => 'Aantal eieren';

  @override
  String get broodWhere => 'Specifieke locatie (optioneel)';

  @override
  String get broodNoLocation => 'Geen';

  @override
  String get broodHint =>
      'Kies het aantal dagen of de einddatum. Het andere wordt automatisch aangepast.';

  @override
  String get createKindFirstShort => 'Maak eerst een dier aan.';

  @override
  String get todayTasks => 'Taken';

  @override
  String get todayEggs => 'Eieren';

  @override
  String get todayBrooding => 'Aan het broeden';

  @override
  String get tasksNone => 'Geen taken';

  @override
  String get openSettings => 'Instellingen';

  @override
  String get householdsTitle => 'Huishoudens';

  @override
  String householdOf(String name) {
    return 'Huishouden van $name';
  }

  @override
  String get householdFallback => 'Huishouden';

  @override
  String get activeHousehold => 'Actief';

  @override
  String get joinAnotherHousehold => 'Deelnemen aan een ander huishouden';

  @override
  String get leaveHousehold => 'Verlaten';

  @override
  String get leaveHouseholdTitle => 'Dit huishouden verlaten?';

  @override
  String get leaveHouseholdBody =>
      'Je ziet de dieren van dit huishouden niet meer. Met de code kan je later opnieuw deelnemen.';

  @override
  String get inviteCode => 'Uitnodigingscode';

  @override
  String get join => 'Meedoen';

  @override
  String get invalidCode => 'Deze code bestaat niet';

  @override
  String get ownerInviteCode => 'Code voor eigenaars';

  @override
  String get ownerInviteHint =>
      'Deel deze code met familie die mee wil beheren.';

  @override
  String get createSitterInvite => 'Oppas uitnodigen';

  @override
  String get sitterInviteHint =>
      'Kies de periode waarin de oppas toegang heeft.';

  @override
  String get from => 'Van';

  @override
  String get until => 'Tot';

  @override
  String get create => 'Maken';

  @override
  String get cancel => 'Annuleren';

  @override
  String get sitterCode => 'Code voor de oppas';

  @override
  String get roleOwner => 'Eigenaar';

  @override
  String get roleSitter => 'Oppas';

  @override
  String signedInAs(String name) {
    return 'Ingelogd als $name';
  }

  @override
  String get copied => 'Gekopieerd';

  @override
  String get copy => 'Kopiëren';

  @override
  String get settings => 'Instellingen';

  @override
  String get account => 'Account';

  @override
  String get householdSection => 'Huishouden';

  @override
  String get appearance => 'Uiterlijk';

  @override
  String get themeSystem => 'Auto';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get language => 'Taal';

  @override
  String get languageNl => 'Nederlands';

  @override
  String get languageEn => 'English';

  @override
  String get invites => 'Uitnodigingen';

  @override
  String get greetingMorning => 'Goedemorgen!';

  @override
  String get greetingAfternoon => 'Goedemiddag!';

  @override
  String get greetingEvening => 'Goedenavond!';

  @override
  String progressDone(int done, int total) {
    return '$done van $total gedaan';
  }

  @override
  String get allDone => 'Alles gedaan, top gedaan! 🎉';

  @override
  String get whereLabel => 'Waar';

  @override
  String get howManyLabel => 'Hoeveel dieren';

  @override
  String get whenLabel => 'Wanneer';

  @override
  String get whatLabel => 'Wat en hoeveel voer';

  @override
  String get markDone => 'Markeer als gedaan';

  @override
  String get markUndone => 'Ongedaan maken';

  @override
  String get feedingToday => 'Voeren vandaag';

  @override
  String animalsCount(int count) {
    return '$count dieren';
  }

  @override
  String get openKind => 'Alles over dit dier';

  @override
  String get openLocation => 'Bekijk deze specifieke locatie';

  @override
  String get description => 'Omschrijving';

  @override
  String get save => 'Opslaan';

  @override
  String get delete => 'Verwijderen';

  @override
  String get close => 'Sluiten';

  @override
  String get edit => 'Bewerken';

  @override
  String get takePhoto => 'Foto maken';

  @override
  String get chooseFromGallery => 'Kies uit galerij';

  @override
  String photoCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String deleteConfirmTitle(String name) {
    return '\'$name\' verwijderen?';
  }

  @override
  String get deletePlaceWarning =>
      'De locatie, alle specifieke locaties en foto\'s worden verwijderd.';

  @override
  String get deleteWarning => 'Dit kan niet ongedaan gemaakt worden.';

  @override
  String get addHutch => 'Specifieke locatie toevoegen';

  @override
  String get noHutchesYet => 'Nog geen specifieke locaties in deze locatie.';

  @override
  String get addPlace => 'Locatie toevoegen';

  @override
  String get addKind => 'Dier toevoegen';

  @override
  String get noPlacesYet =>
      'Nog geen locaties. Voeg bijvoorbeeld je tuin of boerderij toe.';

  @override
  String get noKindsYet =>
      'Nog geen dieren. Voeg bijvoorbeeld kippen of geiten toe.';

  @override
  String get household => 'Huishouden';

  @override
  String get animals => 'Dieren';

  @override
  String get history => 'Geschiedenis';

  @override
  String get appliesTo => 'Geldt voor';

  @override
  String get drinkAmountHint => 'bv. een volle bak';

  @override
  String historyFeedDone(String what) {
    return '$what gedaan';
  }

  @override
  String get historyCleaned => 'Schoongemaakt';

  @override
  String get actionCleaned => 'Schoongemaakt';

  @override
  String get actionCount => 'Aantal';

  @override
  String get pickAnimal => 'Welk dier?';

  @override
  String get allLocations => 'Alle locaties';

  @override
  String get lastCleaned => 'Laatst schoongemaakt';

  @override
  String get notCleanedYet => 'Nog niet bijgehouden';

  @override
  String get cleanedNow => 'Net schoongemaakt';

  @override
  String get otherDate => 'Andere datum';

  @override
  String get changeAmount => 'Aantal wijzigen';

  @override
  String cleanedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden',
      one: 'Gisteren',
      zero: 'Vandaag',
    );
    return '$_temp0';
  }

  @override
  String get noAnimalsYet => 'Nog geen dieren op deze specifieke locatie.';

  @override
  String get addAnimals => 'Dieren toevoegen';

  @override
  String get animalKind => 'Dier';

  @override
  String get createKindFirst => 'Maak eerst een dier aan onder \'Dieren\'.';

  @override
  String get reasonInitial => 'Startaantal';

  @override
  String get reasonBorn => 'Geboren';

  @override
  String get reasonDied => 'Overleden';

  @override
  String get reasonSold => 'Verkocht';

  @override
  String get reasonBought => 'Gekocht';

  @override
  String get reasonMoved => 'Verplaatst';

  @override
  String get reasonOther => 'Andere reden';

  @override
  String get noOtherHutches =>
      'Er is geen andere specifieke locatie om naartoe te verplaatsen.';

  @override
  String get moveTo => 'Verplaatsen naar';

  @override
  String get move => 'Verplaatsen';

  @override
  String get removeFromHutch => 'Van deze locatie halen';

  @override
  String currentCount(int count) {
    return 'Nu: $count';
  }

  @override
  String newCount(int count) {
    return 'Wordt: $count';
  }

  @override
  String get whereAreThey => 'Waar zitten ze?';

  @override
  String get notInAnyHutch => 'Dit dier zit op geen enkele locatie.';

  @override
  String get noHistoryYet => 'Nog geen wijzigingen.';

  @override
  String get feedingPlan => 'Voerschema';

  @override
  String get noFeedingPlan => 'Nog geen voerschema.';

  @override
  String get feedFood => 'Voer';

  @override
  String get feedAmount => 'Hoeveelheid';

  @override
  String get feedAmountHint => 'bv. 2 scheppen';

  @override
  String get feedTimes => 'Tijdstippen';

  @override
  String get drinkLabel => 'Drinken';

  @override
  String get drinkHint => 'bv. vers water';

  @override
  String get feedNotesTitle => 'Opmerkingen';

  @override
  String get followsDefaultPlan => 'Volgt het standaardschema';

  @override
  String get eatLabel => 'Eten';

  @override
  String get drinkWhat => 'Wat';

  @override
  String get addTime => 'Tijd toevoegen';

  @override
  String get feedNotes => 'Water, medicatie, niet geven...';

  @override
  String get feedingForThisHutch => 'Voerschema voor deze specifieke locatie';

  @override
  String get nothingToFeed =>
      'Niets te voeren. Stel een voerschema met tijdstippen in bij een dier.';

  @override
  String doneBy(String name) {
    return 'gedaan door $name';
  }

  @override
  String get comments => 'Opmerkingen';

  @override
  String get noCommentsYet => 'Nog geen opmerkingen.';

  @override
  String get writeComment => 'Schrijf een opmerking...';

  @override
  String get breeding => 'Broedperiode';

  @override
  String get noBreedingPlan => 'Geen broedperiode ingesteld.';

  @override
  String get breedingStart => 'Begin';

  @override
  String get breedingEnd => 'Einde';

  @override
  String get pickDayMonth => 'Kies dag en maand';

  @override
  String checkEveryDays(int days) {
    return 'Controleer elke $days dagen';
  }

  @override
  String breedingReminderBody(String kind) {
    return 'Tijd om te controleren: $kind';
  }

  @override
  String get multiplePlacesQuestion => 'Waar zitten je dieren?';

  @override
  String get onePlaceAnswer => 'Op 1 adres';

  @override
  String get multiplePlacesAnswer => 'Op meerdere adressen';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nee';

  @override
  String get defaultPlaceName => 'Thuis';

  @override
  String get addOtherAddress => 'Nog een adres toevoegen';

  @override
  String get checkEveryLabel => 'Controleren';

  @override
  String everyDays(int days) {
    return 'Elke $days dagen';
  }

  @override
  String get incubator => 'Broedmachine';

  @override
  String get incubatorFilled => 'Toevoegen';

  @override
  String get incubatorTurned => 'Gedraaid';

  @override
  String get incubatorWater => 'Water bijgevuld';

  @override
  String get incubatorSettings => 'Temp. & vochtigheid';

  @override
  String get incubatorHatched => 'Uithalen';

  @override
  String get incubatorNever => 'Nog niet';

  @override
  String get incubatorWhen => 'Wanneer';

  @override
  String get incubatorEggs => 'Aantal eieren';

  @override
  String get incubatorTemperature => 'Temperatuur (°C)';

  @override
  String get incubatorHumidity => 'Vochtigheid (%)';

  @override
  String get logbook => 'Logboek';

  @override
  String get activity => 'Activiteit';

  @override
  String incubatorInside(int count) {
    return '$count eieren erin';
  }

  @override
  String incubatorHatchedTotal(int count) {
    return 'Totaal uitgekomen: $count';
  }

  @override
  String incubatorHatchedCount(int count) {
    return '$count uitgekomen';
  }
}
