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
  String get animalKinds => 'Diersoorten';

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
  String get onboardingTitle => 'Welkom! Wie ben je?';

  @override
  String get createHouseholdTitle => 'Nieuw huishouden';

  @override
  String get householdName => 'Naam van het huishouden';

  @override
  String get createHousehold => 'Huishouden maken';

  @override
  String get joinHouseholdTitle => 'Ik heb een uitnodigingscode';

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
  String get openKind => 'Alles over deze diersoort';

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
  String get addKind => 'Diersoort toevoegen';

  @override
  String get noPlacesYet =>
      'Nog geen locaties. Voeg bijvoorbeeld je tuin of boerderij toe.';

  @override
  String get noKindsYet =>
      'Nog geen diersoorten. Voeg bijvoorbeeld kippen of geiten toe.';

  @override
  String get household => 'Huishouden';

  @override
  String get animals => 'Dieren';

  @override
  String get history => 'Geschiedenis';

  @override
  String get noAnimalsYet => 'Nog geen dieren op deze specifieke locatie.';

  @override
  String get addAnimals => 'Dieren toevoegen';

  @override
  String get animalKind => 'Diersoort';

  @override
  String get createKindFirst =>
      'Maak eerst een diersoort aan onder \'Diersoorten\'.';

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
  String get notInAnyHutch => 'Deze soort zit op geen enkele locatie.';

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
  String get addTime => 'Tijd toevoegen';

  @override
  String get feedNotes => 'Opmerkingen (water, medicatie, niet geven...)';

  @override
  String get feedingForThisHutch => 'Voerschema voor deze specifieke locatie';

  @override
  String get nothingToFeed =>
      'Niets te voeren. Stel een voerschema met tijdstippen in bij een diersoort.';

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
}
