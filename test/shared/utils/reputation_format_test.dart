import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'package:bosstro/l10n/app_localizations.dart';
import 'package:bosstro/shared/utils/rating_format.dart';
import 'package:bosstro/shared/utils/reputation_age.dart';
import 'package:bosstro/shared/widgets/order_data_card.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
    await initializeDateFormatting('en');
  });

  group('formatRating (DS-L10N-5)', () {
    test('two decimals at most, no trailing zeros, the locale\'s sign', () {
      expect(formatRating(4.97, 'en'), '4.97');
      expect(formatRating(4.9, 'en'), '4.9');
      expect(formatRating(5, 'en'), '5');
      expect(formatRating(4.97, 'es'), '4,97');
      // Never rounded to one decimal: 4.97 is not 5.0.
      expect(formatRating(4.966, 'es'), '4,97');
    });
  });

  group('reputationSinceText', () {
    test('the month of the first trade, in the locale', () async {
      final es = await AppLocalizations.delegate.load(const Locale('es'));
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final day = reputationSinceDay(1677628800)!; // 1 March 2023, UTC.
      expect(reputationSinceText(es, day), 'desde mar 2023');
      expect(reputationSinceText(en, day), 'since Mar 2023');
    });

    test('the day is read in UTC, whatever the phone\'s zone', () {
      final day = reputationSinceDay(1677628800)!;
      expect(day.isUtc, isTrue);
      expect((day.year, day.month, day.day), (2023, 3, 1));
    });

    // Rust keeps only a plausible day; a bad one must still not break the
    // screen, as a RangeError or a wrapped multiplication's other date.
    test('a day that cannot be is none, never an error', () {
      for (final seconds in [null, 0, -86400, 8640000000001, 1 << 62]) {
        expect(reputationSinceDay(seconds), isNull, reason: '$seconds');
      }
      expect(reputationSinceDay(8640000000000), isNotNull);
    });
  });

  group('highlightFigures', () {
    const figure = TextStyle(fontFamily: 'figures');

    List<(String, bool)> split(String text) => [
      for (final span in highlightFigures(text, figure))
        ((span as TextSpan).text!, span.style == figure),
    ];

    test('a number keeps the separators of every locale, whole', () {
      for (final locale in ['en', 'es', 'it', 'fr', 'de', 'nl', 'pt']) {
        final number = NumberFormat.decimalPattern(locale).format(1323);
        expect(split('$number ratings'), [
          (number, true),
          (' ratings', false),
        ], reason: locale);
      }
      // French groups with a narrow no-break space, or a no-break space.
      expect(split('1\u202F323 notes').first, ('1\u202F323', true));
      expect(split('1\u00A0323 notes').first, ('1\u00A0323', true));
      expect(split('4,97'), [('4,97', true)]);
    });

    test('a separator after a number is not part of it', () {
      expect(split('desde mar 2023.'), [
        ('desde mar ', false),
        ('2023', true),
        ('.', false),
      ]);
      expect(split('5, 6'), [('5', true), (', ', false), ('6', true)]);
    });
  });
}
