import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:bosstro/core/app_theme.dart';
import 'package:bosstro/features/disputes/services/disputes_core.dart';
import 'package:bosstro/features/disputes/widgets/pending_dispute_row.dart';
import 'package:bosstro/features/observer/widgets/observer_card.dart';
import 'package:bosstro/features/resolution/screens/resolution_screen.dart'
    show bondChoiceLabel, closedResultLabel;
import 'package:bosstro/features/resolution/widgets/resolution_card.dart';
import 'package:bosstro/l10n/app_localizations.dart';
import 'package:bosstro/shared/utils/date_time_format.dart';
import 'package:bosstro/shared/utils/rating_format.dart';
import 'package:bosstro/shared/utils/reputation_age.dart';
import 'package:bosstro/shared/widgets/order_data_card.dart';
import 'package:bosstro/shared/widgets/redesign_app_bar.dart';

/// The Info segment of the dispute detail: what the take told this solver,
/// as label → value rows (DS-CMP-24). Ids and keys read short and copy whole
/// (DS-CMP-22); a value the node did not send reads "Not known". The facts
/// come first (the dispute, with how it ended once closed, the order and the
/// parties' keys, folded in one card the solver opens when needed), then the way into the chat between the parties (phase
/// 5c), and last, while it is open, the way to resolve it (phase 6): the
/// irreversible step comes after everything it is decided on.
class DisputeInfoPane extends StatelessWidget {
  const DisputeInfoPane({super.key, required this.detail});

  final DisputeDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final number = NumberFormat.decimalPattern(locale);
    final unknown = notKnownValue(l10n);

    Widget idRow(IconData icon, String label, String? id) => OrderDataRow(
      icon: icon,
      label: label,
      onTap: id == null ? null : () => copyId(context, id),
      value: id == null ? unknown : OrderIdValue(id: id),
    );

    Widget textRow(
      IconData icon,
      String label,
      String? value, {
      bool figures = false,
    }) => OrderDataRow(
      icon: icon,
      label: label,
      value:
          value == null || value.isEmpty
              ? unknown
              : OrderDataValue(value, figures: figures),
    );

