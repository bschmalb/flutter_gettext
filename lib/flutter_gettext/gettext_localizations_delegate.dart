import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_gettext/flutter_gettext/gettext_localizations.dart';

class const GettextLocalizationsDelegate({final OnWarning? onWarning = print})
    extends LocalizationsDelegate<GettextLocalizations> {
  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<GettextLocalizations> load(Locale locale) async {
    for (final fileName in {'$locale', locale.languageCode, 'en'}) {
      if (await _loadAsset('assets/i18n/$fileName.po') case final content?) {
        return GettextLocalizations.fromPO(content, onWarning: onWarning);
      }
    }

    return GettextLocalizations.fromPO(
      'msgid ""\nmsgstr "Language: en\\n"',
      onWarning: onWarning,
    );
  }

  Future<String?> _loadAsset(String path) async {
    try {
      return utf8.decode(Uint8List.sublistView(await rootBundle.load(path)));
    } on FlutterError {
      return null;
    }
  }

  @override
  bool shouldReload(covariant GettextLocalizationsDelegate old) =>
      onWarning != old.onWarning;
}
