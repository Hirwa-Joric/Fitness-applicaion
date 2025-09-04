// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Intambwere';

  @override
  String get login => 'Login';

  @override
  String get signUp => 'Sign up';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get emailOptional => 'Email (optional)';

  @override
  String get required => 'Required';

  @override
  String get tooShort => 'Too short';

  @override
  String get createAccount => 'Create account';

  @override
  String get yourRoutines => 'Your routines';

  @override
  String get activeSession => 'Active session';

  @override
  String get end => 'End';

  @override
  String get noRoutines => 'No routines found';

  @override
  String get days => 'Days';

  @override
  String get restDay => 'Rest day';

  @override
  String get startSession => 'Start Session';

  @override
  String get endSession => 'End Session';

  @override
  String get startWorkout => 'Start Workout';

  @override
  String get noExercisesForDay => 'No exercises for this day';

  @override
  String get sessionStarted => 'Session started';

  @override
  String get couldNotStartSession => 'Could not start session';

  @override
  String dayN(Object n) {
    return 'Day $n';
  }

  @override
  String get rest => 'Rest';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get doneRest => 'Done + Rest';

  @override
  String restTimer(Object time) {
    return 'Rest $time';
  }

  @override
  String get settings => 'Settings';

  @override
  String get logout => 'Log out';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get english => 'English';

  @override
  String get kinyarwanda => 'Kinyarwanda';
}
