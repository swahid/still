// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Still';

  @override
  String get goodMorning => 'buenos días.';

  @override
  String get goodAfternoon => 'buenas tardes.';

  @override
  String get goodEvening => 'buenas noches.';

  @override
  String get goodNight => 'buenas noches.';

  @override
  String get stillMorning => 'el mundo se despierta.';

  @override
  String get stillAfternoon => 'encuentra tu centro.';

  @override
  String get stillEvening => 'la luz se desvanece.';

  @override
  String get stillNight => 'el descanso es un hábito.';

  @override
  String get newStack => 'nuevo stack.';

  @override
  String get editStack => 'editar stack.';

  @override
  String get afterI => 'Después de que...';

  @override
  String get iWill => 'Voy a...';

  @override
  String get triggerHint => 'me sirvo el té';

  @override
  String get actionHint => 'meditar durante 2 minutos';

  @override
  String get saveStack => 'Guardar Stack';

  @override
  String get updateStack => 'Actualizar Stack';

  @override
  String get stackRemoved => 'stack eliminado.';

  @override
  String get stackCompleted => 'stack completado.';

  @override
  String afterITemplate(String trigger) {
    return 'Después de que $trigger...';
  }

  @override
  String iWillTemplate(String action) {
    return 'Voy a $action';
  }
}
