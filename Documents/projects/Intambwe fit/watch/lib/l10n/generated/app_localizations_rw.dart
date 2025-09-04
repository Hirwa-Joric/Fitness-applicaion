// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kinyarwanda (`rw`).
class AppLocalizationsRw extends AppLocalizations {
  AppLocalizationsRw([String locale = 'rw']) : super(locale);

  @override
  String get appTitle => 'Intambwere';

  @override
  String get login => 'Injira';

  @override
  String get signUp => 'Iyandikishe';

  @override
  String get serverUrl => 'URL ya seriveri';

  @override
  String get username => 'Izina ukoresha';

  @override
  String get password => 'Ijambobanga';

  @override
  String get emailOptional => 'Imeli (si ngombwa)';

  @override
  String get required => 'Bisabwa';

  @override
  String get tooShort => 'Bigufi cyane';

  @override
  String get createAccount => 'Hanga konti';

  @override
  String get yourRoutines => 'Imyitozo yawe';

  @override
  String get activeSession => 'Isesiyo iri gukorwa';

  @override
  String get end => 'Isoza';

  @override
  String get noRoutines => 'Nta myitozo ibonetse';

  @override
  String get days => 'Iminsi';

  @override
  String get restDay => 'Umunsi wo kuruhuka';

  @override
  String get startSession => 'Tangira isesiyo';

  @override
  String get endSession => 'Isoza isesiyo';

  @override
  String get startWorkout => 'Tangira imyitozo';

  @override
  String get noExercisesForDay => 'Nta myitozo kuri uyu munsi';

  @override
  String get sessionStarted => 'Isesiyo yatangiye';

  @override
  String get couldNotStartSession => 'Ntibyashobotse gutangiza isesiyo';

  @override
  String dayN(Object n) {
    return 'Umunsi $n';
  }

  @override
  String get rest => 'Kuruhuka';

  @override
  String get skip => 'Simbuka';

  @override
  String get next => 'Ikurikira';

  @override
  String get doneRest => 'Byarangiye + Kuruhuka';

  @override
  String restTimer(Object time) {
    return 'Kuruhuka $time';
  }

  @override
  String get settings => 'Igenamiterere';

  @override
  String get logout => 'Sohoka';

  @override
  String get language => 'Ururimi';

  @override
  String get systemDefault => 'Ururimi rwa telefoni';

  @override
  String get english => 'Icyongereza';

  @override
  String get kinyarwanda => 'Ikinyarwanda';
}
