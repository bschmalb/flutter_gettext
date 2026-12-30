import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_gettext/flutter_gettext.dart';
import 'package:flutter_test/flutter_test.dart';

const _delegate = GettextLocalizationsDelegate();

void _serveAssets(Map<String, String> assets) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel != 'flutter/assets') return handler?.call(message);
    final content = assets[utf8.decode(Uint8List.sublistView(message!))];
    return Future.value(
      content == null ? null : ByteData.sublistView(utf8.encode(content)),
    );
  };
  addTearDown(() => messenger.allMessagesHandler = null);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String oneApple(GettextLocalizations localizations) =>
      localizations.translate(
        'There is {0} apple',
        keyPlural: 'There are {0} apples',
        pArgs: [1],
      );

  test('loads the language file for a locale without a country', () async {
    final localizations = await _delegate.load(const Locale('de'));

    expect(oneApple(localizations), 'Es gibt 1 Apfel');
  });

  test('prefers the regional file', () async {
    final localizations = await _delegate.load(const Locale('de', 'AT'));

    expect(oneApple(localizations), 'Es gibt 1 Apfeli');
  });

  test('falls back to English', () async {
    _serveAssets({'assets/i18n/en.po': 'msgid "Hello"\nmsgstr "Hi"'});

    final localizations = await _delegate.load(const Locale('fi'));

    expect(localizations.translate('Hello'), 'Hi');
  });

  test('returns the keys without warnings when no file exists', () async {
    _serveAssets({});
    final warnings = <String>[];
    final delegate = GettextLocalizationsDelegate(onWarning: warnings.add);

    final localizations = await delegate.load(const Locale('fi'));

    expect(localizations.translate('Hello'), 'Hello');
    expect(warnings, isEmpty);
  });

  testWidgets('loads files over 50 KB under the fake clock', (tester) async {
    final padding = [
      for (var i = 0; i < 2000; i++) 'msgid "key $i"\nmsgstr "value $i"\n',
    ].join('\n');
    final content = '$padding\nmsgid "Hello"\nmsgstr "Hei"';
    expect(content.length, greaterThan(50 * 1024));
    _serveAssets({'assets/i18n/fi.po': content});

    final localizations = await _delegate.load(const Locale('fi'));

    expect(localizations.translate('Hello'), 'Hei');
  }, timeout: const Timeout(Duration(seconds: 20)));

  test('forwards onWarning', () async {
    final warnings = <String>[];
    final delegate = GettextLocalizationsDelegate(onWarning: warnings.add);

    final localizations = await delegate.load(const Locale('de'));
    localizations.translate('Missing');

    expect(warnings, hasLength(1));
  });

  test('reloads only when the warning sink changes', () {
    expect(
      _delegate.shouldReload(const GettextLocalizationsDelegate()),
      isFalse,
    );
    expect(
      _delegate.shouldReload(
        const GettextLocalizationsDelegate(onWarning: null),
      ),
      isTrue,
    );
  });
}