    final fiat = switch ((detail.fiatAmount, detail.fiatCode)) {
      (null, _) => null,
      (final amount?, final code?) when code.isNotEmpty => l10n
          .disputeAmountFiat(number.format(amount.toInt()), code),
      (final amount?, _) => number.format(amount.toInt()),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        redesignSidePadding,
        12,
        redesignSidePadding,
        24,
      ),
      children: [
        CollapsibleDataCard(
          icon: Icons.info_outline_rounded,
          title: l10n.detailFactsTitle,
          rows: [
            idRow(Icons.gavel_rounded, l10n.detailDisputeId, detail.disputeId),
            textRow(
              Icons.flag_outlined,
              l10n.detailStatus,
              disputeStatusLabel(l10n, detail.status),
            ),
            textRow(
              Icons.person_outline_rounded,
              l10n.detailOpenedBy,
              switch (detail.initiator) {
                DisputeInitiator.buyer => l10n.detailPartyBuyer,
                DisputeInitiator.seller => l10n.detailPartySeller,
                DisputeInitiator.unknown => null,
              },
            ),
            textRow(
              Icons.schedule_rounded,
              l10n.detailOpenedAt,
              _dateTime(detail.openedAt?.toInt(), locale),
            ),
            textRow(
              Icons.how_to_reg_outlined,
              l10n.detailTakenAt,
              _dateTime(detail.takenAt.toInt(), locale),
            ),
            if (detail.isClosed)
              textRow(
                Icons.task_alt_rounded,
                l10n.detailResult,
                closedResultLabel(l10n, detail.resolvedAs, detail.status),
              ),
            if (detail.isClosed && detail.bondSlash != null)
              textRow(
                Icons.shield_outlined,
                l10n.detailBonds,
                bondChoiceLabel(l10n, detail.bondSlash!),
              ),
            idRow(
              Icons.receipt_long_outlined,
              l10n.detailOrderId,
              detail.orderId,
            ),
            textRow(
              Icons.swap_horiz_rounded,
              l10n.detailOrderKind,
              switch (detail.orderKind) {
                'buy' => l10n.detailOrderKindBuy,
                'sell' => l10n.detailOrderKindSell,
                _ => null,
              },
            ),
            textRow(
              Icons.history_rounded,
              l10n.detailPreviousStatus,
              previousStatusLabel(l10n, detail.orderPreviousStatus),
            ),
            textRow(
              Icons.currency_bitcoin_rounded,
              l10n.detailAmount,
              detail.amount == null
                  ? null
                  : l10n.disputeAmountSats(
                    number.format(detail.amount!.toInt()),
                  ),
              figures: true,
            ),
            textRow(
              Icons.attach_money_rounded,
              l10n.detailCurrency,
              detail.fiatCode,
            ),
            textRow(
              Icons.payments_outlined,
              l10n.detailFiatAmount,
              fiat,
              figures: true,
            ),
            textRow(
              Icons.account_balance_outlined,
              l10n.detailPaymentMethod,
              detail.paymentMethod,
            ),
            textRow(
              Icons.percent_rounded,
              l10n.detailPremium,
              detail.premium == null
                  ? null
                  : l10n.detailPremiumValue(
                    number.format(detail.premium!.toInt()),
                  ),
              figures: true,
            ),
            textRow(
              Icons.toll_outlined,
              l10n.detailFee,
              detail.fee == null
                  ? null
                  : l10n.disputeAmountSats(number.format(detail.fee!.toInt())),
              figures: true,
            ),
            idRow(Icons.key_outlined, l10n.detailBuyerKey, detail.buyerPubkey),
            OrderDataRow(
              icon: Icons.star_outline_rounded,
              label: l10n.detailBuyerReputation,
              value: partyReputationValue(
                l10n,
                detail.buyerReputation,
                fullPrivacy: detail.buyerFullPrivacy,
              ),
            ),
            idRow(
              Icons.key_outlined,
              l10n.detailSellerKey,
              detail.sellerPubkey,
            ),
            OrderDataRow(
              icon: Icons.star_outline_rounded,
              label: l10n.detailSellerReputation,
              value: partyReputationValue(
                l10n,
                detail.sellerReputation,
                fullPrivacy: detail.sellerFullPrivacy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ObserverCard(disputeId: detail.disputeId),
        if (!detail.isClosed) ...[
          const SizedBox(height: 12),
          ResolutionCard(detail: detail),
        ],
      ],
    );
  }
}

/// A party's reputation as of the take, as a row's value, worded as every
/// screen words one (DS-L10N-5): the rating with a star, and under it what
/// is said about it, one datum a line, `1,323 ratings`, then `since Mar
/// 2023` (DS-CMP-24): a phrase never breaks between "since" and its month.
/// With no ratings there is no rating (the average of none means nothing):
/// `no ratings` on top, the month under it. A month that is not known (the
/// node sent no plausible day) is left out. A party in full privacy mode has
/// none to show, and says so. Not known when the take did not keep it, and
/// when what it kept does not add up (full privacy mode with a reputation).
/// Both lines take the lines they need: cut, they would hide their end with
/// no overflow to catch.
Widget partyReputationValue(
  AppLocalizations l10n,
  PartyReputation? reputation, {
  required bool? fullPrivacy,
}) {
  if (fullPrivacy == true) {
    return reputation == null
        ? OrderDataValue(l10n.detailFullPrivacyMode, wrap: true)
        : notKnownValue(l10n);
  }
  if (reputation == null) return notKnownValue(l10n);
  final reviews = reputation.reviews.toInt();
  final count = l10n.reputationRatingsCount(reviews);
  final day = reputationSinceDay(reputation.since?.toInt());
  final since = day == null ? null : reputationSinceText(l10n, day);
  return reviews > 0
      ? ReputationValue(
        rating: formatRating(reputation.rating, l10n.localeName),
        notes: [count, if (since != null) since],
      )
      : ReputationValue(headline: count, notes: [if (since != null) since]);
}

/// A reputation value: [rating] with a star (or, with no rating,
/// [headline] in words), and [notes] under it, one a line, at 11 sp in
/// `textSecondary`, their figures in the figures face (DS-CMP-24, DS-TYP-2).
class ReputationValue extends StatelessWidget {
  const ReputationValue({
    super.key,
    this.rating,
    this.headline,
    required this.notes,
  }) : assert((rating == null) != (headline == null));

  /// The rating, formatted (`4.97`).
  final String? rating;

  /// What stands in place of the rating when there is none (`no ratings`).
  final String? headline;

  /// What is said about it, one datum a line (`1,323 ratings`, `since Mar
  /// 2023`).
  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    final pal = ShellPalette.of(context);
    final rating = this.rating;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (rating != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: OrderDataValue(rating, figures: true)),
              const SizedBox(width: 4),
              Icon(Icons.star_rounded, size: 14, color: pal.textStrong),
            ],
          )
        else
          OrderDataValue(headline!, wrap: true),
        const SizedBox(height: 2),
        for (final note in notes)
          Text.rich(
            TextSpan(
              children: highlightFigures(
                note,
                const TextStyle(fontFamily: AppFonts.figures),
              ),
            ),
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: pal.textSecondary,
            ),
          ),
      ],
    );
  }
}

/// "Not known", the value of every row the take did not tell. A state in
/// words, so it takes the lines it needs: cut at one, "Non disponibile" and
/// "Desconhecido" lose their end at 2× text on 320 dp, with no overflow for
/// the fit tests to catch.
OrderDataValue notKnownValue(AppLocalizations l10n) =>
    OrderDataValue(l10n.detailPartyUnknown, wrap: true);

/// A Unix time as the locale writes a date and a time; null when unknown.
String? _dateTime(int? seconds, String locale) =>
    seconds == null ? null : formatDateTime(seconds, locale);

/// The order's status when the dispute opened, in words: whether the buyer
/// had marked the fiat as sent. A word the node may add later reads as it
/// came; null (not kept) reads "Not known".
String? previousStatusLabel(AppLocalizations l10n, String? status) =>
    switch (status) {
      'active' => l10n.orderStatusActive,
      'fiat-sent' => l10n.orderStatusFiatSent,
      null || '' => null,
      final other => other,
    };
