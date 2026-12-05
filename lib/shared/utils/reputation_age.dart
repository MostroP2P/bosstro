import 'package:intl/intl.dart';

import 'package:bosstro/l10n/app_localizations.dart';

/// The latest second a [DateTime] holds (100,000,000 days after the epoch).
const _maxDateTimeSeconds = 8640000000000;

/// The UTC day of a reputation's `since` (Unix seconds, the start of that
/// day, as Rust stores it); `null` when there is none, or it is not after
/// the epoch or past what a [DateTime] holds. Rust already keeps only a
/// plausible day: this guard keeps a bad one from breaking the screen (as a
/// `RangeError`, or a wrapped multiplication reading as some other date).
DateTime? reputationSinceDay(int? seconds) =>
    seconds == null || seconds <= 0 || seconds > _maxDateTimeSeconds
        ? null
        : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);

/// `since Mar 2023`: a user's age on Mostro as every screen shows it
/// (DS-L10N-5), ported from `app`. A date does not go stale and reads
/// without arithmetic, where a day count (`1,323 days`) did neither.
String reputationSinceText(AppLocalizations l10n, DateTime firstTrade) =>
    l10n.reputationSince(DateFormat.yMMM(l10n.localeName).format(firstTrade));
