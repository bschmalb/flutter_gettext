import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_gettext/src/plural_index.dart';
import 'package:flutter_gettext/src/po_parser.dart';

typedef OnWarning = void Function(String message);

class GettextLocalizations.fromPO(
  String poContent, {
  final OnWarning? _onWarning = print,
}) {
  final PoCatalog _catalog = parsePo(poContent);

  static GettextLocalizations of(BuildContext context) =>
      Localizations.of<GettextLocalizations>(context, GettextLocalizations)!;

  String translate(
    String key, {
    String? keyPlural,
    List<Object>? pArgs,
    Map<String, Object>? nArgs,
    String msgctxt = '',
  }) {
    assert(
      pArgs == null || nArgs == null,
      'You can only use one of pArgs (positional arguments) or nArgs (named arguments)',
    );
    final arguments = nArgs ?? pArgs?.asMap() ?? const <Object, Object>{};
    final count = keyPlural == null ? 1 : _countOf(arguments);
    final index = keyPlural == null ? 0 : pluralIndex(_catalog.language, count);
    final fallback = keyPlural == null || count == 1 ? key : keyPlural;

    var message = _lookUp(key, msgctxt, index) ?? fallback;
    for (final MapEntry(key: name, :value) in arguments.entries) {
      message = message.replaceAll('{$name}', '$value');
    }
    return message;
  }

  int _countOf(Map<Object, Object> arguments) =>
      arguments.values.whereType<num>().firstOrNull?.toInt() ??
      (throw ArgumentError(
        'You must provide a count argument either as a named argument or as a positional argument',
      ));

  String? _lookUp(String key, String msgctxt, int index) {
    if (_catalog.translations[(msgctxt, key)] case final forms?) {
      final message = forms[min(index, forms.length - 1)];
      if (message.isNotEmpty) return message;
    }
    if (_catalog.language != 'en') {
      _onWarning?.call(
        'No translation was found for msgid "$key" in msgctxt "$msgctxt"',
      );
    }
    return null;
  }
}
