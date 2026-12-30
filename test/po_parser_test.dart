import 'package:flutter_gettext/src/po_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const content =
      'msgid ""\n'
      'msgstr ""\n'
      '"Language-Team: French\\n"\n'
      '"Language: de_AT\\n"\n'
      '\n'
      '# A comment\n'
      'msgid "plain"\n'
      'msgstr "einfach"\n'
      '\n'
      'msgctxt "verb"\n'
      'msgid "plain"\n'
      'msgstr "ebnen"\n'
      '\n'
      'msgid "escaped"\n'
      'msgstr "\\"eins\\"\\tzwei\\n"\n'
      '"drei \\\\n"\n'
      '\n'
      'msgid "{0} apple"\n'
      'msgid_plural "{0} apples"\n'
      'msgstr[0] "{0} Apfel"\n'
      'msgstr[1] "{0} Äpfel"';

  for (final (name, text) in [
    ('LF', content),
    ('CRLF', content.replaceAll('\n', '\r\n')),
  ]) {
    test('parses a catalog with $name line endings', () {
      final (:language, :translations) = parsePo(text);

      expect(language, 'de');
      expect(translations, {
        ('', 'plain'): ['einfach'],
        ('verb', 'plain'): ['ebnen'],
        ('', 'escaped'): ['"eins"\tzwei\ndrei \\n'],
        ('', '{0} apple'): ['{0} Apfel', '{0} Äpfel'],
      });
    });
  }

  test('keeps entries apart that are not separated by a blank line', () {
    final (language: _, :translations) = parsePo(
      'msgid "Open"\n'
      'msgstr "Offen"\n'
      '#: lib/main.dart:1\n'
      'msgid "Closed"\n'
      'msgstr "Geschlossen"\n'
      'msgctxt "verb"\n'
      'msgid "Open"\n'
      'msgstr "Öffnen"',
    );

    expect(translations, {
      ('', 'Open'): ['Offen'],
      ('', 'Closed'): ['Geschlossen'],
      ('verb', 'Open'): ['Öffnen'],
    });
  });

  test('parses an empty file', () {
    final (:language, :translations) = parsePo('');

    expect(language, isEmpty);
    expect(translations, isEmpty);
  });

  test('rejects invalid lines', () {
    expect(() => parsePo('invalid'), throwsFormatException);
  });
}
