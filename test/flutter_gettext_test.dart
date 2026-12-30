import 'package:flutter/widgets.dart';
import 'package:flutter_gettext/flutter_gettext.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('translates through the build context', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('de'),
        delegates: const [
          GettextLocalizationsDelegate(),
          DefaultWidgetsLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) => Column(
            children: [
              Text(context.translate('Welcome to my app')),
              for (final count in [1, 2]) ...[
                Text(
                  context.translate(
                    'There is {0} apple',
                    keyPlural: 'There are {0} apples',
                    pArgs: [count],
                  ),
                ),
                Text(
                  context.translate(
                    'You have {message_count} message',
                    keyPlural: 'You have {message_count} messages',
                    nArgs: {'message_count': count},
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Willkommen in meiner App'), findsOneWidget);
    expect(find.text('Es gibt 1 Apfel'), findsOneWidget);
    expect(find.text('Es gibt 2 Äpfel'), findsOneWidget);
    expect(find.text('Du hast 1 Nachricht'), findsOneWidget);
    expect(find.text('Du hast 2 Nachrichten'), findsOneWidget);
  });
}
