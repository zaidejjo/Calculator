// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'CalculatorSuite';

  @override
  String get historyTitle => 'History';

  @override
  String get clearAll => 'Clear All';

  @override
  String get delete => 'Delete';

  @override
  String get radians => 'Rad';

  @override
  String get degrees => 'Deg';

  @override
  String get resultEmpty => '0';

  @override
  String get errorInvalidExpression => 'Invalid expression';

  @override
  String get errorDomain => 'Domain error';

  @override
  String get loadingEllipsis => '…';
}
