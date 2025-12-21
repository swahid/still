// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Still';

  @override
  String get goodMorning => 'bonjour.';

  @override
  String get goodAfternoon => 'bon après-midi.';

  @override
  String get goodEvening => 'bonsoir.';

  @override
  String get goodNight => 'bonne nuit.';

  @override
  String get stillMorning => 'le monde s\'éveille.';

  @override
  String get stillAfternoon => 'trouve ton centre.';

  @override
  String get stillEvening => 'la lumière s\'efface.';

  @override
  String get stillNight => 'le repos est une habitude.';

  @override
  String get newStack => 'nouveau stack.';

  @override
  String get editStack => 'modifier stack.';

  @override
  String get afterI => 'Après que...';

  @override
  String get iWill => 'Je vais...';

  @override
  String get triggerHint => 'me servir du thé';

  @override
  String get actionHint => 'méditer pendant 2 minutes';

  @override
  String get saveStack => 'Enregistrer Stack';

  @override
  String get updateStack => 'Mettre à jour Stack';

  @override
  String get stackRemoved => 'stack supprimé.';

  @override
  String get stackCompleted => 'stack terminé.';

  @override
  String afterITemplate(String trigger) {
    return 'Après que $trigger...';
  }

  @override
  String iWillTemplate(String action) {
    return 'Je vais $action';
  }
}
