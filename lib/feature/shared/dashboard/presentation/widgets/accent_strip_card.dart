import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../constants/color.dart';
import 'dashboard_card_decoration.dart';

/// The cart's card: a raised white card with a light grey border and a
/// rounded coloured strip down its left side. The strip is a coloured layer
/// behind the card that shows on the left and curves round both corners.
/// Used by the cart rows, the checkout sections, the product grid and the
/// partner dashboard home cards.
class AccentStripCard extends StatelessWidget {
  /// Strip colours, taken in turn down a list: orange, light orange, teal.
  static const List<Color> accents = [primaryOrange, Color(0xFFFFA262), Color(0xFF328C94)];

  /// The strip colour of the card at [index] in a list.
  static Color accentAt(int index) => accents[index % accents.length];

  /// Quiet slate strip, for cards that sit between orange ones.
  static Color neutralOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? const Color(0xFF4A505E) : const Color(0xFFBCC4D0);

  final Widget child;
  final Color accentColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  /// Makes the whole card tappable, with a ripple inside its rounded shape.
  final VoidCallback? onTap;

  const AccentStripCard({
    super.key,
    required this.child,
    this.accentColor = primaryOrange,
    this.padding,
    this.margin,
    this.radius = 16,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius.r);
    final content = Padding(padding: padding ?? EdgeInsets.all(14.w), child: child);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: shape,
        boxShadow: DashboardCardDecoration.homeShadow(context),
      ),
      child: Container(
        margin: EdgeInsets.only(left: 5.w),
        decoration: BoxDecoration(
          color: AppColorsTheme.cardBg(context),
          borderRadius: shape,
          border: Border.all(color: AppColorsTheme.borderColor(context), width: 1.w),
        ),
        child: onTap == null
            ? content
            : Material(
                type: MaterialType.transparency,
                borderRadius: shape,
                child: InkWell(onTap: onTap, borderRadius: shape, child: content),
              ),
      ),
    );
  }
}
