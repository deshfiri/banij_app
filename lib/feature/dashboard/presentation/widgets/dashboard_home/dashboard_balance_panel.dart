import 'package:flutter/material.dart';

import '../../../../../common_widget/hero_page_header.dart';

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
    final line = Colors.white.withValues(alpha: isDark ? 0.12 : 0.28);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: isDark ? 0.06 : 0.12),
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: line),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _FigureCell(figure: wallet, scale: scale)),
            VerticalDivider(width: 1, thickness: 1, color: line, indent: 16 * scale, endIndent: 16 * scale),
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

  /// Single-colour outline PNG, tinted white.
  final String iconAsset;
  final VoidCallback onTap;

  /// Small pill beside the label ("Add money"); hidden when null.
  final String? actionLabel;
  final VoidCallback? onAction;

  const DashboardBalanceFigure({
    required this.label,
    required this.value,
    required this.caption,
    required this.iconAsset,
    required this.onTap,
    this.actionLabel,
    this.onAction,
  });
}

class _FigureCell extends StatelessWidget {
  final DashboardBalanceFigure figure;
  final double scale;

  const _FigureCell({required this.figure, required this.scale});

  @override
  Widget build(BuildContext context) {
    final soft = Colors.white.withValues(alpha: 0.62);
    final action = figure.actionLabel;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: figure.onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16 * scale, 11 * scale, 8 * scale, 11 * scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 20 * scale,
                child: Row(
                  children: [
                    Image.asset(figure.iconAsset, width: 15 * scale, height: 15 * scale, color: Colors.white),
                    SizedBox(width: 5 * scale),
                    Flexible(
                      child: Text(
                        figure.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.w500, color: Colors.white),
                      ),
                    ),
                    if (action != null) ...[
                      SizedBox(width: 5 * scale),
                      _ActionPill(label: action, onTap: figure.onAction ?? figure.onTap, scale: scale),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 8 * scale),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  figure.value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 18.5 * scale,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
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
                      style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.w400, color: soft),
                    ),
                  ),
                  SizedBox(width: 2 * scale),
                  Icon(Icons.chevron_right_rounded, size: 14 * scale, color: soft),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Translucent white pill on the hero ("Add money").
class _ActionPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final double scale;

  const _ActionPill({required this.label, required this.onTap, required this.scale});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20 * scale);
    return Material(
      color: Colors.white.withValues(alpha: 0.22),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6 * scale, vertical: 3 * scale),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(fontSize: 9 * scale, fontWeight: FontWeight.w500, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
