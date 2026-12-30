import 'dart:convert';

typedef PoCatalog = ({
  String language,
  Map<(String context, String id), List<String>> translations,
});

final _languagePattern = RegExp(
  '^language: *([a-z]+)',
  caseSensitive: false,
  multiLine: true,
);
final _escapePattern = RegExp(r'\\(.)');

PoCatalog parsePo(String content) {
  final translations = <(String, String), List<String>>{};
  var fields = <String, String>{};
  var field = '';

  void addEntry() {
    final msgstr = [
      for (final MapEntry(:key, :value) in fields.entries)
        if (key.startsWith('msgstr')) value,
    ];
    if (msgstr.isNotEmpty) {
      final key = (fields['msgctxt'] ?? '', fields['msgid'] ?? '');
      translations[key] = msgstr;
    }
    fields = {};
  }

  for (final line in const LineSplitter().convert(content)) {
    if (line.isEmpty || line.startsWith('#')) continue;

    if (line.startsWith('msg')) {
      final separator = line.indexOf(' ');
      final nextField = line.substring(0, separator);
      if (field.startsWith('msgstr') && !nextField.startsWith('msgstr')) {
        addEntry();
      }
      field = nextField;
      fields[field] = _unquote(line.substring(separator + 1).trim());
    } else if (line.startsWith('"')) {
      fields[field] = '${fields[field] ?? ''}${_unquote(line)}';
    } else {
      throw FormatException('Invalid PO line', line);
    }
  }
  addEntry();

  final header = translations.remove(('', ''))?.first ?? '';
  final language = _languagePattern.firstMatch(header)?[1] ?? '';

  return (language: language.toLowerCase(), translations: translations);
}

String _unquote(String text) {
  final unquoted = text.substring(1, text.length - 1);
  if (!unquoted.contains(r'\')) return unquoted;

  return unquoted.replaceAllMapped(
    _escapePattern,
    (match) => switch (match[1]!) {
      'n' => '\n',
      't' => '\t',
      'r' => '\r',
      final character => character,
    },
  );
}
