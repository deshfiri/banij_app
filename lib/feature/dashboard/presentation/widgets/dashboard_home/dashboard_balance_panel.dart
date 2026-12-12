import 'package:flutter/material.dart';

import '../../../../../common_widget/hero_page_header.dart';
import '../../../../../constants/color.dart';

/// The two figures on the dashboard hero, side by side on one glass panel:
/// what the wallet can spend now and what was paid over the period.
class DashboardBalancePanel extends StatelessWidget {
  final DashboardBalanceFigure wallet;
  final DashboardBalanceFigure paid;

  const DashboardBalancePanel({super.key, required this.wallet, required this.paid});

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final line = Colors.white.withValues(alpha: isDark ? 0.12 : 0.3);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: isDark ? 0.06 : 0.16),
        borderRadius: BorderRadius.circular(18 * scale),
        border: Border.all(color: line),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _FigureCell(figure: wallet, scale: scale)),
            VerticalDivider(width: 1, thickness: 1, color: line, indent: 14 * scale, endIndent: 14 * scale),
            Expanded(child: _FigureCell(figure: paid, scale: scale)),
          ],
        ),
      ),
    );
  }
}

/// One half of [DashboardBalancePanel] ("Wallet balance ৳12,450.00").
class DashboardBalanceFigure {
  final String label;
  final String value;
  final String caption;

  /// Single-colour PNG, tinted brand orange on a white circle.
  final String iconAsset;
  final VoidCallback onTap;

  const DashboardBalanceFigure({
    required this.label,
    required this.value,
    required this.caption,
    required this.iconAsset,
    required this.onTap,
  });
}

class _FigureCell extends StatelessWidget {
  final DashboardBalanceFigure figure;
  final double scale;

  const _FigureCell({required this.figure, required this.scale});

  @override
  Widget build(BuildContext context) {
    final soft = Colors.white.withValues(alpha: 0.82);

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: figure.onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14 * scale, 12 * scale, 10 * scale, 12 * scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    width: 24 * scale,
                    height: 24 * scale,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: Image.asset(figure.iconAsset, width: 13 * scale, height: 13 * scale, color: primaryOrange),
                  ),
                  SizedBox(width: 7 * scale),
                  Expanded(
                    child: Text(
                      figure.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5 * scale, fontWeight: FontWeight.w600, color: soft),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8 * scale),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  figure.value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 20 * scale,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: 3 * scale),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      figure.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5 * scale, fontWeight: FontWeight.w500, color: soft),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 15 * scale, color: soft),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
