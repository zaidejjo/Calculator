// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'آلة حاسبة';

  @override
  String get historyTitle => 'السجل';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get delete => 'حذف';

  @override
  String get radians => 'راديان';

  @override
  String get degrees => 'درجات';

  @override
  String get resultEmpty => '٠';

  @override
  String get errorInvalidExpression => 'تعبير غير صالح';

  @override
  String get errorDomain => 'خطأ في المجال';

  @override
  String get loadingEllipsis => '…';
}
