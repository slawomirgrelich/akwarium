import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../services/pro_access_service.dart';

/// Shown on the dashboard only while a global PRO promotion is active.
class GlobalPromoBanner extends StatelessWidget {
  const GlobalPromoBanner({this.padding = EdgeInsets.zero, super.key});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final pro = context.watch<ProAccessService?>();
    if (pro == null || !pro.isGlobalPromoActive) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final promo = pro.globalPromo;
    final text = promo.bannerText.isNotEmpty
        ? promo.bannerText
        : l10n.promoBannerDefault(formatPromoDate(context, promo.endDate!));
    return Padding(
      padding: padding,
      child: Container(
        key: const Key('globalPromoBanner'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3B2A06), Color(0xFF14323F)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.amber.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: [
            Icon(Icons.card_giftcard, color: Colors.amber.shade400),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: Color(0xFFFDE68A),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String formatPromoDate(BuildContext context, DateTime date) => DateFormat.yMMMd(
  Localizations.localeOf(context).toString(),
).add_Hm().format(date.toLocal());
