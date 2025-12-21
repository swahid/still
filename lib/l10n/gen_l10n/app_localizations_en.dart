// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Still';

  @override
  String get goodMorning => 'good morning.';

  @override
  String get goodAfternoon => 'good afternoon.';

  @override
  String get goodEvening => 'good evening.';

  @override
  String get goodNight => 'good night.';

  @override
  String get stillMorning => 'the world wakes up.';

  @override
  String get stillAfternoon => 'find your center.';

  @override
  String get stillEvening => 'the light fades.';

  @override
  String get stillNight => 'rest is a habit.';

  @override
  String get newStack => 'new stack.';

  @override
  String get editStack => 'edit stack.';

  @override
  String get afterI => 'After I...';

  @override
  String get iWill => 'I will...';

  @override
  String get triggerHint => 'pour my tea';

  @override
  String get actionHint => 'meditate for 2 minutes';

  @override
  String get saveStack => 'Save Stack';

  @override
  String get updateStack => 'Update Stack';

  @override
  String get stackRemoved => 'stack removed.';

  @override
  String get stackCompleted => 'stack completed.';

  @override
  String afterITemplate(String trigger) {
    return 'After I $trigger...';
  }

  @override
  String iWillTemplate(String action) {
    return 'I will $action';
  }
}
