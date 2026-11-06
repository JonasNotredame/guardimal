// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Animal Manager';

  @override
  String get welcome => 'Welcome to the farm';

  @override
  String get places => 'Places';

  @override
  String get hutches => 'Hutches';

  @override
  String get animalKinds => 'Animal kinds';

  @override
  String get today => 'Today';
}
