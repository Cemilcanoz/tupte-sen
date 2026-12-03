import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';
import 'gen/app_localizations_tr.dart';

export 'gen/app_localizations.dart';

final _fallbackTr = AppLocalizationsTr();

extension L10nX on BuildContext {
  /// Çeviri kaynağı; delegesiz tekil widget testlerinde Türkçe varsayılana düşer.
  AppLocalizations get l10n => AppLocalizations.of(this) ?? _fallbackTr;
}
