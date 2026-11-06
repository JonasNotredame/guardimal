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
  String get places => 'Plaatsen';

  @override
  String get hutches => 'Hokken';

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
}
