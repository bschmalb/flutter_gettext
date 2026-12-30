import 'package:flutter_gettext/flutter_gettext.dart';
import 'package:flutter_test/flutter_test.dart';

GettextLocalizations _localizations(
  String language, {
  String entries = '',
  OnWarning? onWarning,
}) => GettextLocalizations.fromPO(
  'msgid ""\nmsgstr "Language: $language\\n"\n\n$entries',
  onWarning: onWarning,
);

void main() {
  test('falls back to the keys when no translation exists', () {
    final localizations = _localizations('de');

    String apples(int count) => localizations.translate(
      '{0} apple',
      keyPlural: '{0} apples',
      pArgs: [count],
    );

    expect(localizations.translate('Hello'), 'Hello');
    expect(apples(0), '0 apples');
    expect(apples(1), '1 apple');
    expect(apples(2), '2 apples');
  });

  test('falls back to the keys when the translation is empty', () {
    final localizations = _localizations(
      'de',
      entries:
          'msgid "Hello"\n'
          'msgstr ""\n'
          '\n'
          'msgid "{n} apple"\n'
          'msgid_plural "{n} apples"\n'
          'msgstr[0] ""\n'
          'msgstr[1] ""',
    );

    expect(localizations.translate('Hello'), 'Hello');
    expect(
      localizations.translate(
        '{n} apple',
        keyPlural: '{n} apples',
        nArgs: {'n': 2},
      ),
      '2 apples',
    );
  });

  for (final language in ['cs', 'pl']) {
    test('uses the last form in $language when the file has only two', () {
      final localizations = _localizations(
        language,
        entries:
            'msgid "Ticket"\n'
            'msgid_plural "Tickets"\n'
            'msgstr[0] "one"\n'
            'msgstr[1] "many"',
      );

      String tickets(int count) => localizations.translate(
        'Ticket',
        keyPlural: 'Tickets',
        pArgs: [count],
      );

      expect([1, 2, 5].map(tickets), ['one', 'many', 'many']);
    });
  }

  test('distinguishes translations by context', () {
    final localizations = _localizations(
      'de',
      entries:
          'msgid "Refund"\n'
          'msgstr "Erstattung"\n'
          '\n'
          'msgctxt "verb"\n'
          'msgid "Refund"\n'
          'msgstr "Erstatten"',
    );

    expect(localizations.translate('Refund'), 'Erstattung');
    expect(localizations.translate('Refund', msgctxt: 'verb'), 'Erstatten');
  });

  test('requires a count for plurals', () {
    expect(
      () => _localizations('de').translate('Ticket', keyPlural: 'Tickets'),
      throwsArgumentError,
    );
  });

  test('reports missing translations except for English', () {
    final warnings = <String>[];

    _localizations('de', onWarning: warnings.add).translate('Missing');
    _localizations('en', onWarning: warnings.add).translate('Missing');

    expect(warnings, [
      'No translation was found for msgid "Missing" in msgctxt ""',
    ]);
  });
}
