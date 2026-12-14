import 'dart:ui' show Locale;

import '../../l10n/app_localizations.dart';

/// Text stored with seeded data. Penny seeds in Vietnamese, its first language, read from the arb files.
abstract final class SeedL10n {
  static const Locale locale = Locale('vi');

  static AppLocalizations get text => lookupAppLocalizations(locale);
}
