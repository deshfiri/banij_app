import 'package:flutter/material.dart';

import '../../../../../../common_widget/hero_page_header.dart';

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
    final radius = BorderRadius.circular(18 * scale);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: isDark ? 0.09 : 0.22),
            Colors.white.withValues(alpha: isDark ? 0.03 : 0.08),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.32)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _FigureCell(figure: wallet, scale: scale)),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.26),
              indent: 14 * scale,
              endIndent: 14 * scale,
            ),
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

  /// Line under the value ("Last 6 months").
  final String caption;

  /// Single-colour outline PNG, tinted white on a glass tile.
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

/// Icon tile and label, the figure, then its caption.
class _FigureCell extends StatelessWidget {
  final DashboardBalanceFigure figure;
  final double scale;

  const _FigureCell({required this.figure, required this.scale});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final soft = Colors.white.withValues(alpha: 0.78);
    final tile = 22 * scale;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: figure.onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14 * scale, 10 * scale, 10 * scale, 10 * scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    width: tile,
                    height: tile,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: isDark ? 0.1 : 0.22),
                      borderRadius: BorderRadius.circular(7 * scale),
                      border: Border.all(color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.28)),
                    ),
                    child: Image.asset(figure.iconAsset, width: 12 * scale, height: 12 * scale, color: Colors.white),
                  ),
                  SizedBox(width: 8 * scale),
                  Expanded(
                    child: Text(
                      figure.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5 * scale,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6 * scale),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  figure.value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 20 * scale,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: 6 * scale),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      figure.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.w500, color: soft),
                    ),
                  ),
                  SizedBox(width: 2 * scale),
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
