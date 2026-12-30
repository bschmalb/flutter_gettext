import 'package:flutter_gettext/parser/gettext_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const content =
      'msgid ""\n'
      'msgstr "Language: de\\n"\n'
      '\n'
      'msgid "plain"\n'
      'msgstr "einfach"\n'
      '\n'
      'msgid "escaped"\n'
      'msgstr "\\"eins\\"\\tzwei\\n"\n'
      '"drei"';

  for (final (name, text) in [
    ('LF', content),
    ('CRLF', content.replaceAll('\n', '\r\n')),
  ]) {
    test('parses plain and escaped strings with $name line endings', () {
      final result = po.parse(text);

      expect(result['headers'], {'language': 'de'});
      expect(result['translations'][''], {
        '': {
          'msgid': '',
          'msgstr': ['Language: de\n'],
        },
        'plain': {
          'msgid': 'plain',
          'msgstr': ['einfach'],
        },
        'escaped': {
          'msgid': 'escaped',
          'msgstr': ['"eins"\tzwei\ndrei'],
        },
      });
    });
  }
}
