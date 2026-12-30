import 'package:flutter/widgets.dart';
import 'package:flutter_gettext/flutter_gettext/gettext_localizations.dart';

extension ContextExt on BuildContext {
  String translate(
    String key, {
    String? keyPlural,
    List<Object>? pArgs,
    Map<String, Object>? nArgs,
    String msgctxt = '',
  }) => GettextLocalizations.of(this).translate(
    key,
    keyPlural: keyPlural,
    pArgs: pArgs,
    nArgs: nArgs,
    msgctxt: msgctxt,
  );
}
